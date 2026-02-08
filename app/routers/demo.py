"""
Demo Management API Router
Reset and replay demo scenarios for live demonstrations
"""

from fastapi import APIRouter, HTTPException, BackgroundTasks
from typing import Dict, Optional
from datetime import datetime, timedelta
from app.database import database
from app.services.audit_service import AuditService
from app.services.ifr_engine import IFREngine
import logging

logger = logging.getLogger(__name__)
router = APIRouter()

@router.post("/reset")
async def reset_demo_scenario(background_tasks: BackgroundTasks):
    """
    Reset the demo scenario to initial crisis state for replay
    This allows for multiple live demonstrations of the SKUA crisis
    """
    try:
        # Create audit event for demo reset
        reset_id = await AuditService.create_audit_event(
            event_type="demo_management",
            event_subtype="scenario_reset",
            event_description="Demo scenario reset initiated",
            event_data={
                "scenario": "SKUA_crisis",
                "reset_timestamp": datetime.utcnow().isoformat()
            },
            severity="info"
        )

        # Reset alerts to active state
        reset_alerts_query = """
        UPDATE alerts SET
            status = 'active',
            acknowledged_at = NULL,
            resolved_at = NULL
        WHERE alert_type = 'immediate_fill_ratio'
          AND title LIKE '%SKUA%'
        """

        await database.execute(reset_alerts_query)

        # Reset action recommendations to pending
        reset_actions_query = """
        UPDATE action_recommendations SET
            status = 'pending',
            started_at = NULL,
            completed_at = NULL,
            notes = NULL
        WHERE alert_id IN (
            SELECT id FROM alerts
            WHERE alert_type = 'immediate_fill_ratio'
            AND title LIKE '%SKUA%'
        )
        """

        await database.execute(reset_actions_query)

        # Reset revenue impact events to at_risk
        reset_revenue_query = """
        UPDATE revenue_impact_events SET
            resolution_status = 'at_risk',
            procedures_delayed = 0,
            procedures_cancelled = 0,
            procedures_preserved = 0,
            revenue_lost = 0,
            revenue_recovered = 0,
            actions_completed_at = NULL
        WHERE alert_id IN (
            SELECT id FROM alerts
            WHERE alert_type = 'immediate_fill_ratio'
            AND title LIKE '%SKUA%'
        )
        """

        await database.execute(reset_revenue_query)

        # Reset SKUA inventory to crisis levels
        reset_inventory_query = """
        UPDATE facility_inventory SET
            current_stock = 6,
            daily_usage = 2.4
        WHERE facility_id = '22222222-2222-2222-2222-222222222001'
          AND item_id = (SELECT id FROM inventory_items WHERE sku = 'SKUA')
        """

        await database.execute(reset_inventory_query)

        # Create fresh crisis branch snapshot
        crisis_snapshot_query = """
        INSERT INTO branch_snapshots (
            snapshot_date, branch_code, item_id, branch_on_hand, committed,
            inbound, allocation_factor, demand_quantity, next_branch_eta
        ) VALUES (
            NOW(), 'MED-NC-TRI',
            (SELECT id FROM inventory_items WHERE sku = 'SKUA'),
            15, 42, 20, 0.3, 50, NOW() + INTERVAL '24 hours'
        )
        ON CONFLICT (snapshot_date, branch_code, item_id) DO UPDATE SET
            branch_on_hand = EXCLUDED.branch_on_hand,
            committed = EXCLUDED.committed,
            inbound = EXCLUDED.inbound,
            allocation_factor = EXCLUDED.allocation_factor
        """

        await database.execute(crisis_snapshot_query)

        # Schedule background task to update scenario timeline
        background_tasks.add_task(create_demo_timeline)

        logger.info(f"Demo scenario reset completed: {reset_id}")

        return {
            "message": "Demo scenario reset successfully",
            "reset_id": reset_id,
            "scenario": "SKUA_crisis",
            "status": "crisis_state",
            "timeline": "Fresh 72-hour crisis timeline created",
            "next_steps": [
                "SKUA IFR now at critical level (0.37)",
                "Revenue at risk: $68K from 8 procedures",
                "4 action recommendations ready for demonstration",
                "Alert status reset to active"
            ],
            "reset_at": datetime.utcnow().isoformat()
        }

    except Exception as e:
        logger.error(f"Failed to reset demo scenario: {e}")
        raise HTTPException(status_code=500, detail=f"Demo reset failed: {str(e)}")

