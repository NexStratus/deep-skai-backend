"""
Monitoring Middleware for Deep SKAI Backend
Automatic request logging and performance tracking
"""

import time
import json
from typing import Callable
from fastapi import Request, Response
from fastapi.responses import JSONResponse
import logging
from app.services.audit_service import AuditService

logger = logging.getLogger(__name__)

class MonitoringMiddleware:
    """Middleware for automatic request/response monitoring"""

    def __init__(self, app):
        self.app = app

    async def __call__(self, scope, receive, send):
        if scope["type"] != "http":
            await self.app(scope, receive, send)
            return

        request = Request(scope, receive)
        start_time = time.time()

        # Capture request details
        method = request.method
        url = str(request.url)
        endpoint = request.url.path
        query_params = dict(request.query_params) if request.query_params else None
        user_agent = request.headers.get("user-agent")
        source_ip = request.client.host if request.client else None

        # Get user ID if available (would integrate with auth system)
        user_id = request.headers.get("x-user-id")  # Placeholder for auth integration

        response_body_size = 0
        status_code = 200
        error_message = None

        async def send_wrapper(message):
            nonlocal response_body_size, status_code
            if message["type"] == "http.response.start":
                status_code = message["status"]
            elif message["type"] == "http.response.body":
                if message.get("body"):
                    response_body_size += len(message["body"])
            await send(message)

        try:
            await self.app(scope, receive, send_wrapper)
        except Exception as e:
            error_message = str(e)
            status_code = 500
            logger.error(f"Request failed: {e}")
            # Send error response
            response = JSONResponse(
                status_code=500,
                content={"error": "Internal server error"}
            )
            await response(scope, receive, send)

        # Calculate timing
        duration_ms = int((time.time() - start_time) * 1000)

        # Log API request (async, don't block response)
        try:
            await AuditService.log_api_request(
                method=method,
                endpoint=endpoint,
                user_id=user_id,
                source_ip=source_ip,
                user_agent=user_agent,
                query_params=query_params,
                response_status=status_code,
                response_body_size=response_body_size,
                duration_ms=duration_ms,
                error_message=error_message
            )

            # Record performance metrics
            await AuditService.record_system_metric(
                metric_name="api_request_duration",
                metric_type="timer",
                value_numeric=duration_ms,
                dimensions={
                    "endpoint": endpoint,
                    "method": method,
                    "status_code": status_code
                }
            )

            # Record error rates
            if status_code >= 400:
                await AuditService.record_system_metric(
                    metric_name="api_error_count",
                    metric_type="counter",
                    value_numeric=1,
                    dimensions={
                        "endpoint": endpoint,
                        "status_code": status_code
                    }
                )

        except Exception as e:
            # Don't let monitoring failures affect the actual request
            logger.error(f"Failed to log request metrics: {e}")

def create_monitoring_middleware():
    """Factory function to create monitoring middleware"""
    return MonitoringMiddleware

# Request counter for basic metrics
request_count = 0
error_count = 0
total_response_time = 0

async def simple_metrics_middleware(request: Request, call_next: Callable):
    """Simple metrics middleware for basic monitoring"""
    global request_count, error_count, total_response_time

    start_time = time.time()
    request_count += 1

    try:
        response = await call_next(request)
        processing_time = time.time() - start_time
        total_response_time += processing_time

        # Track errors
        if response.status_code >= 400:
            error_count += 1

        # Add performance headers
        response.headers["X-Process-Time"] = str(processing_time)
        response.headers["X-Request-ID"] = str(request_count)

        return response

    except Exception as e:
        error_count += 1
        processing_time = time.time() - start_time
        total_response_time += processing_time

        logger.error(f"Request failed: {e}")
        return JSONResponse(
            status_code=500,
            content={"error": "Internal server error"},
            headers={
                "X-Process-Time": str(processing_time),
                "X-Request-ID": str(request_count)
            }
        )

def get_simple_metrics():
    """Get basic metrics from simple middleware"""
    avg_response_time = total_response_time / request_count if request_count > 0 else 0
    error_rate = error_count / request_count * 100 if request_count > 0 else 0

    return {
        "total_requests": request_count,
        "total_errors": error_count,
        "error_rate_percent": round(error_rate, 2),
        "avg_response_time_seconds": round(avg_response_time, 3),
        "total_response_time_seconds": round(total_response_time, 3)
    }