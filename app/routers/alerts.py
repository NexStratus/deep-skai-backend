"""
Alerts API Router - Real-time alert management
"""

from fastapi import APIRouter, HTTPException, Query
from typing import List, Optional
from datetime import datetime, timedelta
from app.database import database
from app.models.schemas import Alert, AlertSeverity, AlertStatus
import logging

logger = logging.getLogger(__name__)
router = APIRouter()

@router.get("/")
async def get_alerts(
    status: Optional[AlertStatus] = Query(None, description="Filter by alert status"),
    severity: Optional[AlertSeverity] = Query(None, description="Filter by severity"),
    facility_id: Optional[str] = Query(None, description="Filter by facility"),
    alert_type: Optional[str] = Query(None, description="Filter by alert type"),
    hours: int = Query(24, description="Hours to look back for alerts"),
    limit: int = Query(100, description="Maximum number of alerts to return")
):
    """Get alerts with optional filtering"""
    try:
        # Build dynamic query
        base_query = """
        SELECT
            a.id, a.alert_type, a.title, a.message, a.severity, a.status,
            a.facility_id, a.incident_id, a.created_at, a.acknowledged_at,
            a.resolved_at, a.source,
            f.name as facility_name,
            f.city, f.state,
            i.incident_number, i.title as incident_title
        FROM alerts a
        LEFT JOIN healthcare_facilities f ON a.facility_id = f.id
        LEFT JOIN incidents i ON a.incident_id = i.id
        WHERE a.created_at >= :start_time
        """

        values = {"start_time": datetime.utcnow() - timedelta(hours=hours)}
        conditions = []

        if status:
            conditions.append("a.status = :status")
            values["status"] = status.value

        if severity:
            conditions.append("a.severity = :severity")
            values["severity"] = severity.value

        if facility_id:
            conditions.append("a.facility_id = :facility_id")
            values["facility_id"] = facility_id

        if alert_type:
            conditions.append("a.alert_type = :alert_type")
            values["alert_type"] = alert_type

        if conditions:
            base_query += " AND " + " AND ".join(conditions)

        base_query += " ORDER BY a.created_at DESC LIMIT :limit"
        values["limit"] = limit

        results = await database.fetch_all(base_query, values=values)

        # Get summary statistics
        summary_query = """
        SELECT
            COUNT(*) as total_count,
            SUM(CASE WHEN severity = 'critical' THEN 1 ELSE 0 END) as critical_count,
            SUM(CASE WHEN severity = 'warning' THEN 1 ELSE 0 END) as warning_count,
            SUM(CASE WHEN severity = 'info' THEN 1 ELSE 0 END) as info_count,
            SUM(CASE WHEN status = 'active' THEN 1 ELSE 0 END) as active_count
        FROM alerts
        WHERE created_at >= :start_time
        """

        if conditions:
            summary_query += " AND " + " AND ".join(conditions)

        summary_result = await database.fetch_one(summary_query, values=values)

        # Get facility breakdown
        facility_query = """
        SELECT
            f.name as facility_name,
            COUNT(*) as alert_count
        FROM alerts a
        JOIN healthcare_facilities f ON a.facility_id = f.id
        WHERE a.created_at >= :start_time
        """

        if conditions:
            facility_query += " AND " + " AND ".join(conditions)

        facility_query += " GROUP BY f.id, f.name ORDER BY alert_count DESC"

        facility_results = await database.fetch_all(facility_query, values=values)

        return {
            "alerts": [
                {
                    "id": row['id'],
                    "alert_type": row['alert_type'],
                    "title": row['title'],
                    "message": row['message'],
                    "severity": row['severity'],
                    "status": row['status'],
                    "facility": {
                        "id": row['facility_id'],
                        "name": row['facility_name'],
                        "city": row['city'],
                        "state": row['state']
                    } if row['facility_id'] else None,
                    "incident": {
                        "id": row['incident_id'],
                        "number": row['incident_number'],
                        "title": row['incident_title']
                    } if row['incident_id'] else None,
                    "created_at": row['created_at'].isoformat(),
                    "acknowledged_at": row['acknowledged_at'].isoformat() if row['acknowledged_at'] else None,
                    "resolved_at": row['resolved_at'].isoformat() if row['resolved_at'] else None,
                    "source": row['source']
                }
                for row in results
            ],
            "summary": {
                "total_count": summary_result['total_count'],
                "critical_count": summary_result['critical_count'],
                "warning_count": summary_result['warning_count'],
                "info_count": summary_result['info_count'],
                "active_count": summary_result['active_count']
            },
            "facility_breakdown": [
                {
                    "facility_name": row['facility_name'],
                    "alert_count": row['alert_count']
                }
                for row in facility_results
            ],
            "filters_applied": {
                "status": status.value if status else None,
                "severity": severity.value if severity else None,
                "facility_id": facility_id,
                "alert_type": alert_type,
                "hours": hours
            }
        }

    except Exception as e:
        logger.error(f"Error getting alerts: {e}")
        raise HTTPException(status_code=500, detail=f"Internal server error: {str(e)}")

