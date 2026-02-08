"""
Metrics API Router - Days of cover and KPI endpoints
"""

from fastapi import APIRouter, HTTPException, Query
from typing import Optional
from datetime import datetime, timedelta
from app.database import database
from app.models.schemas import MetricsResponse
import logging

logger = logging.getLogger(__name__)
router = APIRouter()

@router.get("/cover")
async def get_days_of_cover_metrics(
    facility_id: Optional[str] = Query(None, description="Filter by facility"),
    risk_level: Optional[str] = Query(None, description="Filter by risk level")
):
    """
    Get days of cover metrics for all facilities or a specific facility
    Supports the frontend's metrics dashboard
    """
    try:
        # Build base query for current days of cover
        base_query = """
        SELECT
            f.id as facility_id,
            f.name as facility_name,
            f.city, f.state,
            COUNT(DISTINCT fi.item_id) as total_items,
            SUM(CASE
                WHEN fi.daily_usage > 0 AND fi.current_stock / fi.daily_usage < 7 THEN 1
                ELSE 0
            END) as critical_items,
            SUM(CASE
                WHEN fi.daily_usage > 0 AND fi.current_stock / fi.daily_usage >= 7 AND fi.current_stock / fi.daily_usage < 14 THEN 1
                ELSE 0
            END) as warning_items,
            SUM(CASE
                WHEN fi.daily_usage > 0 AND fi.current_stock / fi.daily_usage >= 14 THEN 1
                ELSE 0
            END) as normal_items,
            AVG(CASE
                WHEN fi.daily_usage > 0 THEN fi.current_stock / fi.daily_usage
                ELSE NULL
            END) as avg_days_of_cover
        FROM healthcare_facilities f
        LEFT JOIN facility_inventory fi ON f.id = fi.facility_id
        """

        conditions = []
        values = {}

        if facility_id:
            conditions.append("f.id = :facility_id")
            values["facility_id"] = facility_id

        if conditions:
            base_query += " WHERE " + " AND ".join(conditions)

        base_query += """
        GROUP BY f.id, f.name, f.city, f.state
        ORDER BY f.name
        """

        results = await database.fetch_all(base_query, values=values)

        # If single facility requested, get detailed item breakdown
        if facility_id and results:
            low_stock_query = """
            SELECT
                i.sku, i.name as item_name, i.is_critical,
                fi.current_stock, fi.par_level, fi.daily_usage,
                CASE
                    WHEN fi.daily_usage > 0 THEN ROUND(fi.current_stock / fi.daily_usage, 1)
                    ELSE NULL
                END as days_of_cover,
                CASE
                    WHEN fi.daily_usage > 0 AND fi.current_stock / fi.daily_usage < 7 THEN 'CRITICAL'
                    WHEN fi.daily_usage > 0 AND fi.current_stock / fi.daily_usage < 14 THEN 'WARNING'
                    ELSE 'NORMAL'
                END as risk_level,
                fi.location_code
            FROM facility_inventory fi
            JOIN inventory_items i ON fi.item_id = i.id
            WHERE fi.facility_id = :facility_id
              AND fi.daily_usage > 0
              AND fi.current_stock / fi.daily_usage < 14
            ORDER BY
                CASE
                    WHEN fi.current_stock / fi.daily_usage < 7 THEN 1
                    WHEN fi.current_stock / fi.daily_usage < 14 THEN 2
                    ELSE 3
                END,
                fi.current_stock / fi.daily_usage ASC
            """

            low_stock_results = await database.fetch_all(low_stock_query, values={"facility_id": facility_id})

            facility = results[0]
            return {
                "facility_id": facility['facility_id'],
                "facility_name": facility['facility_name'],
                "city": facility['city'],
                "state": facility['state'],
                "total_items": facility['total_items'],
                "critical_items": facility['critical_items'],
                "warning_items": facility['warning_items'],
                "normal_items": facility['normal_items'],
                "avg_days_of_cover": float(facility['avg_days_of_cover']) if facility['avg_days_of_cover'] else 0,
                "low_stock_items": [
                    {
                        "sku": row['sku'],
                        "name": row['item_name'],
                        "is_critical": row['is_critical'],
                        "current_stock": row['current_stock'],
                        "par_level": row['par_level'],
                        "daily_usage": float(row['daily_usage']),
                        "days_of_cover": float(row['days_of_cover']) if row['days_of_cover'] else None,
                        "risk_level": row['risk_level'],
                        "location_code": row['location_code']
                    }
                    for row in low_stock_results
                ],
                "last_calculated": datetime.utcnow().isoformat()
            }

        # Return summary for all facilities
        return {
            "facilities": [
                {
                    "facility_id": row['facility_id'],
                    "facility_name": row['facility_name'],
                    "city": row['city'],
                    "state": row['state'],
                    "total_items": row['total_items'],
                    "critical_items": row['critical_items'],
                    "warning_items": row['warning_items'],
                    "normal_items": row['normal_items'],
                    "avg_days_of_cover": float(row['avg_days_of_cover']) if row['avg_days_of_cover'] else 0
                }
                for row in results
            ],
            "summary": {
                "total_facilities": len(results),
                "total_items": sum(row['total_items'] for row in results),
                "total_critical_items": sum(row['critical_items'] for row in results),
                "total_warning_items": sum(row['warning_items'] for row in results),
                "overall_avg_days_of_cover": sum(row['avg_days_of_cover'] for row in results if row['avg_days_of_cover']) / len([r for r in results if r['avg_days_of_cover']]) if results else 0
            },
            "last_calculated": datetime.utcnow().isoformat()
        }

    except Exception as e:
        logger.error(f"Error getting days of cover metrics: {e}")
        raise HTTPException(status_code=500, detail=f"Internal server error: {str(e)}")

