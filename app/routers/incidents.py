"""
Incidents API Router - Supply chain incident management
"""

from fastapi import APIRouter, HTTPException, Query
from typing import Optional
from datetime import datetime, timedelta
from app.database import database
import logging

logger = logging.getLogger(__name__)
router = APIRouter()

@router.get("/")
async def get_incidents(
    status: Optional[str] = Query(None, description="Filter by incident status"),
    severity: Optional[str] = Query(None, description="Filter by severity"),
    incident_type: Optional[str] = Query(None, description="Filter by incident type"),
    facility_id: Optional[str] = Query(None, description="Filter by facility"),
    days: int = Query(30, description="Days to look back for incidents"),
    limit: int = Query(50, description="Maximum number of incidents to return")
):
    """Get list of supply chain incidents with optional filtering"""
    try:
        base_query = """
        SELECT
            i.id, i.incident_number, i.title, i.description, i.severity, i.status,
            i.priority, i.incident_type, i.impact_level, i.occurred_at, i.detected_at,
            i.resolved_at, i.location_description,
            f.name as facility_name, f.city, f.state,
            u1.name as assigned_to_name, u1.role as assigned_to_role,
            u2.name as created_by_name, u2.role as created_by_role,
            COUNT(DISTINCT ira.id) as required_actions_count,
            COUNT(DISTINCT a.id) as related_alerts_count
        FROM incidents i
        LEFT JOIN healthcare_facilities f ON i.facility_id = f.id
        LEFT JOIN users u1 ON i.assigned_to = u1.id
        LEFT JOIN users u2 ON i.created_by = u2.id
        LEFT JOIN incident_required_actions ira ON i.id = ira.incident_id
        LEFT JOIN alerts a ON i.id = a.incident_id
        WHERE i.occurred_at >= :start_date
        """

        values = {"start_date": datetime.utcnow() - timedelta(days=days)}
        conditions = []

        if status:
            conditions.append("i.status = :status")
            values["status"] = status

        if severity:
            conditions.append("i.severity = :severity")
            values["severity"] = severity

        if incident_type:
            conditions.append("i.incident_type = :incident_type")
            values["incident_type"] = incident_type

        if facility_id:
            conditions.append("i.facility_id = :facility_id")
            values["facility_id"] = facility_id

        if conditions:
            base_query += " AND " + " AND ".join(conditions)

        base_query += """
        GROUP BY i.id, i.incident_number, i.title, i.description, i.severity, i.status,
                 i.priority, i.incident_type, i.impact_level, i.occurred_at, i.detected_at,
                 i.resolved_at, i.location_description, f.name, f.city, f.state,
                 u1.name, u1.role, u2.name, u2.role
        ORDER BY i.occurred_at DESC
        LIMIT :limit
        """
        values["limit"] = limit

        results = await database.fetch_all(base_query, values=values)

        return {
            "incidents": [
                {
                    "id": row['id'],
                    "incident_number": row['incident_number'],
                    "title": row['title'],
                    "description": row['description'],
                    "severity": row['severity'],
                    "status": row['status'],
                    "priority": row['priority'],
                    "incident_type": row['incident_type'],
                    "impact_level": row['impact_level'],
                    "facility": {
                        "name": row['facility_name'],
                        "city": row['city'],
                        "state": row['state']
                    } if row['facility_name'] else None,
                    "location_description": row['location_description'],
                    "assigned_to": {
                        "name": row['assigned_to_name'],
                        "role": row['assigned_to_role']
                    } if row['assigned_to_name'] else None,
                    "created_by": {
                        "name": row['created_by_name'],
                        "role": row['created_by_role']
                    } if row['created_by_name'] else None,
                    "occurred_at": row['occurred_at'].isoformat(),
                    "detected_at": row['detected_at'].isoformat() if row['detected_at'] else None,
                    "resolved_at": row['resolved_at'].isoformat() if row['resolved_at'] else None,
                    "required_actions_count": row['required_actions_count'],
                    "related_alerts_count": row['related_alerts_count']
                }
                for row in results
            ],
            "total_count": len(results),
            "filters_applied": {
                "status": status,
                "severity": severity,
                "incident_type": incident_type,
                "facility_id": facility_id,
                "days": days
            }
        }

    except Exception as e:
        logger.error(f"Error getting incidents: {e}")
        raise HTTPException(status_code=500, detail=f"Internal server error: {str(e)}")

