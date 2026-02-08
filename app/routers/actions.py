"""
Action Management API Router
Acknowledgment, completion, and SLA tracking for action recommendations
"""

from fastapi import APIRouter, HTTPException, Query
from typing import Optional, List
from datetime import datetime
from pydantic import BaseModel
from app.database import database
from app.services.audit_service import AuditService
from app.services.revenue_service import RevenueService
import logging

logger = logging.getLogger(__name__)
router = APIRouter()

# Request models
class ActionAcknowledgment(BaseModel):
    notes: Optional[str] = None
    estimated_completion_time: Optional[datetime] = None

class ActionCompletion(BaseModel):
    completion_notes: str
    actual_cost: Optional[float] = None
    actual_revenue_impact: Optional[float] = None
    procedures_preserved: Optional[int] = None
    procedures_delayed: Optional[int] = None
    procedures_cancelled: Optional[int] = None

class ActionUpdate(BaseModel):
    status: str  # 'pending', 'acknowledged', 'in_progress', 'completed', 'cancelled'
    notes: Optional[str] = None
    progress_percentage: Optional[int] = None

@router.get("/")
async def get_actions(
    target_role: Optional[str] = Query(None, description="Filter by target role"),
    status: Optional[str] = Query(None, description="Filter by status"),
    facility_id: Optional[str] = Query(None, description="Filter by facility"),
    priority: Optional[int] = Query(None, description="Filter by priority level"),
    assigned_to: Optional[str] = Query(None, description="Filter by assigned user"),
    include_completed: bool = Query(False, description="Include completed actions"),
    limit: int = Query(50, description="Maximum number of actions to return")
):
    """Get action recommendations with filtering and SLA tracking"""
    try:
        base_query = """
        SELECT
            ar.*,
            a.title as alert_title,
            a.severity as alert_severity,
            a.facility_id,
            f.name as facility_name,
            u.name as assigned_to_name,
            u.role as assigned_to_role,
            u.email as assigned_to_email,
            -- SLA calculation
            CASE
                WHEN ar.sla_hours IS NOT NULL AND ar.created_at IS NOT NULL THEN
                    EXTRACT(EPOCH FROM (NOW() - ar.created_at))/3600
                ELSE NULL
            END as hours_elapsed,
            CASE
                WHEN ar.sla_hours IS NOT NULL AND ar.created_at IS NOT NULL THEN
                    CASE
                        WHEN EXTRACT(EPOCH FROM (NOW() - ar.created_at))/3600 > ar.sla_hours THEN 'overdue'
                        WHEN EXTRACT(EPOCH FROM (NOW() - ar.created_at))/3600 > ar.sla_hours * 0.8 THEN 'at_risk'
                        ELSE 'on_time'
                    END
                ELSE 'unknown'
            END as sla_status
        FROM action_recommendations ar
        LEFT JOIN alerts a ON ar.alert_id = a.id
        LEFT JOIN healthcare_facilities f ON a.facility_id = f.id
        LEFT JOIN users u ON ar.assigned_to = u.id
        WHERE 1=1
        """

        values = {}
        conditions = []

        if target_role:
            conditions.append("ar.target_role = :target_role")
            values["target_role"] = target_role

        if status:
            conditions.append("ar.status = :status")
            values["status"] = status
        elif not include_completed:
            conditions.append("ar.status != 'completed'")

        if facility_id:
            conditions.append("a.facility_id = :facility_id")
            values["facility_id"] = facility_id

        if priority:
            conditions.append("ar.priority = :priority")
            values["priority"] = priority

        if assigned_to:
            conditions.append("ar.assigned_to = :assigned_to")
            values["assigned_to"] = assigned_to

        if conditions:
            base_query += " AND " + " AND ".join(conditions)

        base_query += " ORDER BY ar.priority, ar.created_at DESC LIMIT :limit"
        values["limit"] = limit

        results = await database.fetch_all(base_query, values=values)

        return {
            "actions": [
                {
                    "id": row['id'],
                    "alert_id": row['alert_id'],
                    "target_role": row['target_role'],
                    "priority": row['priority'],
                    "action_type": row['action_type'],
                    "title": row['title'],
                    "description": row['description'],
                    "status": row['status'],
                    "facility": {
                        "id": row['facility_id'],
                        "name": row['facility_name']
                    } if row['facility_id'] else None,
                    "alert": {
                        "title": row['alert_title'],
                        "severity": row['alert_severity']
                    } if row['alert_title'] else None,
                    "assigned_to": {
                        "id": row['assigned_to'],
                        "name": row['assigned_to_name'],
                        "role": row['assigned_to_role'],
                        "email": row['assigned_to_email']
                    } if row['assigned_to'] else None,
                    "sla": {
                        "target_hours": row['sla_hours'],
                        "hours_elapsed": round(float(row['hours_elapsed']), 1) if row['hours_elapsed'] else None,
                        "status": row['sla_status']
                    },
                    "estimates": {
                        "cost": float(row['estimated_cost']) if row['estimated_cost'] else None,
                        "revenue_impact": float(row['estimated_revenue_impact']) if row['estimated_revenue_impact'] else None
                    },
                    "timestamps": {
                        "created_at": row['created_at'].isoformat(),
                        "started_at": row['started_at'].isoformat() if row['started_at'] else None,
                        "completed_at": row['completed_at'].isoformat() if row['completed_at'] else None
                    },
                    "notes": row['notes']
                }
                for row in results
            ],
            "total_count": len(results),
            "filters_applied": {
                "target_role": target_role,
                "status": status,
                "facility_id": facility_id,
                "priority": priority,
                "assigned_to": assigned_to,
                "include_completed": include_completed
            }
        }

    except Exception as e:
        logger.error(f"Error getting actions: {e}")
        raise HTTPException(status_code=500, detail=f"Failed to retrieve actions: {str(e)}")

