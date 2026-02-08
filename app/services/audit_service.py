"""
Audit and Observability Service
Comprehensive logging and monitoring for Deep SKAI Backend
"""

import json
import hashlib
import time
from datetime import datetime, timedelta
from typing import Dict, List, Optional, Any
from uuid import uuid4
import logging
from app.database import database

logger = logging.getLogger(__name__)

class AuditService:
    """Service for audit logging and system observability"""

    @staticmethod
    async def create_audit_event(
        event_type: str,
        event_subtype: str,
        event_description: str,
        event_data: Optional[Dict] = None,
        user_id: Optional[str] = None,
        facility_id: Optional[str] = None,
        item_id: Optional[str] = None,
        alert_id: Optional[str] = None,
        severity: str = "info",
        correlation_id: Optional[str] = None,
        before_state: Optional[Dict] = None,
        after_state: Optional[Dict] = None
    ) -> str:
        """
        Create a comprehensive audit event with integrity verification
        """
        try:
            # Get previous event hash for chain integrity
            previous_hash_query = """
            SELECT data_hash FROM audit_events
            ORDER BY created_at DESC
            LIMIT 1
            """
            previous_result = await database.fetch_one(previous_hash_query)
            previous_hash = previous_result['data_hash'] if previous_result else None

            # Generate integrity hash
            hash_input = {
                'event_type': event_type,
                'event_subtype': event_subtype,
                'event_description': event_description,
                'event_data': event_data,
                'timestamp': datetime.utcnow().isoformat(),
                'previous_hash': previous_hash
            }

            data_hash = hashlib.sha256(
                json.dumps(hash_input, sort_keys=True).encode()
            ).hexdigest()

            # Create audit event
            audit_id = str(uuid4())
            insert_query = """
            INSERT INTO audit_events (
                id, event_type, event_subtype, event_description, event_data,
                user_id, facility_id, item_id, alert_id, severity, correlation_id,
                before_state, after_state, data_hash, previous_event_hash
            ) VALUES (
                :id, :event_type, :event_subtype, :event_description, :event_data,
                :user_id, :facility_id, :item_id, :alert_id, :severity, :correlation_id,
                :before_state, :after_state, :data_hash, :previous_event_hash
            )
            """

            await database.execute(insert_query, values={
                "id": audit_id,
                "event_type": event_type,
                "event_subtype": event_subtype,
                "event_description": event_description,
                "event_data": json.dumps(event_data) if event_data else None,
                "user_id": user_id,
                "facility_id": facility_id,
                "item_id": item_id,
                "alert_id": alert_id,
                "severity": severity,
                "correlation_id": correlation_id,
                "before_state": json.dumps(before_state) if before_state else None,
                "after_state": json.dumps(after_state) if after_state else None,
                "data_hash": data_hash,
                "previous_event_hash": previous_hash
            })

            logger.info(f"Created audit event {audit_id}: {event_type}.{event_subtype}")
            return audit_id

        except Exception as e:
            logger.error(f"Failed to create audit event: {e}")
            raise

    @staticmethod
    async def record_system_metric(
        metric_name: str,
        metric_type: str,
        value_numeric: Optional[float] = None,
        value_text: Optional[str] = None,
        value_json: Optional[Dict] = None,
        dimensions: Optional[Dict] = None,
        facility_id: Optional[str] = None,
        time_window_start: Optional[datetime] = None,
        time_window_end: Optional[datetime] = None
    ) -> str:
        """
        Record system metric for monitoring and alerting
        """
        try:
            metric_id = str(uuid4())
            insert_query = """
            INSERT INTO system_metrics (
                id, metric_name, metric_type, value_numeric, value_text, value_json,
                dimensions, facility_id, time_window_start, time_window_end
            ) VALUES (
                :id, :metric_name, :metric_type, :value_numeric, :value_text, :value_json,
                :dimensions, :facility_id, :time_window_start, :time_window_end
            )
            """

            await database.execute(insert_query, values={
                "id": metric_id,
                "metric_name": metric_name,
                "metric_type": metric_type,
                "value_numeric": value_numeric,
                "value_text": value_text,
                "value_json": json.dumps(value_json) if value_json else None,
                "dimensions": json.dumps(dimensions) if dimensions else None,
                "facility_id": facility_id,
                "time_window_start": time_window_start,
                "time_window_end": time_window_end
            })

            return metric_id

        except Exception as e:
            logger.error(f"Failed to record metric {metric_name}: {e}")
            raise

    @staticmethod
    async def log_api_request(
        method: str,
        endpoint: str,
        user_id: Optional[str] = None,
        source_ip: Optional[str] = None,
        user_agent: Optional[str] = None,
        query_params: Optional[Dict] = None,
        request_body_size: Optional[int] = None,
        response_status: Optional[int] = None,
        response_body_size: Optional[int] = None,
        duration_ms: Optional[int] = None,
        error_message: Optional[str] = None
    ) -> str:
        """
        Log API request for performance monitoring and debugging
        """
        try:
            log_id = str(uuid4())
            insert_query = """
            INSERT INTO api_request_logs (
                id, method, endpoint, user_id, source_ip, user_agent,
                query_params, request_body_size, response_status,
                response_body_size, duration_ms, error_message
            ) VALUES (
                :id, :method, :endpoint, :user_id, :source_ip, :user_agent,
                :query_params, :request_body_size, :response_status,
                :response_body_size, :duration_ms, :error_message
            )
            """

            await database.execute(insert_query, values={
                "id": log_id,
                "method": method,
                "endpoint": endpoint,
                "user_id": user_id,
                "source_ip": source_ip,
                "user_agent": user_agent,
                "query_params": json.dumps(query_params) if query_params else None,
                "request_body_size": request_body_size,
                "response_status": response_status,
                "response_body_size": response_body_size,
                "duration_ms": duration_ms,
                "error_message": error_message
            })

            return log_id

        except Exception as e:
            logger.error(f"Failed to log API request: {e}")
            raise

    @staticmethod
    async def track_alert_lifecycle(
        alert_id: str,
        event_type: str,
        user_id: Optional[str] = None,
        previous_status: Optional[str] = None,
        new_status: Optional[str] = None,
        event_data: Optional[Dict] = None,
        notes: Optional[str] = None,
        sla_target_hours: Optional[int] = None
    ) -> str:
        """
        Track alert lifecycle events for SLA monitoring
        """
        try:
            # Calculate SLA metrics if this is a resolution
            sla_actual_hours = None
            sla_met = None

            if event_type in ['resolved', 'closed'] and sla_target_hours:
                # Get alert creation time
                alert_query = "SELECT created_at FROM alerts WHERE id = :alert_id"
                alert_result = await database.fetch_one(alert_query, values={"alert_id": alert_id})

                if alert_result:
                    created_at = alert_result['created_at']
                    resolution_time = datetime.utcnow()
                    sla_actual_hours = (resolution_time - created_at).total_seconds() / 3600
                    sla_met = sla_actual_hours <= sla_target_hours

            lifecycle_id = str(uuid4())
            insert_query = """
            INSERT INTO alert_lifecycle (
                id, alert_id, event_type, user_id, previous_status, new_status,
                event_data, notes, sla_target_hours, sla_actual_hours, sla_met
            ) VALUES (
                :id, :alert_id, :event_type, :user_id, :previous_status, :new_status,
                :event_data, :notes, :sla_target_hours, :sla_actual_hours, :sla_met
            )
            """

            await database.execute(insert_query, values={
                "id": lifecycle_id,
                "alert_id": alert_id,
                "event_type": event_type,
                "user_id": user_id,
                "previous_status": previous_status,
                "new_status": new_status,
                "event_data": json.dumps(event_data) if event_data else None,
                "notes": notes,
                "sla_target_hours": sla_target_hours,
                "sla_actual_hours": sla_actual_hours,
                "sla_met": sla_met
            })

            # Also create audit event
            await AuditService.create_audit_event(
                event_type="alert_lifecycle",
                event_subtype=event_type,
                event_description=f"Alert {alert_id} {event_type}",
                event_data={
                    "alert_id": alert_id,
                    "previous_status": previous_status,
                    "new_status": new_status,
                    "sla_met": sla_met
                },
                user_id=user_id,
                alert_id=alert_id,
                severity="info"
            )

            return lifecycle_id

        except Exception as e:
            logger.error(f"Failed to track alert lifecycle: {e}")
            raise

    @staticmethod
    async def run_data_quality_check(
        check_name: str,
        check_type: str,
        check_query: str,
        expected_result: Optional[Dict] = None,
        table_name: Optional[str] = None,
        facility_id: Optional[str] = None
    ) -> Dict:
        """
        Run data quality check and record results
        """
        try:
            start_time = time.time()

            # Execute quality check query
            actual_result = await database.fetch_all(check_query)
            execution_time = int((time.time() - start_time) * 1000)

            # Determine if check passed
            passed = True
            score = 100.0
            issue_count = 0
            issue_description = None

            # Simple pass/fail logic (can be enhanced based on check type)
            if check_type == 'completeness':
                # Check for null values or missing data
                if actual_result:
                    total_records = actual_result[0].get('total_count', 0)
                    null_records = actual_result[0].get('null_count', 0)
                    if total_records > 0:
                        score = ((total_records - null_records) / total_records) * 100
                        passed = score >= 95.0  # 95% completeness threshold
                        issue_count = null_records

            elif check_type == 'consistency':
                # Check for data inconsistencies
                if actual_result:
                    inconsistent_records = actual_result[0].get('inconsistent_count', 0)
                    total_records = actual_result[0].get('total_count', 1)
                    score = ((total_records - inconsistent_records) / total_records) * 100
                    passed = score >= 98.0  # 98% consistency threshold
                    issue_count = inconsistent_records

            # Record results
            check_id = str(uuid4())
            insert_query = """
            INSERT INTO data_quality_checks (
                id, check_name, check_type, table_name, facility_id,
                check_query, expected_result, actual_result, passed, score,
                issue_count, issue_description, execution_duration_ms
            ) VALUES (
                :id, :check_name, :check_type, :table_name, :facility_id,
                :check_query, :expected_result, :actual_result, :passed, :score,
                :issue_count, :issue_description, :execution_duration_ms
            )
            """

            await database.execute(insert_query, values={
                "id": check_id,
                "check_name": check_name,
                "check_type": check_type,
                "table_name": table_name,
                "facility_id": facility_id,
                "check_query": check_query,
                "expected_result": json.dumps(expected_result) if expected_result else None,
                "actual_result": json.dumps([dict(row) for row in actual_result]),
                "passed": passed,
                "score": score,
                "issue_count": issue_count,
                "issue_description": issue_description,
                "execution_duration_ms": execution_time
            })

            # Create audit event for quality check
            await AuditService.create_audit_event(
                event_type="data_quality",
                event_subtype=check_type,
                event_description=f"Data quality check: {check_name}",
                event_data={
                    "check_name": check_name,
                    "passed": passed,
                    "score": score,
                    "issue_count": issue_count
                },
                facility_id=facility_id,
                severity="warning" if not passed else "info"
            )

            return {
                "check_id": check_id,
                "check_name": check_name,
                "passed": passed,
                "score": score,
                "issue_count": issue_count,
                "execution_time_ms": execution_time
            }

        except Exception as e:
            logger.error(f"Data quality check {check_name} failed: {e}")
            raise

    @staticmethod
    async def get_system_health_summary() -> Dict:
        """
        Get comprehensive system health summary
        """
        try:
            # Get recent error rates
            error_rate_query = """
            SELECT
                COUNT(*) as total_requests,
                COUNT(CASE WHEN response_status >= 400 THEN 1 END) as error_requests,
                AVG(duration_ms) as avg_response_time,
                MAX(duration_ms) as max_response_time
            FROM api_request_logs
            WHERE request_timestamp >= NOW() - INTERVAL '1 hour'
            """

            error_result = await database.fetch_one(error_rate_query)

            # Get recent audit events by severity
            audit_summary_query = """
            SELECT
                severity,
                COUNT(*) as event_count
            FROM audit_events
            WHERE event_timestamp >= NOW() - INTERVAL '1 hour'
            GROUP BY severity
            """

            audit_results = await database.fetch_all(audit_summary_query)

            # Get data quality summary
            quality_summary_query = """
            SELECT
                AVG(score) as avg_quality_score,
                COUNT(CASE WHEN passed = false THEN 1 END) as failed_checks,
                COUNT(*) as total_checks
            FROM data_quality_checks
            WHERE check_timestamp >= NOW() - INTERVAL '24 hours'
            """

            quality_result = await database.fetch_one(quality_summary_query)

            # Get alert SLA performance
            sla_summary_query = """
            SELECT
                COUNT(*) as total_alerts,
                COUNT(CASE WHEN sla_met = true THEN 1 END) as sla_met_count,
                AVG(sla_actual_hours) as avg_resolution_hours
            FROM alert_lifecycle
            WHERE event_timestamp >= NOW() - INTERVAL '24 hours'
              AND event_type = 'resolved'
            """

            sla_result = await database.fetch_one(sla_summary_query)

            # Compile health summary
            total_requests = error_result['total_requests'] if error_result else 0
            error_requests = error_result['error_requests'] if error_result else 0
            error_rate = (error_requests / total_requests * 100) if total_requests > 0 else 0

            audit_by_severity = {row['severity']: row['event_count'] for row in audit_results}

            avg_quality_score = float(quality_result['avg_quality_score']) if quality_result and quality_result['avg_quality_score'] else 100.0
            failed_checks = quality_result['failed_checks'] if quality_result else 0

            sla_met_count = sla_result['sla_met_count'] if sla_result else 0
            total_alerts = sla_result['total_alerts'] if sla_result else 0
            sla_compliance = (sla_met_count / total_alerts * 100) if total_alerts > 0 else 100.0

            # Determine overall health status
            health_status = "healthy"
            if error_rate > 5 or avg_quality_score < 90 or sla_compliance < 90:
                health_status = "degraded"
            if error_rate > 15 or avg_quality_score < 70 or sla_compliance < 70:
                health_status = "unhealthy"

            return {
                "overall_status": health_status,
                "timestamp": datetime.utcnow().isoformat(),
                "api_performance": {
                    "total_requests_1h": total_requests,
                    "error_rate_percent": round(error_rate, 2),
                    "avg_response_time_ms": float(error_result['avg_response_time']) if error_result and error_result['avg_response_time'] else 0,
                    "max_response_time_ms": error_result['max_response_time'] if error_result else 0
                },
                "audit_events_1h": audit_by_severity,
                "data_quality_24h": {
                    "avg_score": round(avg_quality_score, 1),
                    "failed_checks": failed_checks,
                    "total_checks": quality_result['total_checks'] if quality_result else 0
                },
                "alert_sla_24h": {
                    "compliance_percent": round(sla_compliance, 1),
                    "total_alerts_resolved": total_alerts,
                    "avg_resolution_hours": float(sla_result['avg_resolution_hours']) if sla_result and sla_result['avg_resolution_hours'] else 0
                }
            }

        except Exception as e:
            logger.error(f"Failed to get system health summary: {e}")
            return {
                "overall_status": "error",
                "error": str(e),
                "timestamp": datetime.utcnow().isoformat()
            }

    @staticmethod
    async def get_audit_trail(
        event_type: Optional[str] = None,
        facility_id: Optional[str] = None,
        user_id: Optional[str] = None,
        hours_back: int = 24,
        limit: int = 100
    ) -> List[Dict]:
        """
        Get audit trail with filtering options
        """
        try:
            base_query = """
            SELECT
                ae.*,
                u.name as user_name,
                f.name as facility_name
            FROM audit_events ae
            LEFT JOIN users u ON ae.user_id = u.id
            LEFT JOIN healthcare_facilities f ON ae.facility_id = f.id
            WHERE ae.event_timestamp >= :start_time
            """

            values = {"start_time": datetime.utcnow() - timedelta(hours=hours_back)}
            conditions = []

            if event_type:
                conditions.append("ae.event_type = :event_type")
                values["event_type"] = event_type

            if facility_id:
                conditions.append("ae.facility_id = :facility_id")
                values["facility_id"] = facility_id

            if user_id:
                conditions.append("ae.user_id = :user_id")
                values["user_id"] = user_id

            if conditions:
                base_query += " AND " + " AND ".join(conditions)

            base_query += " ORDER BY ae.event_timestamp DESC LIMIT :limit"
            values["limit"] = limit

            results = await database.fetch_all(base_query, values=values)

            return [
                {
                    "id": row['id'],
                    "event_type": row['event_type'],
                    "event_subtype": row['event_subtype'],
                    "event_description": row['event_description'],
                    "event_data": json.loads(row['event_data']) if row['event_data'] else None,
                    "user_name": row['user_name'],
                    "facility_name": row['facility_name'],
                    "severity": row['severity'],
                    "event_timestamp": row['event_timestamp'].isoformat(),
                    "data_hash": row['data_hash']
                }
                for row in results
            ]

        except Exception as e:
            logger.error(f"Failed to get audit trail: {e}")
            raise