@router.get("/{incident_id}")
async def get_incident_details(incident_id: str):
    """Get detailed information for a specific incident"""
    try:
        # Get incident details
        incident_query = """
        SELECT
            i.*,
            f.name as facility_name, f.address, f.city, f.state,
            u1.name as assigned_to_name, u1.role as assigned_to_role, u1.email as assigned_to_email,
            u2.name as created_by_name, u2.role as created_by_role, u2.email as created_by_email
        FROM incidents i
        LEFT JOIN healthcare_facilities f ON i.facility_id = f.id
        LEFT JOIN users u1 ON i.assigned_to = u1.id
        LEFT JOIN users u2 ON i.created_by = u2.id
        WHERE i.id = :incident_id
        """

        incident_result = await database.fetch_one(incident_query, values={"incident_id": incident_id})

        if not incident_result:
            raise HTTPException(status_code=404, detail="Incident not found")

        # Get required actions
        actions_query = """
        SELECT
            ira.*,
            u.name as assigned_to_name,
            u.role as assigned_to_role
        FROM incident_required_actions ira
        LEFT JOIN users u ON ira.assigned_to = u.id
        WHERE ira.incident_id = :incident_id
        ORDER BY ira.action_description
        """

        actions_results = await database.fetch_all(actions_query, values={"incident_id": incident_id})

        # Get affected departments
        departments_query = """
        SELECT department_name
        FROM incident_affected_departments
        WHERE incident_id = :incident_id
        ORDER BY department_name
        """

        departments_results = await database.fetch_all(departments_query, values={"incident_id": incident_id})

        # Get stakeholders
        stakeholders_query = """
        SELECT
            stakeholder_name, stakeholder_role,
            u.email as stakeholder_email
        FROM incident_stakeholders ins
        LEFT JOIN users u ON ins.user_id = u.id
        WHERE ins.incident_id = :incident_id
        ORDER BY stakeholder_name
        """

        stakeholders_results = await database.fetch_all(stakeholders_query, values={"incident_id": incident_id})

        # Get related alerts
        alerts_query = """
        SELECT
            id, alert_type, title, message, severity, status, created_at
        FROM alerts
        WHERE incident_id = :incident_id
        ORDER BY created_at DESC
        """

        alerts_results = await database.fetch_all(alerts_query, values={"incident_id": incident_id})

        # Get regulatory context if available
        regulatory_query = """
        SELECT *
        FROM incident_regulatory_context
        WHERE incident_id = :incident_id
        """

        regulatory_result = await database.fetch_one(regulatory_query, values={"incident_id": incident_id})

        return {
            "incident": {
                "id": incident_result['id'],
                "incident_number": incident_result['incident_number'],
                "title": incident_result['title'],
                "description": incident_result['description'],
                "severity": incident_result['severity'],
                "status": incident_result['status'],
                "priority": incident_result['priority'],
                "incident_type": incident_result['incident_type'],
                "impact_level": incident_result['impact_level'],
                "facility": {
                    "id": incident_result['facility_id'],
                    "name": incident_result['facility_name'],
                    "address": incident_result['address'],
                    "city": incident_result['city'],
                    "state": incident_result['state']
                } if incident_result['facility_id'] else None,
                "location_description": incident_result['location_description'],
                "assigned_to": {
                    "name": incident_result['assigned_to_name'],
                    "role": incident_result['assigned_to_role'],
                    "email": incident_result['assigned_to_email']
                } if incident_result['assigned_to_name'] else None,
                "created_by": {
                    "name": incident_result['created_by_name'],
                    "role": incident_result['created_by_role'],
                    "email": incident_result['created_by_email']
                } if incident_result['created_by_name'] else None,
                "occurred_at": incident_result['occurred_at'].isoformat(),
                "detected_at": incident_result['detected_at'].isoformat() if incident_result['detected_at'] else None,
                "resolved_at": incident_result['resolved_at'].isoformat() if incident_result['resolved_at'] else None,
                "supply_chain_event_id": incident_result['supply_chain_event_id']
            },
            "required_actions": [
                {
                    "id": row['id'],
                    "action_description": row['action_description'],
                    "is_completed": row['is_completed'],
                    "completed_at": row['completed_at'].isoformat() if row['completed_at'] else None,
                    "assigned_to": {
                        "name": row['assigned_to_name'],
                        "role": row['assigned_to_role']
                    } if row['assigned_to_name'] else None
                }
                for row in actions_results
            ],
            "affected_departments": [row['department_name'] for row in departments_results],
            "stakeholders": [
                {
                    "name": row['stakeholder_name'],
                    "role": row['stakeholder_role'],
                    "email": row['stakeholder_email']
                }
                for row in stakeholders_results
            ],
            "related_alerts": [
                {
                    "id": row['id'],
                    "alert_type": row['alert_type'],
                    "title": row['title'],
                    "message": row['message'],
                    "severity": row['severity'],
                    "status": row['status'],
                    "created_at": row['created_at'].isoformat()
                }
                for row in alerts_results
            ],
            "regulatory_context": {
                "fda_class": regulatory_result['fda_class'],
                "sterile_processing_required": regulatory_result['sterile_processing_required'],
                "expiration_considerations": regulatory_result['expiration_considerations']
            } if regulatory_result else None
        }

    except Exception as e:
        logger.error(f"Error getting incident details for {incident_id}: {e}")
        raise HTTPException(status_code=500, detail=f"Internal server error: {str(e)}")

@router.get("/types/summary")
async def get_incident_types_summary(days: int = Query(90, description="Days to look back")):
    """Get summary of incident types and their frequency"""
    try:
        query = """
        SELECT
            incident_type,
            COUNT(*) as incident_count,
            AVG(EXTRACT(EPOCH FROM (COALESCE(resolved_at, NOW()) - occurred_at))/3600) as avg_resolution_hours,
            COUNT(CASE WHEN status = 'resolved' THEN 1 END) as resolved_count,
            COUNT(CASE WHEN severity = 'critical' THEN 1 END) as critical_count
        FROM incidents
        WHERE occurred_at >= :start_date
        GROUP BY incident_type
        ORDER BY incident_count DESC
        """

        values = {"start_date": datetime.utcnow() - timedelta(days=days)}
        results = await database.fetch_all(query, values=values)

        return {
            "incident_types": [
                {
                    "type": row['incident_type'],
                    "incident_count": row['incident_count'],
                    "avg_resolution_hours": round(float(row['avg_resolution_hours']), 1) if row['avg_resolution_hours'] else None,
                    "resolved_count": row['resolved_count'],
                    "critical_count": row['critical_count'],
                    "resolution_rate": round(row['resolved_count'] / row['incident_count'] * 100, 1) if row['incident_count'] > 0 else 0
                }
                for row in results
            ],
            "time_period_days": days,
            "total_incidents": sum(row['incident_count'] for row in results)
        }

    except Exception as e:
        logger.error(f"Error getting incident types summary: {e}")
        raise HTTPException(status_code=500, detail=f"Internal server error: {str(e)}")