@router.get("/{action_id}")
async def get_action_details(action_id: str):
    """Get detailed information for a specific action"""
    try:
        action_query = """
        SELECT
            ar.*,
            a.title as alert_title,
            a.message as alert_message,
            a.severity as alert_severity,
            a.facility_id,
            f.name as facility_name,
            u.name as assigned_to_name,
            u.role as assigned_to_role,
            u.email as assigned_to_email,
            CASE
                WHEN ar.sla_hours IS NOT NULL AND ar.created_at IS NOT NULL THEN
                    EXTRACT(EPOCH FROM (NOW() - ar.created_at))/3600
                ELSE NULL
            END as hours_elapsed
        FROM action_recommendations ar
        LEFT JOIN alerts a ON ar.alert_id = a.id
        LEFT JOIN healthcare_facilities f ON a.facility_id = f.id
        LEFT JOIN users u ON ar.assigned_to = u.id
        WHERE ar.id = :action_id
        """

        action_result = await database.fetch_one(action_query, values={"action_id": action_id})

        if not action_result:
            raise HTTPException(status_code=404, detail="Action not found")

        # Get action history/updates
        history_query = """
        SELECT
            event_type,
            event_data,
            user_id,
            event_timestamp,
            event_description
        FROM audit_events
        WHERE event_type = 'action_update'
          AND event_data::jsonb ->> 'action_id' = :action_id
        ORDER BY event_timestamp DESC
        """

        history_results = await database.fetch_all(history_query, values={"action_id": action_id})

        return {
            "action": {
                "id": action_result['id'],
                "alert_id": action_result['alert_id'],
                "target_role": action_result['target_role'],
                "priority": action_result['priority'],
                "action_type": action_result['action_type'],
                "title": action_result['title'],
                "description": action_result['description'],
                "status": action_result['status'],
                "facility": {
                    "id": action_result['facility_id'],
                    "name": action_result['facility_name']
                } if action_result['facility_id'] else None,
                "alert": {
                    "title": action_result['alert_title'],
                    "message": action_result['alert_message'],
                    "severity": action_result['alert_severity']
                } if action_result['alert_title'] else None,
                "assigned_to": {
                    "id": action_result['assigned_to'],
                    "name": action_result['assigned_to_name'],
                    "role": action_result['assigned_to_role'],
                    "email": action_result['assigned_to_email']
                } if action_result['assigned_to'] else None,
                "sla": {
                    "target_hours": action_result['sla_hours'],
                    "hours_elapsed": round(float(action_result['hours_elapsed']), 1) if action_result['hours_elapsed'] else None,
                    "is_overdue": (action_result['sla_hours'] and action_result['hours_elapsed'] and
                                 float(action_result['hours_elapsed']) > action_result['sla_hours'])
                },
                "estimates": {
                    "cost": float(action_result['estimated_cost']) if action_result['estimated_cost'] else None,
                    "revenue_impact": float(action_result['estimated_revenue_impact']) if action_result['estimated_revenue_impact'] else None
                },
                "timestamps": {
                    "created_at": action_result['created_at'].isoformat(),
                    "started_at": action_result['started_at'].isoformat() if action_result['started_at'] else None,
                    "completed_at": action_result['completed_at'].isoformat() if action_result['completed_at'] else None
                },
                "notes": action_result['notes']
            },
            "history": [
                {
                    "event_type": row['event_type'],
                    "description": row['event_description'],
                    "user_id": row['user_id'],
                    "timestamp": row['event_timestamp'].isoformat(),
                    "details": row['event_data']
                }
                for row in history_results
            ]
        }

    except HTTPException:
        raise
    except Exception as e:
        logger.error(f"Error getting action details for {action_id}: {e}")
        raise HTTPException(status_code=500, detail=f"Failed to retrieve action details: {str(e)}")