async def create_demo_timeline():
    """Background task to create the full 72-hour demo timeline"""
    try:
        # Get SKUA item ID
        skua_result = await database.fetch_one(
            "SELECT id FROM inventory_items WHERE sku = 'SKUA'"
        )

        if not skua_result:
            logger.error("SKUA item not found for timeline creation")
            return

        item_id = skua_result['id']
        base_time = datetime.utcnow()

        # Create timeline points for demonstration
        timeline_points = [
            # Crisis deepens (next 4 hours)
            {
                "offset_hours": 1,
                "branch_on_hand": 14,
                "committed": 45,
                "inbound": 20,
                "allocation_factor": 0.3
            },
            {
                "offset_hours": 2,
                "branch_on_hand": 12,
                "committed": 48,
                "inbound": 15,
                "allocation_factor": 0.2
            },
            # Actions start to take effect (4-8 hours)
            {
                "offset_hours": 4,
                "branch_on_hand": 12,
                "committed": 45,
                "inbound": 60,
                "allocation_factor": 0.6
            },
            {
                "offset_hours": 6,
                "branch_on_hand": 15,
                "committed": 42,
                "inbound": 80,
                "allocation_factor": 0.7
            },
            # Recovery (8-24 hours)
            {
                "offset_hours": 12,
                "branch_on_hand": 35,
                "committed": 25,
                "inbound": 80,
                "allocation_factor": 0.8
            },
            {
                "offset_hours": 24,
                "branch_on_hand": 42,
                "committed": 22,
                "inbound": 100,
                "allocation_factor": 0.9
            }
        ]

        # Insert timeline snapshots
        for point in timeline_points:
            snapshot_time = base_time + timedelta(hours=point["offset_hours"])

            insert_query = """
            INSERT INTO branch_snapshots (
                snapshot_date, branch_code, item_id, branch_on_hand, committed,
                inbound, allocation_factor, demand_quantity, next_branch_eta
            ) VALUES (
                :snapshot_date, 'MED-NC-TRI', :item_id, :branch_on_hand, :committed,
                :inbound, :allocation_factor, 50, :next_eta
            )
            ON CONFLICT (snapshot_date, branch_code, item_id) DO UPDATE SET
                branch_on_hand = EXCLUDED.branch_on_hand,
                committed = EXCLUDED.committed,
                inbound = EXCLUDED.inbound,
                allocation_factor = EXCLUDED.allocation_factor
            """

            await database.execute(insert_query, values={
                "snapshot_date": snapshot_time,
                "item_id": item_id,
                "branch_on_hand": point["branch_on_hand"],
                "committed": point["committed"],
                "inbound": point["inbound"],
                "allocation_factor": point["allocation_factor"],
                "next_eta": snapshot_time + timedelta(hours=12)
            })

        logger.info("Demo timeline created successfully")

    except Exception as e:
        logger.error(f"Failed to create demo timeline: {e}")

