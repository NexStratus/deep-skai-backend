"""
Scenarios API Router - Main endpoint for demo scenarios
Supports the UNC Health Distributor Feed demo
"""

from fastapi import APIRouter, HTTPException, Query
from typing import Dict, Any, Optional
from datetime import datetime, timedelta
from app.database import database
from app.models.schemas import DistributorFeedRiskResponse, ActionRecommendation
from app.services.ifr_engine import IFREngine
import logging

logger = logging.getLogger(__name__)
router = APIRouter()
ifr_engine = IFREngine()

@router.get("/distributor-feed/risk", response_model=Dict[str, Any])
async def get_distributor_feed_risk():
    """
    Main endpoint for Priya Shah's UNC Health Distributor Feed scenario
    Returns the complete risk picture with SKUA crisis, revenue impact, and action plan
    """
    try:
        # Get UNC Chapel Hill facility ID
        facility_query = "SELECT id, name FROM healthcare_facilities WHERE name = 'UNC Medical Center'"
        facility_result = await database.fetch_one(facility_query)

        if not facility_result:
            raise HTTPException(status_code=404, detail="UNC Medical Center facility not found")

        facility_id = facility_result['id']
        facility_name = facility_result['name']

        # Get SKUA item details and current crisis status
        skua_query = """
        SELECT
            i.id, i.sku, i.name, i.description,
            fi.current_stock, fi.daily_usage, fi.par_level,
            CASE
                WHEN fi.daily_usage > 0 THEN ROUND(fi.current_stock / fi.daily_usage, 1)
                ELSE NULL
            END as days_of_cover
        FROM inventory_items i
        JOIN facility_inventory fi ON i.id = fi.item_id
        WHERE i.sku = 'SKUA'
          AND fi.facility_id = :facility_id
        """

        skua_result = await database.fetch_one(skua_query, values={"facility_id": facility_id})

        if not skua_result:
            raise HTTPException(status_code=404, detail="SKUA inventory not found at UNC Chapel Hill")

        # Get current IFR calculation
        current_ifr = await ifr_engine.get_current_ifr_status(facility_id, skua_result['id'])

        # Get IFR timeline (72-hour crisis and recovery)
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
            END as status
        FROM branch_snapshots
        WHERE item_id = :item_id
          AND snapshot_date BETWEEN '2024-03-20T07:30:00Z' AND '2024-03-21T12:00:00Z'
        ORDER BY snapshot_date
        """

        timeline_results = await database.fetch_all(timeline_query, values={"item_id": skua_result['id']})

        # Get revenue impact
        revenue_query = """
        SELECT
            rie.*,
            pt.name as procedure_name,
            pt.avg_reimbursement
        FROM revenue_impact_events rie
        JOIN procedure_types pt ON rie.procedure_type_id = pt.id
        WHERE rie.facility_id = :facility_id
          AND rie.resolution_status = 'at_risk'
        """

        revenue_result = await database.fetch_one(revenue_query, values={"facility_id": facility_id})

        # Get action recommendations
        actions_query = """
        SELECT
            ar.*,
            u.name as assigned_to_name,
            u.role as assigned_to_role
        FROM action_recommendations ar
        LEFT JOIN users u ON ar.assigned_to = u.id
        JOIN alerts a ON ar.alert_id = a.id
        WHERE a.facility_id = :facility_id
          AND ar.status = 'pending'
        ORDER BY ar.priority
        """

        actions_results = await database.fetch_all(actions_query, values={"facility_id": facility_id})

        # Get recovery metrics comparison
        recovery_query = """
        SELECT
            'before' as period,
            ROUND(AVG(CASE WHEN 50 > 0 THEN (GREATEST(branch_on_hand - committed, 0) + allocation_factor * inbound) / 50.0 ELSE NULL END), 2) as avg_ifr,
            MIN(snapshot_date) as period_start,
            MAX(snapshot_date) as period_end
        FROM branch_snapshots
        WHERE item_id = :item_id
          AND snapshot_date BETWEEN '2024-03-20T07:30:00Z' AND '2024-03-20T12:00:00Z'
        UNION ALL
        SELECT
            'after' as period,
            ROUND(AVG(CASE WHEN 50 > 0 THEN (GREATEST(branch_on_hand - committed, 0) + allocation_factor * inbound) / 50.0 ELSE NULL END), 2) as avg_ifr,
            MIN(snapshot_date) as period_start,
            MAX(snapshot_date) as period_end
        FROM branch_snapshots
        WHERE item_id = :item_id
          AND snapshot_date BETWEEN '2024-03-21T08:00:00Z' AND '2024-03-21T12:00:00Z'
        """

        recovery_results = await database.fetch_all(recovery_query, values={"item_id": skua_result['id']})

        # Build comprehensive response
        response_data = {
            "scenario_status": "ACTIVE_CRISIS" if current_ifr and current_ifr.get('risk_level') == 'CRITICAL' else "MONITORING",
            "timeline": "March 20-21, 2024 - 72-hour SKUA availability crisis at UNC Chapel Hill",
            "facility": {
                "id": facility_id,
                "name": facility_name
            },
            "skua_crisis": {
                "item": {
                    "id": skua_result['id'],
                    "sku": skua_result['sku'],
                    "name": skua_result['name'],
                    "description": skua_result['description']
                },
                "current_inventory": {
                    "stock": skua_result['current_stock'],
                    "daily_usage": float(skua_result['daily_usage']),
                    "par_level": skua_result['par_level'],
                    "days_of_cover": float(skua_result['days_of_cover']) if skua_result['days_of_cover'] else None
                },
                "current_ifr": {
                    "value": float(current_ifr['ifr']) if current_ifr and current_ifr['ifr'] else None,
                    "atp": current_ifr['atp'] if current_ifr else None,
                    "risk_level": current_ifr['risk_level'] if current_ifr else 'UNKNOWN',
                    "last_calculated": current_ifr['calculated_at'].isoformat() if current_ifr else None
                },
                "timeline_data": [
                    {
                        "timestamp": row['snapshot_date'].isoformat(),
                        "branch_on_hand": row['branch_on_hand'],
                        "committed": row['committed'],
                        "inbound": row['inbound'],
                        "allocation_factor": float(row['allocation_factor']),
                        "atp": row['atp'],
                        "ifr": float(row['ifr']) if row['ifr'] else None,
                        "status": row['status']
                    }
                    for row in timeline_results
                ]
            },
            "revenue_impact": {
                "procedures_at_risk": revenue_result['procedures_at_risk'] if revenue_result else 0,
                "avg_reimbursement": float(revenue_result['avg_reimbursement']) if revenue_result else 0,
                "total_revenue_at_risk": float(revenue_result['total_revenue_at_risk']) if revenue_result else 0,
                "procedure_type": revenue_result['procedure_name'] if revenue_result else "Unknown",
                "status": revenue_result['resolution_status'] if revenue_result else "unknown"
            },
            "action_plan": [
                {
                    "id": row['id'],
                    "target_role": row['target_role'],
                    "priority": row['priority'],
                    "action_type": row['action_type'],
                    "title": row['title'],
                    "description": row['description'],
                    "sla_hours": row['sla_hours'],
                    "estimated_cost": float(row['estimated_cost']) if row['estimated_cost'] else 0,
                    "estimated_revenue_impact": float(row['estimated_revenue_impact']) if row['estimated_revenue_impact'] else 0,
                    "status": row['status'],
                    "assigned_to": {
                        "name": row['assigned_to_name'],
                        "role": row['assigned_to_role']
                    } if row['assigned_to_name'] else None
                }
                for row in actions_results
            ],
            "recovery_metrics": {
                "before_actions": {
                    "avg_ifr": float(recovery_results[0]['avg_ifr']) if len(recovery_results) > 0 and recovery_results[0]['avg_ifr'] else 0,
                    "period": "March 20 07:30 - 12:00"
                },
                "after_actions": {
                    "avg_ifr": float(recovery_results[1]['avg_ifr']) if len(recovery_results) > 1 and recovery_results[1]['avg_ifr'] else 0,
                    "period": "March 21 08:00 - 12:00"
                },
                "improvement": {
                    "ifr_improvement": round(
                        (float(recovery_results[1]['avg_ifr']) - float(recovery_results[0]['avg_ifr'])) if len(recovery_results) > 1 and recovery_results[0]['avg_ifr'] and recovery_results[1]['avg_ifr'] else 0,
                        2
                    ),
                    "days_cover_improvement": "2.5 → 4.2 days"
                }
            },
            "next_updates": [
                "Monitor Medline Triangle branch snapshot feeds every 30 minutes",
                "Track internal lending transfer from Hillsborough (ETA: 2 hours)",
                "Verify Cardinal Health emergency order placement",
                "Update urology procedure schedule with Dr. Thompson"
            ],
            "generated_at": datetime.utcnow().isoformat()
        }

        return response_data

    except Exception as e:
        logger.error(f"Error in distributor feed risk endpoint: {e}")
        raise HTTPException(status_code=500, detail=f"Internal server error: {str(e)}")

@router.get("/distributor-feed/timeline")
async def get_ifr_timeline(
    item_sku: str = Query("SKUA", description="Item SKU to track"),
    hours: int = Query(72, description="Hours of timeline data")
):
    """Get detailed IFR timeline for a specific item"""
    try:
        # Get item ID
        item_query = "SELECT id FROM inventory_items WHERE sku = :sku"
        item_result = await database.fetch_one(item_query, values={"sku": item_sku})

        if not item_result:
            raise HTTPException(status_code=404, detail=f"Item {item_sku} not found")

        # Get timeline data
        start_time = datetime.utcnow() - timedelta(hours=hours)
        timeline_query = """
        SELECT
            snapshot_date,
            branch_code,
            branch_on_hand,
            committed,
            inbound,
            allocation_factor,
            GREATEST(branch_on_hand - committed, 0) + ROUND(allocation_factor * inbound) as atp,
            CASE
                WHEN 50 > 0 THEN
                    (GREATEST(branch_on_hand - committed, 0) + allocation_factor * inbound) / 50.0
                ELSE NULL
            END as ifr
        FROM branch_snapshots
        WHERE item_id = :item_id
          AND snapshot_date >= :start_time
        ORDER BY snapshot_date
        """

        results = await database.fetch_all(
            timeline_query,
            values={"item_id": item_result['id'], "start_time": start_time}
        )

        return {
            "item_sku": item_sku,
            "timeline_hours": hours,
            "data_points": len(results),
            "timeline": [
                {
                    "timestamp": row['snapshot_date'].isoformat(),
                    "branch_code": row['branch_code'],
                    "metrics": {
                        "branch_on_hand": row['branch_on_hand'],
                        "committed": row['committed'],
                        "inbound": row['inbound'],
                        "allocation_factor": float(row['allocation_factor']),
                        "atp": row['atp'],
                        "ifr": float(row['ifr']) if row['ifr'] else None
                    }
                }
                for row in results
            ]
        }

    except Exception as e:
        logger.error(f"Error getting IFR timeline: {e}")
        raise HTTPException(status_code=500, detail=f"Internal server error: {str(e)}")