@router.get("/{alert_id}")
async def get_alert_details(alert_id: str):
    """Get detailed information for a specific alert"""
    try:
        # Get alert details
        alert_query = """
        SELECT
            a.*,
            f.name as facility_name, f.city, f.state,
            i.incident_number, i.title as incident_title, i.description as incident_description
        FROM alerts a
        LEFT JOIN healthcare_facilities f ON a.facility_id = f.id
        LEFT JOIN incidents i ON a.incident_id = i.id
        WHERE a.id = :alert_id
        """

        alert_result = await database.fetch_one(alert_query, values={"alert_id": alert_id})

        if not alert_result:
            raise HTTPException(status_code=404, detail="Alert not found")

        # Get related action recommendations
        actions_query = """
        SELECT
            ar.*,
            u.name as assigned_to_name,
            u.role as assigned_to_role
        FROM action_recommendations ar
        LEFT JOIN users u ON ar.assigned_to = u.id
        WHERE ar.alert_id = :alert_id
        ORDER BY ar.priority
        """

        actions_results = await database.fetch_all(actions_query, values={"alert_id": alert_id})

        # Get revenue impact if exists
        revenue_query = """
        SELECT
            rie.*,
            pt.name as procedure_name
        FROM revenue_impact_events rie
        LEFT JOIN procedure_types pt ON rie.procedure_type_id = pt.id
        WHERE rie.alert_id = :alert_id
        """

        revenue_result = await database.fetch_one(revenue_query, values={"alert_id": alert_id})

        return {
            "alert": {
                "id": alert_result['id'],
                "alert_type": alert_result['alert_type'],
                "title": alert_result['title'],
                "message": alert_result['message'],
                "severity": alert_result['severity'],
                "status": alert_result['status'],
                "facility": {
                    "id": alert_result['facility_id'],
                    "name": alert_result['facility_name'],
                    "city": alert_result['city'],
                    "state": alert_result['state']
                } if alert_result['facility_id'] else None,
                "incident": {
                    "id": alert_result['incident_id'],
                    "number": alert_result['incident_number'],
                    "title": alert_result['incident_title'],
                    "description": alert_result['incident_description']
                } if alert_result['incident_id'] else None,
                "created_at": alert_result['created_at'].isoformat(),
                "acknowledged_at": alert_result['acknowledged_at'].isoformat() if alert_result['acknowledged_at'] else None,
                "resolved_at": alert_result['resolved_at'].isoformat() if alert_result['resolved_at'] else None,
                "source": alert_result['source']
            },
            "action_recommendations": [
                {
                    "id": row['id'],
                    "target_role": row['target_role'],
                    "priority": row['priority'],
                    "action_type": row['action_type'],
                    "title": row['title'],
                    "description": row['description'],
                    "sla_hours": row['sla_hours'],
                    "estimated_cost": float(row['estimated_cost']) if row['estimated_cost'] else None,
                    "estimated_revenue_impact": float(row['estimated_revenue_impact']) if row['estimated_revenue_impact'] else None,
                    "status": row['status'],
                    "assigned_to": {
                        "name": row['assigned_to_name'],
                        "role": row['assigned_to_role']
                    } if row['assigned_to_name'] else None
                }
                for row in actions_results
            ],
            "revenue_impact": {
                "procedures_at_risk": revenue_result['procedures_at_risk'],
                "avg_reimbursement": float(revenue_result['avg_reimbursement']),
                "total_revenue_at_risk": float(revenue_result['total_revenue_at_risk']),
                "procedure_type": revenue_result['procedure_name'],
                "resolution_status": revenue_result['resolution_status']
            } if revenue_result else None
        }

    except Exception as e:
        logger.error(f"Error getting alert details for {alert_id}: {e}")
        raise HTTPException(status_code=500, detail=f"Internal server error: {str(e)}")

@router.post("/{alert_id}/acknowledge")
async def acknowledge_alert(alert_id: str):
    """Acknowledge an alert"""
    try:
        # Update alert status
        update_query = """
        UPDATE alerts
        SET status = 'acknowledged', acknowledged_at = NOW()
        WHERE id = :alert_id AND status = 'active'
        """

        result = await database.execute(update_query, values={"alert_id": alert_id})

        if result == 0:
            raise HTTPException(status_code=404, detail="Alert not found or already acknowledged")

        return {"message": "Alert acknowledged successfully", "alert_id": alert_id}

    except Exception as e:
        logger.error(f"Error acknowledging alert {alert_id}: {e}")
        raise HTTPException(status_code=500, detail=f"Internal server error: {str(e)}")

@router.post("/{alert_id}/resolve")
async def resolve_alert(alert_id: str):
    """Resolve an alert"""
    try:
        # Update alert status
        update_query = """
        UPDATE alerts
        SET status = 'resolved', resolved_at = NOW()
        WHERE id = :alert_id AND status IN ('active', 'acknowledged')
        """

        result = await database.execute(update_query, values={"alert_id": alert_id})

        if result == 0:
            raise HTTPException(status_code=404, detail="Alert not found or already resolved")

        return {"message": "Alert resolved successfully", "alert_id": alert_id}

    except Exception as e:
        logger.error(f"Error resolving alert {alert_id}: {e}")
        raise HTTPException(status_code=500, detail=f"Internal server error: {str(e)}")