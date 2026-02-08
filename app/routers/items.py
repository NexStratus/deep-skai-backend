"""
Items API Router - Inventory item status and details
"""

from fastapi import APIRouter, HTTPException, Query
from typing import List, Optional
from app.database import database
from app.models.schemas import ItemStatusResponse, InventoryItem, FacilityInventory
from app.services.ifr_engine import IFREngine
import logging

logger = logging.getLogger(__name__)
router = APIRouter()
ifr_engine = IFREngine()

@router.get("/{item_sku}")
async def get_item_status(item_sku: str):
    """
    Get comprehensive status for a specific inventory item
    Supports the frontend's item detail views
    """
    try:
        # Get item details
        item_query = """
        SELECT
            id, sku, name, description, category_id, manufacturer,
            unit_of_measure, unit_cost, reorder_point, safety_stock_level,
            is_critical, fda_class, ndc11, labeler_name
        FROM inventory_items
        WHERE sku = :sku
        """

        item_result = await database.fetch_one(item_query, values={"sku": item_sku})

        if not item_result:
            raise HTTPException(status_code=404, detail=f"Item {item_sku} not found")

        # Get facility inventory status
        facility_inventory_query = """
        SELECT
            fi.facility_id,
            fi.current_stock,
            fi.par_level,
            fi.daily_usage,
            fi.reorder_point,
            fi.max_stock_level,
            fi.location_code,
            fi.lot_number,
            fi.expiry_date,
            CASE
                WHEN fi.daily_usage > 0 THEN ROUND(fi.current_stock / fi.daily_usage, 1)
                ELSE NULL
            END as days_of_cover,
            f.name as facility_name,
            f.city,
            f.state
        FROM facility_inventory fi
        JOIN healthcare_facilities f ON fi.facility_id = f.id
        WHERE fi.item_id = :item_id
        ORDER BY f.name
        """

        facility_results = await database.fetch_all(
            facility_inventory_query,
            values={"item_id": item_result['id']}
        )

        # Get current IFR calculation (most recent)
        current_ifr = await ifr_engine.get_current_ifr_status(
            facility_results[0]['facility_id'] if facility_results else None,
            item_result['id']
        )

        # Get recent alerts for this item
        alerts_query = """
        SELECT
            a.id, a.alert_type, a.title, a.message, a.severity,
            a.status, a.created_at, a.acknowledged_at, a.resolved_at,
            f.name as facility_name
        FROM alerts a
        JOIN healthcare_facilities f ON a.facility_id = f.id
        WHERE a.message LIKE '%' || :sku || '%'
          AND a.created_at >= NOW() - INTERVAL '7 days'
        ORDER BY a.created_at DESC
        LIMIT 10
        """

        alerts_results = await database.fetch_all(alerts_query, values={"sku": item_sku})

        # Get days of cover trend (last 30 days)
        trend_query = """
        SELECT
            recorded_at::date as date,
            current_stock,
            daily_usage,
            days_of_cover,
            risk_level,
            f.name as facility_name
        FROM days_of_cover_tracking dct
        JOIN healthcare_facilities f ON dct.facility_id = f.id
        WHERE dct.item_id = :item_id
          AND dct.recorded_at >= NOW() - INTERVAL '30 days'
        ORDER BY dct.recorded_at DESC
        """

        trend_results = await database.fetch_all(trend_query, values={"item_id": item_result['id']})

        # Build response
        return {
            "item": {
                "id": item_result['id'],
                "sku": item_result['sku'],
                "name": item_result['name'],
                "description": item_result['description'],
                "manufacturer": item_result['manufacturer'],
                "unit_of_measure": item_result['unit_of_measure'],
                "unit_cost": float(item_result['unit_cost']),
                "is_critical": item_result['is_critical'],
                "fda_class": item_result['fda_class'],
                "ndc11": item_result['ndc11']
            },
            "facility_status": [
                {
                    "facility_id": row['facility_id'],
                    "facility_name": row['facility_name'],
                    "city": row['city'],
                    "state": row['state'],
                    "current_stock": row['current_stock'],
                    "par_level": row['par_level'],
                    "daily_usage": float(row['daily_usage']),
                    "reorder_point": row['reorder_point'],
                    "days_of_cover": float(row['days_of_cover']) if row['days_of_cover'] else None,
                    "location_code": row['location_code'],
                    "lot_number": row['lot_number'],
                    "expiry_date": row['expiry_date'].isoformat() if row['expiry_date'] else None,
                    "status": "CRITICAL" if row['days_of_cover'] and row['days_of_cover'] < 7 else
                             "WARNING" if row['days_of_cover'] and row['days_of_cover'] < 14 else "NORMAL"
                }
                for row in facility_results
            ],
            "current_ifr": {
                "facility_id": current_ifr['facility_id'] if current_ifr else None,
                "atp": current_ifr['atp'] if current_ifr else None,
                "ifr": float(current_ifr['ifr']) if current_ifr and current_ifr['ifr'] else None,
                "risk_level": current_ifr['risk_level'] if current_ifr else None,
                "calculated_at": current_ifr['calculated_at'].isoformat() if current_ifr else None
            } if current_ifr else None,
            "recent_alerts": [
                {
                    "id": row['id'],
                    "alert_type": row['alert_type'],
                    "title": row['title'],
                    "message": row['message'],
                    "severity": row['severity'],
                    "status": row['status'],
                    "facility_name": row['facility_name'],
                    "created_at": row['created_at'].isoformat(),
                    "acknowledged_at": row['acknowledged_at'].isoformat() if row['acknowledged_at'] else None,
                    "resolved_at": row['resolved_at'].isoformat() if row['resolved_at'] else None
                }
                for row in alerts_results
            ],
            "days_of_cover_trend": [
                {
                    "date": row['date'].isoformat(),
                    "facility_name": row['facility_name'],
                    "current_stock": row['current_stock'],
                    "daily_usage": float(row['daily_usage']),
                    "days_of_cover": float(row['days_of_cover']) if row['days_of_cover'] else None,
                    "risk_level": row['risk_level']
                }
                for row in trend_results
            ]
        }

    except Exception as e:
        logger.error(f"Error getting item status for {item_sku}: {e}")
        raise HTTPException(status_code=500, detail=f"Internal server error: {str(e)}")