@router.post("/{action_id}/acknowledge")
async def acknowledge_action(action_id: str, acknowledgment: ActionAcknowledgment):
    """Acknowledge an action recommendation"""
    try:
        # Get current action state
        current_action = await database.fetch_one(
            "SELECT * FROM action_recommendations WHERE id = :action_id",
            values={"action_id": action_id}
        )

        if not current_action:
            raise HTTPException(status_code=404, detail="Action not found")

        if current_action['status'] != 'pending':
            raise HTTPException(status_code=400, detail=f"Action already {current_action['status']}")

        # Update action status
        update_query = """
        UPDATE action_recommendations
        SET status = 'acknowledged',
            started_at = NOW(),
            notes = COALESCE(:notes, notes),
            updated_at = NOW()
        WHERE id = :action_id
        """

        await database.execute(update_query, values={
            "action_id": action_id,
            "notes": acknowledgment.notes
        })

        # Create audit event
        await AuditService.create_audit_event(
            event_type="action_update",
            event_subtype="acknowledged",
            event_description=f"Action {action_id} acknowledged",
            event_data={
                "action_id": action_id,
                "previous_status": "pending",
                "new_status": "acknowledged",
                "notes": acknowledgment.notes,
                "estimated_completion_time": acknowledgment.estimated_completion_time.isoformat() if acknowledgment.estimated_completion_time else None
            },
            severity="info"
        )

        return {
            "message": "Action acknowledged successfully",
            "action_id": action_id,
            "new_status": "acknowledged",
            "timestamp": datetime.utcnow().isoformat()
        }

    except HTTPException:
        raise
    except Exception as e:
        logger.error(f"Error acknowledging action {action_id}: {e}")
        raise HTTPException(status_code=500, detail=f"Failed to acknowledge action: {str(e)}")

@router.post("/{action_id}/start")
async def start_action(action_id: str, notes: Optional[str] = None):
    """Mark action as in progress"""
    try:
        # Update action status
        update_query = """
        UPDATE action_recommendations
        SET status = 'in_progress',
            started_at = COALESCE(started_at, NOW()),
            notes = COALESCE(:notes, notes),
            updated_at = NOW()
        WHERE id = :action_id
          AND status IN ('pending', 'acknowledged')
        """

        result = await database.execute(update_query, values={
            "action_id": action_id,
            "notes": notes
        })

        if result == 0:
            raise HTTPException(status_code=404, detail="Action not found or cannot be started")

        # Create audit event
        await AuditService.create_audit_event(
            event_type="action_update",
            event_subtype="started",
            event_description=f"Action {action_id} started",
            event_data={
                "action_id": action_id,
                "new_status": "in_progress",
                "notes": notes
            },
            severity="info"
        )

        return {
            "message": "Action started successfully",
            "action_id": action_id,
            "new_status": "in_progress",
            "timestamp": datetime.utcnow().isoformat()
        }

    except HTTPException:
        raise
    except Exception as e:
        logger.error(f"Error starting action {action_id}: {e}")
        raise HTTPException(status_code=500, detail=f"Failed to start action: {str(e)}")

