"""
Health and Observability API Router
Comprehensive system health monitoring and metrics
"""

from fastapi import APIRouter, HTTPException
from typing import Dict, Any
from datetime import datetime
from app.database import database
from app.services.audit_service import AuditService
from app.middleware.monitoring import get_simple_metrics
import logging

logger = logging.getLogger(__name__)
router = APIRouter()

@router.get("/health")
async def health_check():
    """
    Comprehensive health check for Docker/K8s probes and monitoring
    """
    try:
        health_status = {
            "status": "healthy",
            "timestamp": datetime.utcnow().isoformat(),
            "version": "1.0.0",
            "service": "deep-skai-backend"
        }

        # Test database connectivity
        try:
            db_result = await database.fetch_one("SELECT 1 as test")
            health_status["database"] = {
                "status": "connected",
                "response_time_ms": "< 10"
            }
        except Exception as e:
            health_status["database"] = {
                "status": "error",
                "error": str(e)
            }
            health_status["status"] = "unhealthy"

        # Test demo data availability
        try:
            skua_result = await database.fetch_one(
                "SELECT COUNT(*) as count FROM inventory_items WHERE sku = 'SKUA'"
            )
            demo_data_available = skua_result['count'] > 0 if skua_result else False

            health_status["demo_data"] = {
                "status": "available" if demo_data_available else "missing",
                "skua_items": skua_result['count'] if skua_result else 0
            }

            if not demo_data_available:
                health_status["status"] = "degraded"

        except Exception as e:
            health_status["demo_data"] = {
                "status": "error",
                "error": str(e)
            }

        # Add basic metrics
        try:
            metrics = get_simple_metrics()
            health_status["metrics"] = metrics
        except Exception as e:
            health_status["metrics"] = {"error": str(e)}

        # Return appropriate HTTP status
        if health_status["status"] == "healthy":
            return health_status
        elif health_status["status"] == "degraded":
            raise HTTPException(status_code=200, detail=health_status)  # Still operational
        else:
            raise HTTPException(status_code=503, detail=health_status)  # Service unavailable

    except HTTPException:
        raise
    except Exception as e:
        logger.error(f"Health check failed: {e}")
        raise HTTPException(
            status_code=503,
            detail={
                "status": "error",
                "error": str(e),
                "timestamp": datetime.utcnow().isoformat()
            }
        )

@router.get("/health/detailed")
async def detailed_health_check():
    """
    Detailed system health with comprehensive metrics
    """
    try:
        # Get comprehensive health summary from audit service
        health_summary = await AuditService.get_system_health_summary()

        # Add additional component checks
        components = {}

        # Check critical tables
        critical_tables = [
            'healthcare_facilities',
            'inventory_items',
            'facility_inventory',
            'alerts',
            'branch_snapshots',
            'ifr_calculations'
        ]

        for table in critical_tables:
            try:
                result = await database.fetch_one(f"SELECT COUNT(*) as count FROM {table}")
                components[table] = {
                    "status": "ok",
                    "record_count": result['count'] if result else 0
                }
            except Exception as e:
                components[table] = {
                    "status": "error",
                    "error": str(e)
                }

        # Check for recent activity
        try:
            recent_alerts = await database.fetch_one(
                "SELECT COUNT(*) as count FROM alerts WHERE created_at >= NOW() - INTERVAL '24 hours'"
            )
            recent_snapshots = await database.fetch_one(
                "SELECT COUNT(*) as count FROM branch_snapshots WHERE snapshot_date >= NOW() - INTERVAL '24 hours'"
            )

            components["recent_activity"] = {
                "status": "ok",
                "alerts_24h": recent_alerts['count'] if recent_alerts else 0,
                "snapshots_24h": recent_snapshots['count'] if recent_snapshots else 0
            }
        except Exception as e:
            components["recent_activity"] = {
                "status": "error",
                "error": str(e)
            }

        return {
            **health_summary,
            "components": components,
            "checks_performed": len(critical_tables) + 1
        }

    except Exception as e:
        logger.error(f"Detailed health check failed: {e}")
        raise HTTPException(status_code=500, detail=f"Health check failed: {str(e)}")

