"""
Facilities API Router - Healthcare facility information
"""

from fastapi import APIRouter, HTTPException, Query
from typing import List, Optional
from app.database import database
from app.models.schemas import Facility
import logging

logger = logging.getLogger(__name__)
router = APIRouter()

@router.get("/")
async def get_facilities(
    system_id: Optional[str] = Query(None, description="Filter by healthcare system"),
    facility_type: Optional[str] = Query(None, description="Filter by facility type"),
    state: Optional[str] = Query(None, description="Filter by state")
):
    """Get list of healthcare facilities with optional filtering"""
    try:
        base_query = """
        SELECT
            f.id, f.name, f.facility_type, f.address, f.city, f.state, f.zip_code,
            f.bed_count, f.phone, f.coordinates,
            hs.name as system_name,
            COUNT(DISTINCT fi.item_id) as item_count,
            COUNT(DISTINCT a.id) as active_alerts
        FROM healthcare_facilities f
        LEFT JOIN healthcare_systems hs ON f.system_id = hs.id
        LEFT JOIN facility_inventory fi ON f.id = fi.facility_id
        LEFT JOIN alerts a ON f.id = a.facility_id AND a.status = 'active'
        """

        conditions = []
        values = {}

        if system_id:
            conditions.append("f.system_id = :system_id")
            values["system_id"] = system_id

        if facility_type:
            conditions.append("f.facility_type = :facility_type")
            values["facility_type"] = facility_type

        if state:
            conditions.append("f.state = :state")
            values["state"] = state

        if conditions:
            base_query += " WHERE " + " AND ".join(conditions)

        base_query += """
        GROUP BY f.id, f.name, f.facility_type, f.address, f.city, f.state, f.zip_code,
                 f.bed_count, f.phone, f.coordinates, hs.name
        ORDER BY f.name
        """

        results = await database.fetch_all(base_query, values=values)

        return {
            "facilities": [
                {
                    "id": row['id'],
                    "name": row['name'],
                    "facility_type": row['facility_type'],
                    "address": row['address'],
                    "city": row['city'],
                    "state": row['state'],
                    "zip_code": row['zip_code'],
                    "bed_count": row['bed_count'],
                    "phone": row['phone'],
                    "system_name": row['system_name'],
                    "item_count": row['item_count'],
                    "active_alerts": row['active_alerts'],
                    "coordinates": row['coordinates']
                }
                for row in results
            ],
            "total_count": len(results),
            "filters_applied": {
                "system_id": system_id,
                "facility_type": facility_type,
                "state": state
            }
        }

    except Exception as e:
        logger.error(f"Error getting facilities: {e}")
        raise HTTPException(status_code=500, detail=f"Internal server error: {str(e)}")

@router.get("/{facility_id}")
async def get_facility_details(facility_id: str):
    """Get detailed information for a specific facility"""
    try:
        # Get facility details
        facility_query = """
        SELECT
            f.*,
            hs.name as system_name,
            hs.headquarters_city,
            hs.headquarters_state
        FROM healthcare_facilities f
        LEFT JOIN healthcare_systems hs ON f.system_id = hs.id
        WHERE f.id = :facility_id
        """

        facility_result = await database.fetch_one(facility_query, values={"facility_id": facility_id})

        if not facility_result:
            raise HTTPException(status_code=404, detail="Facility not found")

        # Get inventory summary
        inventory_query = """
        SELECT
            COUNT(*) as total_items,
            SUM(CASE WHEN i.is_critical THEN 1 ELSE 0 END) as critical_items,
            SUM(current_stock) as total_stock_units,
            AVG(CASE WHEN daily_usage > 0 THEN current_stock / daily_usage ELSE NULL END) as avg_days_of_cover
        FROM facility_inventory fi
        JOIN inventory_items i ON fi.item_id = i.id
        WHERE fi.facility_id = :facility_id
        """

        inventory_result = await database.fetch_one(inventory_query, values={"facility_id": facility_id})

        # Get recent alerts
        alerts_query = """
        SELECT
            id, alert_type, title, severity, status, created_at
        FROM alerts
        WHERE facility_id = :facility_id
        ORDER BY created_at DESC
        LIMIT 10
        """

        alerts_results = await database.fetch_all(alerts_query, values={"facility_id": facility_id})

        # Get low stock items
        low_stock_query = """
        SELECT
            i.sku, i.name as item_name, i.is_critical,
            fi.current_stock, fi.par_level, fi.daily_usage,
            CASE
                WHEN fi.daily_usage > 0 THEN ROUND(fi.current_stock / fi.daily_usage, 1)
                ELSE NULL
            END as days_of_cover
        FROM facility_inventory fi
        JOIN inventory_items i ON fi.item_id = i.id
        WHERE fi.facility_id = :facility_id
          AND fi.daily_usage > 0
          AND fi.current_stock / fi.daily_usage < 14
        ORDER BY fi.current_stock / fi.daily_usage ASC
        LIMIT 20
        """

        low_stock_results = await database.fetch_all(low_stock_query, values={"facility_id": facility_id})

        return {
            "facility": {
                "id": facility_result['id'],
                "name": facility_result['name'],
                "facility_type": facility_result['facility_type'],
                "address": facility_result['address'],
                "city": facility_result['city'],
                "state": facility_result['state'],
                "zip_code": facility_result['zip_code'],
                "bed_count": facility_result['bed_count'],
                "phone": facility_result['phone'],
                "fax": facility_result['fax'],
                "website": facility_result['website'],
                "is_teaching_hospital": facility_result['is_teaching_hospital'],
                "is_government_owned": facility_result['is_government_owned'],
                "coordinates": facility_result['coordinates'],
                "system": {
                    "name": facility_result['system_name'],
                    "headquarters_city": facility_result['headquarters_city'],
                    "headquarters_state": facility_result['headquarters_state']
                } if facility_result['system_name'] else None
            },
            "inventory_summary": {
                "total_items": inventory_result['total_items'],
                "critical_items": inventory_result['critical_items'],
                "total_stock_units": inventory_result['total_stock_units'],
                "avg_days_of_cover": float(inventory_result['avg_days_of_cover']) if inventory_result['avg_days_of_cover'] else None
            },
            "recent_alerts": [
                {
                    "id": row['id'],
                    "alert_type": row['alert_type'],
                    "title": row['title'],
                    "severity": row['severity'],
                    "status": row['status'],
                    "created_at": row['created_at'].isoformat()
                }
                for row in alerts_results
            ],
            "low_stock_items": [
                {
                    "sku": row['sku'],
                    "name": row['item_name'],
                    "is_critical": row['is_critical'],
                    "current_stock": row['current_stock'],
                    "par_level": row['par_level'],
                    "daily_usage": float(row['daily_usage']),
                    "days_of_cover": float(row['days_of_cover']) if row['days_of_cover'] else None
                }
                for row in low_stock_results
            ]
        }

    except Exception as e:
        logger.error(f"Error getting facility details for {facility_id}: {e}")
        raise HTTPException(status_code=500, detail=f"Internal server error: {str(e)}")