@router.get("/status")
async def get_demo_status():
    """Get current demo scenario status"""
    try:
        # Get SKUA crisis status
        skua_status_query = """
        SELECT
            fi.current_stock,
            fi.daily_usage,
            CASE
                WHEN fi.daily_usage > 0 THEN ROUND(fi.current_stock / fi.daily_usage, 1)
                ELSE NULL
            END as days_of_cover,
            ic.ifr,
            ic.risk_level,
            ic.calculated_at
        FROM facility_inventory fi
        LEFT JOIN ifr_calculations ic ON fi.item_id = ic.item_id
            AND fi.facility_id = ic.facility_id
        WHERE fi.facility_id = '22222222-2222-2222-2222-222222222001'
          AND fi.item_id = (SELECT id FROM inventory_items WHERE sku = 'SKUA')
        ORDER BY ic.calculated_at DESC NULLS LAST
        LIMIT 1
        """

        skua_result = await database.fetch_one(skua_status_query)

        # Get active alerts count
        alerts_query = """
        SELECT COUNT(*) as active_alerts
        FROM alerts
        WHERE status = 'active'
          AND alert_type = 'immediate_fill_ratio'
          AND title LIKE '%SKUA%'
        """

        alerts_result = await database.fetch_one(alerts_query)

        # Get pending actions count
        actions_query = """
        SELECT COUNT(*) as pending_actions
        FROM action_recommendations ar
        JOIN alerts a ON ar.alert_id = a.id
        WHERE ar.status = 'pending'
          AND a.alert_type = 'immediate_fill_ratio'
          AND a.title LIKE '%SKUA%'
        """

        actions_result = await database.fetch_one(actions_query)

        # Get revenue at risk
        revenue_query = """
        SELECT COALESCE(SUM(total_revenue_at_risk), 0) as revenue_at_risk
        FROM revenue_impact_events
        WHERE resolution_status = 'at_risk'
          AND alert_id IN (
              SELECT id FROM alerts
              WHERE alert_type = 'immediate_fill_ratio'
              AND title LIKE '%SKUA%'
          )
        """

        revenue_result = await database.fetch_one(revenue_query)

        # Determine scenario state
        scenario_state = "unknown"
        if skua_result:
            ifr = float(skua_result['ifr']) if skua_result['ifr'] else None
            if ifr and ifr < 0.4:
                scenario_state = "crisis"
            elif ifr and ifr < 0.7:
                scenario_state = "warning"
            elif ifr and ifr >= 0.7:
                scenario_state = "resolved"

        return {
            "scenario": "SKUA_crisis",
            "state": scenario_state,
            "skua_status": {
                "current_stock": skua_result['current_stock'] if skua_result else 0,
                "daily_usage": float(skua_result['daily_usage']) if skua_result and skua_result['daily_usage'] else 0,
                "days_of_cover": float(skua_result['days_of_cover']) if skua_result and skua_result['days_of_cover'] else None,
                "current_ifr": float(skua_result['ifr']) if skua_result and skua_result['ifr'] else None,
                "risk_level": skua_result['risk_level'] if skua_result else "UNKNOWN",
                "last_updated": skua_result['calculated_at'].isoformat() if skua_result and skua_result['calculated_at'] else None
            },
            "active_alerts": alerts_result['active_alerts'] if alerts_result else 0,
            "pending_actions": actions_result['pending_actions'] if actions_result else 0,
            "revenue_at_risk": float(revenue_result['revenue_at_risk']) if revenue_result else 0,
            "demo_ready": scenario_state in ["crisis", "warning"],
            "timestamp": datetime.utcnow().isoformat()
        }

    except Exception as e:
        logger.error(f"Failed to get demo status: {e}")
        raise HTTPException(status_code=500, detail=f"Demo status failed: {str(e)}")