@router.get("/ifr")
async def get_ifr_metrics(
    facility_id: Optional[str] = Query(None, description="Filter by facility"),
    hours: int = Query(24, description="Hours to look back for IFR calculations")
):
    """Get Immediate Fill Ratio metrics"""
    try:
        # Get recent IFR calculations
        base_query = """
        SELECT
            ic.*,
            i.sku, i.name as item_name, i.is_critical,
            f.name as facility_name
        FROM ifr_calculations ic
        JOIN inventory_items i ON ic.item_id = i.id
        JOIN healthcare_facilities f ON ic.facility_id = f.id
        WHERE ic.calculated_at >= :start_time
        """

        values = {"start_time": datetime.utcnow() - timedelta(hours=hours)}

        if facility_id:
            base_query += " AND ic.facility_id = :facility_id"
            values["facility_id"] = facility_id

        base_query += " ORDER BY ic.calculated_at DESC"

        results = await database.fetch_all(base_query, values=values)

        # Categorize by risk level
        critical_ifr = [r for r in results if r['risk_level'] == 'CRITICAL']
        warning_ifr = [r for r in results if r['risk_level'] == 'WARNING']
        normal_ifr = [r for r in results if r['risk_level'] == 'NORMAL']

        return {
            "summary": {
                "total_calculations": len(results),
                "critical_count": len(critical_ifr),
                "warning_count": len(warning_ifr),
                "normal_count": len(normal_ifr),
                "time_period_hours": hours
            },
            "critical_items": [
                {
                    "facility_id": row['facility_id'],
                    "facility_name": row['facility_name'],
                    "item_sku": row['sku'],
                    "item_name": row['item_name'],
                    "is_critical": row['is_critical'],
                    "ifr": float(row['ifr']) if row['ifr'] else None,
                    "atp": row['atp'],
                    "demand_quantity": row['demand_quantity'],
                    "calculated_at": row['calculated_at'].isoformat()
                }
                for row in critical_ifr
            ],
            "warning_items": [
                {
                    "facility_id": row['facility_id'],
                    "facility_name": row['facility_name'],
                    "item_sku": row['sku'],
                    "item_name": row['item_name'],
                    "is_critical": row['is_critical'],
                    "ifr": float(row['ifr']) if row['ifr'] else None,
                    "atp": row['atp'],
                    "demand_quantity": row['demand_quantity'],
                    "calculated_at": row['calculated_at'].isoformat()
                }
                for row in warning_ifr
            ],
            "last_updated": datetime.utcnow().isoformat()
        }

    except Exception as e:
        logger.error(f"Error getting IFR metrics: {e}")
        raise HTTPException(status_code=500, detail=f"Internal server error: {str(e)}")

@router.get("/revenue")
async def get_revenue_metrics(
    facility_id: Optional[str] = Query(None, description="Filter by facility"),
    days: int = Query(30, description="Days to look back for revenue data")
):
    """Get revenue impact and recovery metrics"""
    try:
        base_query = """
        SELECT
            rie.*,
            f.name as facility_name,
            pt.name as procedure_name
        FROM revenue_impact_events rie
        JOIN healthcare_facilities f ON rie.facility_id = f.id
        LEFT JOIN procedure_types pt ON rie.procedure_type_id = pt.id
        WHERE rie.risk_identified_at >= :start_date
        """

        values = {"start_date": datetime.utcnow() - timedelta(days=days)}

        if facility_id:
            base_query += " AND rie.facility_id = :facility_id"
            values["facility_id"] = facility_id

        base_query += " ORDER BY rie.risk_identified_at DESC"

        results = await database.fetch_all(base_query, values=values)

        # Calculate totals
        total_revenue_at_risk = sum(float(r['total_revenue_at_risk']) for r in results)
        total_revenue_lost = sum(float(r['revenue_lost']) for r in results)
        total_revenue_recovered = sum(float(r['revenue_recovered']) for r in results)

        # Group by status
        by_status = {}
        for row in results:
            status = row['resolution_status']
            if status not in by_status:
                by_status[status] = []
            by_status[status].append(row)

        return {
            "summary": {
                "total_events": len(results),
                "total_revenue_at_risk": total_revenue_at_risk,
                "total_revenue_lost": total_revenue_lost,
                "total_revenue_recovered": total_revenue_recovered,
                "recovery_rate": (total_revenue_recovered / total_revenue_at_risk * 100) if total_revenue_at_risk > 0 else 0,
                "time_period_days": days
            },
            "by_status": {
                status: {
                    "count": len(events),
                    "total_revenue_at_risk": sum(float(e['total_revenue_at_risk']) for e in events),
                    "events": [
                        {
                            "id": e['id'],
                            "facility_name": e['facility_name'],
                            "procedure_name": e['procedure_name'],
                            "procedures_at_risk": e['procedures_at_risk'],
                            "total_revenue_at_risk": float(e['total_revenue_at_risk']),
                            "risk_identified_at": e['risk_identified_at'].isoformat()
                        }
                        for e in events
                    ]
                }
                for status, events in by_status.items()
            },
            "last_updated": datetime.utcnow().isoformat()
        }

    except Exception as e:
        logger.error(f"Error getting revenue metrics: {e}")
        raise HTTPException(status_code=500, detail=f"Internal server error: {str(e)}")