@router.get("/{facility_id}/inventory")
async def get_facility_inventory(
    facility_id: str,
    critical_only: bool = Query(False, description="Return only critical items"),
    low_stock_only: bool = Query(False, description="Return only low stock items"),
    limit: int = Query(100, description="Maximum number of items to return")
):
    """Get inventory for a specific facility"""
    try:
        base_query = """
        SELECT
            i.id, i.sku, i.name, i.description, i.manufacturer, i.unit_cost, i.is_critical,
            fi.current_stock, fi.par_level, fi.daily_usage, fi.reorder_point,
            fi.max_stock_level, fi.location_code, fi.lot_number, fi.expiry_date,
            CASE
                WHEN fi.daily_usage > 0 THEN ROUND(fi.current_stock / fi.daily_usage, 1)
                ELSE NULL
            END as days_of_cover,
            CASE
                WHEN fi.daily_usage > 0 AND fi.current_stock / fi.daily_usage < 7 THEN 'CRITICAL'
                WHEN fi.daily_usage > 0 AND fi.current_stock / fi.daily_usage < 14 THEN 'WARNING'
                ELSE 'NORMAL'
            END as stock_status
        FROM facility_inventory fi
        JOIN inventory_items i ON fi.item_id = i.id
        WHERE fi.facility_id = :facility_id
        """

        values = {"facility_id": facility_id}
        conditions = []

        if critical_only:
            conditions.append("i.is_critical = true")

        if low_stock_only:
            conditions.append("fi.daily_usage > 0 AND fi.current_stock / fi.daily_usage < 14")

        if conditions:
            base_query += " AND " + " AND ".join(conditions)

        base_query += " ORDER BY i.sku LIMIT :limit"
        values["limit"] = limit

        results = await database.fetch_all(base_query, values=values)

        return {
            "facility_id": facility_id,
            "inventory": [
                {
                    "item": {
                        "id": row['id'],
                        "sku": row['sku'],
                        "name": row['name'],
                        "description": row['description'],
                        "manufacturer": row['manufacturer'],
                        "unit_cost": float(row['unit_cost']),
                        "is_critical": row['is_critical']
                    },
                    "stock_info": {
                        "current_stock": row['current_stock'],
                        "par_level": row['par_level'],
                        "daily_usage": float(row['daily_usage']),
                        "reorder_point": row['reorder_point'],
                        "max_stock_level": row['max_stock_level'],
                        "days_of_cover": float(row['days_of_cover']) if row['days_of_cover'] else None,
                        "stock_status": row['stock_status']
                    },
                    "location_info": {
                        "location_code": row['location_code'],
                        "lot_number": row['lot_number'],
                        "expiry_date": row['expiry_date'].isoformat() if row['expiry_date'] else None
                    }
                }
                for row in results
            ],
            "total_count": len(results),
            "filters_applied": {
                "critical_only": critical_only,
                "low_stock_only": low_stock_only
            }
        }

    except Exception as e:
        logger.error(f"Error getting facility inventory for {facility_id}: {e}")
        raise HTTPException(status_code=500, detail=f"Internal server error: {str(e)}")