@router.post("/advance")
async def advance_demo_scenario(hours: int = 4):
    """
    Advance the demo scenario by specified hours
    Useful for showing progression during live demos
    """
    try:
        if hours < 1 or hours > 24:
            raise HTTPException(status_code=400, detail="Hours must be between 1 and 24")

        # Get current timeline position
        current_query = """
        SELECT snapshot_date
        FROM branch_snapshots
        WHERE item_id = (SELECT id FROM inventory_items WHERE sku = 'SKUA')
          AND branch_code = 'MED-NC-TRI'
        ORDER BY snapshot_date DESC
        LIMIT 1
        """

        current_result = await database.fetch_one(current_query)

        if not current_result:
            raise HTTPException(status_code=404, detail="No current timeline found")

        current_time = current_result['snapshot_date']
        target_time = current_time + timedelta(hours=hours)

        # Find the next timeline point
        next_snapshot_query = """
        SELECT *
        FROM branch_snapshots
        WHERE item_id = (SELECT id FROM inventory_items WHERE sku = 'SKUA')
          AND branch_code = 'MED-NC-TRI'
          AND snapshot_date <= :target_time
        ORDER BY snapshot_date DESC
        LIMIT 1
        """

        next_result = await database.fetch_one(next_snapshot_query, values={"target_time": target_time})

        if next_result:
            # Update current IFR calculation
            ifr_engine = IFREngine()
            atp = ifr_engine.calculate_atp(
                next_result['branch_on_hand'],
                next_result['committed'],
                next_result['inbound'],
                next_result['allocation_factor']
            )
            ifr = ifr_engine.calculate_ifr(atp, 50)
            risk_level = ifr_engine.determine_risk_level(ifr)

            # Update facility inventory if scenario improved
            if risk_level.value == "NORMAL":
                update_inventory_query = """
                UPDATE facility_inventory SET
                    current_stock = 10,
                    daily_usage = 2.4
                WHERE facility_id = '22222222-2222-2222-2222-222222222001'
                  AND item_id = (SELECT id FROM inventory_items WHERE sku = 'SKUA')
                """
                await database.execute(update_inventory_query)

            # Create audit event
            await AuditService.create_audit_event(
                event_type="demo_management",
                event_subtype="scenario_advanced",
                event_description=f"Demo scenario advanced by {hours} hours",
                event_data={
                    "hours_advanced": hours,
                    "new_ifr": float(ifr) if ifr else None,
                    "new_risk_level": risk_level.value,
                    "timeline_position": target_time.isoformat()
                },
                severity="info"
            )

            return {
                "message": f"Demo scenario advanced by {hours} hours",
                "timeline_position": target_time.isoformat(),
                "new_metrics": {
                    "branch_on_hand": next_result['branch_on_hand'],
                    "committed": next_result['committed'],
                    "inbound": next_result['inbound'],
                    "atp": atp,
                    "ifr": float(ifr) if ifr else None,
                    "risk_level": risk_level.value
                },
                "scenario_state": "resolved" if risk_level.value == "NORMAL" else "crisis",
                "advanced_at": datetime.utcnow().isoformat()
            }
        else:
            raise HTTPException(status_code=400, detail="No timeline data available for target time")

    except HTTPException:
        raise
    except Exception as e:
        logger.error(f"Failed to advance demo scenario: {e}")
        raise HTTPException(status_code=500, detail=f"Demo advance failed: {str(e)}")

@router.get("/timeline")
async def get_demo_timeline():
    """Get the complete demo timeline for visualization"""
    try:
        timeline_query = """
        SELECT
            snapshot_date,
            branch_on_hand,
            committed,
            inbound,
            allocation_factor,
            GREATEST(branch_on_hand - committed, 0) + ROUND(allocation_factor * inbound) as atp,
            CASE
                WHEN 50 > 0 THEN
                    ROUND((GREATEST(branch_on_hand - committed, 0) + allocation_factor * inbound) / 50.0, 2)
                ELSE NULL
            END as ifr,
            CASE
                WHEN (GREATEST(branch_on_hand - committed, 0) + allocation_factor * inbound) / 50.0 < 0.4 THEN 'CRITICAL'
                WHEN (GREATEST(branch_on_hand - committed, 0) + allocation_factor * inbound) / 50.0 < 0.7 THEN 'WARNING'
                ELSE 'NORMAL'
            END as risk_level
        FROM branch_snapshots
        WHERE item_id = (SELECT id FROM inventory_items WHERE sku = 'SKUA')
          AND branch_code = 'MED-NC-TRI'
        ORDER BY snapshot_date
        """

        results = await database.fetch_all(timeline_query)

        return {
            "scenario": "SKUA_crisis",
            "total_points": len(results),
            "timeline": [
                {
                    "timestamp": row['snapshot_date'].isoformat(),
                    "branch_metrics": {
                        "on_hand": row['branch_on_hand'],
                        "committed": row['committed'],
                        "inbound": row['inbound'],
                        "allocation_factor": float(row['allocation_factor'])
                    },
                    "calculated_metrics": {
                        "atp": row['atp'],
                        "ifr": float(row['ifr']) if row['ifr'] else None,
                        "risk_level": row['risk_level']
                    }
                }
                for row in results
            ],
            "generated_at": datetime.utcnow().isoformat()
        }

    except Exception as e:
        logger.error(f"Failed to get demo timeline: {e}")
        raise HTTPException(status_code=500, detail=f"Timeline retrieval failed: {str(e)}")