@router.get("/")
async def get_items(
    critical_only: bool = Query(False, description="Return only critical items"),
    facility_id: Optional[str] = Query(None, description="Filter by facility"),
    risk_level: Optional[str] = Query(None, description="Filter by risk level (CRITICAL, WARNING, NORMAL)"),
    limit: int = Query(50, description="Maximum number of items to return")
):
    """Get list of inventory items with optional filters"""
    try:
        # Build base query
        base_query = """
        SELECT DISTINCT
            i.id, i.sku, i.name, i.description, i.manufacturer,
            i.unit_cost, i.is_critical,
            COUNT(fi.facility_id) as facility_count,
            AVG(CASE WHEN fi.daily_usage > 0 THEN fi.current_stock / fi.daily_usage ELSE NULL END) as avg_days_of_cover
        FROM inventory_items i
        LEFT JOIN facility_inventory fi ON i.id = fi.item_id
        """

        conditions = []
        values = {}

        if critical_only:
            conditions.append("i.is_critical = true")

        if facility_id:
            conditions.append("fi.facility_id = :facility_id")
            values["facility_id"] = facility_id

        # Add WHERE clause if conditions exist
        if conditions:
            base_query += " WHERE " + " AND ".join(conditions)

        base_query += """
        GROUP BY i.id, i.sku, i.name, i.description, i.manufacturer, i.unit_cost, i.is_critical
        ORDER BY i.is_critical DESC, i.sku
        LIMIT :limit
        """

        values["limit"] = limit

        results = await database.fetch_all(base_query, values=values)

        return {
            "items": [
                {
                    "id": row['id'],
                    "sku": row['sku'],
                    "name": row['name'],
                    "description": row['description'],
                    "manufacturer": row['manufacturer'],
                    "unit_cost": float(row['unit_cost']),
                    "is_critical": row['is_critical'],
                    "facility_count": row['facility_count'],
                    "avg_days_of_cover": float(row['avg_days_of_cover']) if row['avg_days_of_cover'] else None
                }
                for row in results
            ],
            "total_count": len(results),
            "filters_applied": {
                "critical_only": critical_only,
                "facility_id": facility_id,
                "risk_level": risk_level
            }
        }

    except Exception as e:
        logger.error(f"Error getting items list: {e}")
        raise HTTPException(status_code=500, detail=f"Internal server error: {str(e)}")