@router.post("/{action_id}/complete")
async def complete_action(action_id: str, completion: ActionCompletion):
    """Mark action as completed with results"""
    try:
        # Get current action state
        current_action = await database.fetch_one(
            """
            SELECT ar.*, a.facility_id
            FROM action_recommendations ar
            LEFT JOIN alerts a ON ar.alert_id = a.id
            WHERE ar.id = :action_id
            """,
            values={"action_id": action_id}
        )

        if not current_action:
            raise HTTPException(status_code=404, detail="Action not found")

        if current_action['status'] == 'completed':
            raise HTTPException(status_code=400, detail="Action already completed")

        # Update action status
        update_query = """
        UPDATE action_recommendations
        SET status = 'completed',
            completed_at = NOW(),
            notes = :notes,
            updated_at = NOW()
        WHERE id = :action_id
        """

        await database.execute(update_query, values={
            "action_id": action_id,
            "notes": completion.completion_notes
        })

        # Update revenue recovery metrics if applicable
        revenue_service = RevenueService()
        if (completion.procedures_preserved or completion.procedures_delayed or
            completion.procedures_cancelled or completion.actual_revenue_impact):

            # Find related revenue impact event
            revenue_query = """
            SELECT id FROM revenue_impact_events
            WHERE alert_id = :alert_id
              AND resolution_status != 'fully_resolved'
            LIMIT 1
            """

            revenue_result = await database.fetch_one(
                revenue_query,
                values={"alert_id": current_action['alert_id']}
            )

            if revenue_result:
                await revenue_service.update_revenue_recovery(
                    event_id=revenue_result['id'],
                    procedures_preserved=completion.procedures_preserved or 0,
                    procedures_delayed=completion.procedures_delayed or 0,
                    procedures_cancelled=completion.procedures_cancelled or 0,
                    revenue_recovered=completion.actual_revenue_impact or 0,
                    resolution_status="partially_resolved"
                )

        # Create audit event
        await AuditService.create_audit_event(
            event_type="action_update",
            event_subtype="completed",
            event_description=f"Action {action_id} completed",
            event_data={
                "action_id": action_id,
                "previous_status": current_action['status'],
                "new_status": "completed",
                "completion_notes": completion.completion_notes,
                "actual_cost": completion.actual_cost,
                "actual_revenue_impact": completion.actual_revenue_impact,
                "procedures_preserved": completion.procedures_preserved,
                "procedures_delayed": completion.procedures_delayed,
                "procedures_cancelled": completion.procedures_cancelled
            },
            facility_id=current_action['facility_id'],
            severity="info"
        )

        # Calculate SLA adherence
        if current_action['sla_hours'] and current_action['created_at']:
            completion_time = datetime.utcnow()
            hours_taken = (completion_time - current_action['created_at']).total_seconds() / 3600
            sla_met = hours_taken <= current_action['sla_hours']

            await AuditService.record_system_metric(
                metric_name="action_sla_adherence",
                metric_type="gauge",
                value_numeric=1.0 if sla_met else 0.0,
                dimensions={
                    "action_type": current_action['action_type'],
                    "target_role": current_action['target_role'],
                    "sla_hours": current_action['sla_hours'],
                    "actual_hours": round(hours_taken, 2)
                },
                facility_id=current_action['facility_id']
            )

        return {
            "message": "Action completed successfully",
            "action_id": action_id,
            "new_status": "completed",
            "completion_notes": completion.completion_notes,
            "revenue_impact_updated": bool(completion.actual_revenue_impact),
            "timestamp": datetime.utcnow().isoformat()
        }

    except HTTPException:
        raise
    except Exception as e:
        logger.error(f"Error completing action {action_id}: {e}")
        raise HTTPException(status_code=500, detail=f"Failed to complete action: {str(e)}")

@router.get("/sla/report")
async def get_sla_report(
    days: int = Query(7, description="Days to look back for SLA report"),
    target_role: Optional[str] = Query(None, description="Filter by target role")
):
    """Get SLA adherence report"""
    try:
        base_query = """
        SELECT
            target_role,
            action_type,
            COUNT(*) as total_actions,
            COUNT(CASE WHEN status = 'completed' THEN 1 END) as completed_actions,
            COUNT(CASE
                WHEN status = 'completed' AND sla_hours IS NOT NULL
                AND EXTRACT(EPOCH FROM (completed_at - created_at))/3600 <= sla_hours
                THEN 1
            END) as sla_met_count,
            AVG(CASE
                WHEN status = 'completed' AND completed_at IS NOT NULL
                THEN EXTRACT(EPOCH FROM (completed_at - created_at))/3600
            END) as avg_completion_hours,
            AVG(sla_hours) as avg_sla_hours
        FROM action_recommendations
        WHERE created_at >= NOW() - INTERVAL ':days days'
        """

        values = {"days": days}

        if target_role:
            base_query += " AND target_role = :target_role"
            values["target_role"] = target_role

        base_query += """
        GROUP BY target_role, action_type
        ORDER BY target_role, total_actions DESC
        """

        results = await database.fetch_all(base_query, values=values)

        return {
            "report_period_days": days,
            "target_role_filter": target_role,
            "sla_performance": [
                {
                    "target_role": row['target_role'],
                    "action_type": row['action_type'],
                    "total_actions": row['total_actions'],
                    "completed_actions": row['completed_actions'],
                    "completion_rate": round(row['completed_actions'] / row['total_actions'] * 100, 1) if row['total_actions'] > 0 else 0,
                    "sla_met_count": row['sla_met_count'],
                    "sla_adherence_rate": round(row['sla_met_count'] / row['completed_actions'] * 100, 1) if row['completed_actions'] > 0 else 0,
                    "avg_completion_hours": round(float(row['avg_completion_hours']), 1) if row['avg_completion_hours'] else None,
                    "avg_sla_hours": round(float(row['avg_sla_hours']), 1) if row['avg_sla_hours'] else None
                }
                for row in results
            ],
            "generated_at": datetime.utcnow().isoformat()
        }

    except Exception as e:
        logger.error(f"Error generating SLA report: {e}")
        raise HTTPException(status_code=500, detail=f"Failed to generate SLA report: {str(e)}")