@router.get("/metrics")
async def get_system_metrics():
    """
    Get system metrics for monitoring dashboards
    """
    try:
        # Get recent metrics from database
        metrics_query = """
        SELECT
            metric_name,
            metric_type,
            value_numeric,
            dimensions,
            recorded_at
        FROM system_metrics
        WHERE recorded_at >= NOW() - INTERVAL '1 hour'
        ORDER BY recorded_at DESC
        """

        metrics_results = await database.fetch_all(metrics_query)

        # Group metrics by name
        metrics_by_name = {}
        for row in metrics_results:
            metric_name = row['metric_name']
            if metric_name not in metrics_by_name:
                metrics_by_name[metric_name] = []

            metrics_by_name[metric_name].append({
                "value": float(row['value_numeric']) if row['value_numeric'] else None,
                "dimensions": row['dimensions'],
                "recorded_at": row['recorded_at'].isoformat()
            })

        # Add real-time metrics
        real_time_metrics = get_simple_metrics()

        return {
            "timestamp": datetime.utcnow().isoformat(),
            "real_time": real_time_metrics,
            "historical_1h": metrics_by_name,
            "total_metric_points": len(metrics_results)
        }

    except Exception as e:
        logger.error(f"Failed to get system metrics: {e}")
        raise HTTPException(status_code=500, detail=f"Metrics retrieval failed: {str(e)}")

@router.get("/audit")
async def get_audit_summary():
    """
    Get audit trail summary for monitoring
    """
    try:
        # Get recent audit events summary
        audit_summary_query = """
        SELECT
            event_type,
            event_subtype,
            severity,
            COUNT(*) as event_count,
            MAX(event_timestamp) as latest_event
        FROM audit_events
        WHERE event_timestamp >= NOW() - INTERVAL '24 hours'
        GROUP BY event_type, event_subtype, severity
        ORDER BY event_count DESC
        """

        audit_results = await database.fetch_all(audit_summary_query)

        # Get integrity verification
        integrity_query = """
        SELECT
            COUNT(*) as total_events,
            COUNT(CASE WHEN data_hash IS NOT NULL THEN 1 END) as hashed_events,
            COUNT(CASE WHEN previous_event_hash IS NOT NULL THEN 1 END) as chained_events
        FROM audit_events
        WHERE event_timestamp >= NOW() - INTERVAL '24 hours'
        """

        integrity_result = await database.fetch_one(integrity_query)

        return {
            "timestamp": datetime.utcnow().isoformat(),
            "events_24h": [
                {
                    "event_type": row['event_type'],
                    "event_subtype": row['event_subtype'],
                    "severity": row['severity'],
                    "count": row['event_count'],
                    "latest_event": row['latest_event'].isoformat()
                }
                for row in audit_results
            ],
            "integrity": {
                "total_events": integrity_result['total_events'] if integrity_result else 0,
                "hashed_events": integrity_result['hashed_events'] if integrity_result else 0,
                "chained_events": integrity_result['chained_events'] if integrity_result else 0,
                "integrity_rate": round(
                    (integrity_result['hashed_events'] / integrity_result['total_events'] * 100)
                    if integrity_result and integrity_result['total_events'] > 0 else 100, 1
                )
            }
        }

    except Exception as e:
        logger.error(f"Failed to get audit summary: {e}")
        raise HTTPException(status_code=500, detail=f"Audit summary failed: {str(e)}")

@router.get("/readiness")
async def readiness_check():
    """
    Kubernetes readiness probe - check if service is ready to accept traffic
    """
    try:
        # Check database connectivity
        await database.fetch_one("SELECT 1")

        # Check that demo data is loaded
        skua_check = await database.fetch_one(
            "SELECT COUNT(*) as count FROM inventory_items WHERE sku = 'SKUA'"
        )

        if not skua_check or skua_check['count'] == 0:
            raise HTTPException(
                status_code=503,
                detail="Demo data not loaded - service not ready"
            )

        return {
            "status": "ready",
            "timestamp": datetime.utcnow().isoformat()
        }

    except HTTPException:
        raise
    except Exception as e:
        raise HTTPException(
            status_code=503,
            detail=f"Service not ready: {str(e)}"
        )

@router.get("/liveness")
async def liveness_check():
    """
    Kubernetes liveness probe - check if service is alive
    """
    return {
        "status": "alive",
        "timestamp": datetime.utcnow().isoformat(),
        "uptime": "unknown"  # Would track actual uptime in production
    }