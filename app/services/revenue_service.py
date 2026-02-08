"""
Revenue Recovery Tracking Service
Manages financial impact assessment and recovery metrics
"""

from decimal import Decimal
from typing import Dict, List, Optional
from datetime import datetime, timedelta
import logging
from app.database import database
from app.models.schemas import ResolutionStatus

logger = logging.getLogger(__name__)

class RevenueService:
    """Service for tracking revenue impact and recovery metrics"""

    async def create_revenue_impact_event(
        self,
        alert_id: str,
        facility_id: str,
        procedure_type_id: str,
        procedures_at_risk: int,
        avg_reimbursement: Decimal
    ) -> str:
        """
        Create a new revenue impact event when supply shortage is detected
        """
        try:
            # Calculate total revenue at risk
            total_revenue_at_risk = procedures_at_risk * avg_reimbursement

            # Generate event ID
            event_id = f"rev-{datetime.utcnow().strftime('%Y%m%d-%H%M%S')}-{facility_id[-8:]}"

            # Insert revenue impact event
            insert_query = """
            INSERT INTO revenue_impact_events (
                id, alert_id, facility_id, procedure_type_id,
                procedures_at_risk, avg_reimbursement, total_revenue_at_risk,
                resolution_status, risk_identified_at
            ) VALUES (
                :id, :alert_id, :facility_id, :procedure_type_id,
                :procedures_at_risk, :avg_reimbursement, :total_revenue_at_risk,
                'at_risk', NOW()
            )
            """

            await database.execute(
                insert_query,
                values={
                    "id": event_id,
                    "alert_id": alert_id,
                    "facility_id": facility_id,
                    "procedure_type_id": procedure_type_id,
                    "procedures_at_risk": procedures_at_risk,
                    "avg_reimbursement": avg_reimbursement,
                    "total_revenue_at_risk": total_revenue_at_risk
                }
            )

            logger.info(f"Created revenue impact event {event_id} for ${total_revenue_at_risk}")
            return event_id

        except Exception as e:
            logger.error(f"Error creating revenue impact event: {e}")
            raise

    async def update_revenue_recovery(
        self,
        event_id: str,
        procedures_preserved: int = 0,
        procedures_delayed: int = 0,
        procedures_cancelled: int = 0,
        revenue_recovered: Decimal = Decimal('0'),
        revenue_lost: Decimal = Decimal('0'),
        resolution_status: str = "mitigated"
    ) -> bool:
        """
        Update revenue impact event with recovery metrics
        """
        try:
            update_query = """
            UPDATE revenue_impact_events
            SET
                procedures_preserved = :procedures_preserved,
                procedures_delayed = :procedures_delayed,
                procedures_cancelled = :procedures_cancelled,
                revenue_recovered = :revenue_recovered,
                revenue_lost = :revenue_lost,
                resolution_status = :resolution_status,
                actions_completed_at = NOW(),
                updated_at = NOW()
            WHERE id = :event_id
            """

            result = await database.execute(
                update_query,
                values={
                    "event_id": event_id,
                    "procedures_preserved": procedures_preserved,
                    "procedures_delayed": procedures_delayed,
                    "procedures_cancelled": procedures_cancelled,
                    "revenue_recovered": revenue_recovered,
                    "revenue_lost": revenue_lost,
                    "resolution_status": resolution_status
                }
            )

            if result > 0:
                logger.info(f"Updated revenue recovery for event {event_id}: ${revenue_recovered} recovered")
                return True
            else:
                logger.warning(f"Revenue impact event {event_id} not found for update")
                return False

        except Exception as e:
            logger.error(f"Error updating revenue recovery: {e}")
            raise

    async def calculate_recovery_metrics(self, facility_id: str, days: int = 30) -> Dict:
        """
        Calculate comprehensive recovery metrics for a facility
        """
        try:
            # Get all revenue impact events for the time period
            events_query = """
            SELECT
                rie.*,
                pt.name as procedure_name,
                f.name as facility_name
            FROM revenue_impact_events rie
            JOIN procedure_types pt ON rie.procedure_type_id = pt.id
            JOIN healthcare_facilities f ON rie.facility_id = f.id
            WHERE rie.facility_id = :facility_id
              AND rie.risk_identified_at >= :start_date
            ORDER BY rie.risk_identified_at DESC
            """

            start_date = datetime.utcnow() - timedelta(days=days)
            events = await database.fetch_all(
                events_query,
                values={"facility_id": facility_id, "start_date": start_date}
            )

            # Calculate aggregate metrics
            total_events = len(events)
            total_revenue_at_risk = sum(float(e['total_revenue_at_risk']) for e in events)
            total_revenue_recovered = sum(float(e['revenue_recovered']) for e in events)
            total_revenue_lost = sum(float(e['revenue_lost']) for e in events)
            total_procedures_at_risk = sum(e['procedures_at_risk'] for e in events)
            total_procedures_preserved = sum(e['procedures_preserved'] for e in events)

            # Calculate rates
            recovery_rate = (total_revenue_recovered / total_revenue_at_risk * 100) if total_revenue_at_risk > 0 else 0
            procedure_preservation_rate = (total_procedures_preserved / total_procedures_at_risk * 100) if total_procedures_at_risk > 0 else 0

            # Group by resolution status
            by_status = {}
            for event in events:
                status = event['resolution_status']
                if status not in by_status:
                    by_status[status] = {
                        'count': 0,
                        'total_revenue_at_risk': Decimal('0'),
                        'total_revenue_recovered': Decimal('0'),
                        'events': []
                    }
                by_status[status]['count'] += 1
                by_status[status]['total_revenue_at_risk'] += event['total_revenue_at_risk']
                by_status[status]['total_revenue_recovered'] += event['revenue_recovered']
                by_status[status]['events'].append({
                    'id': event['id'],
                    'procedure_name': event['procedure_name'],
                    'procedures_at_risk': event['procedures_at_risk'],
                    'total_revenue_at_risk': float(event['total_revenue_at_risk']),
                    'revenue_recovered': float(event['revenue_recovered']),
                    'risk_identified_at': event['risk_identified_at'].isoformat()
                })

            # Get facility name
            facility_query = "SELECT name FROM healthcare_facilities WHERE id = :facility_id"
            facility_result = await database.fetch_one(facility_query, values={"facility_id": facility_id})
            facility_name = facility_result['name'] if facility_result else "Unknown Facility"

            return {
                'facility_id': facility_id,
                'facility_name': facility_name,
                'time_period_days': days,
                'summary': {
                    'total_events': total_events,
                    'total_revenue_at_risk': total_revenue_at_risk,
                    'total_revenue_recovered': total_revenue_recovered,
                    'total_revenue_lost': total_revenue_lost,
                    'recovery_rate_percent': round(recovery_rate, 1),
                    'total_procedures_at_risk': total_procedures_at_risk,
                    'total_procedures_preserved': total_procedures_preserved,
                    'procedure_preservation_rate_percent': round(procedure_preservation_rate, 1)
                },
                'by_status': {
                    status: {
                        'count': data['count'],
                        'total_revenue_at_risk': float(data['total_revenue_at_risk']),
                        'total_revenue_recovered': float(data['total_revenue_recovered']),
                        'events': data['events']
                    }
                    for status, data in by_status.items()
                },
                'calculated_at': datetime.utcnow().isoformat()
            }

        except Exception as e:
            logger.error(f"Error calculating recovery metrics: {e}")
            raise

    async def get_active_revenue_events(self, facility_id: Optional[str] = None) -> List[Dict]:
        """
        Get currently active revenue impact events requiring attention
        """
        try:
            base_query = """
            SELECT
                rie.*,
                pt.name as procedure_name,
                f.name as facility_name,
                a.title as alert_title,
                a.severity as alert_severity
            FROM revenue_impact_events rie
            JOIN procedure_types pt ON rie.procedure_type_id = pt.id
            JOIN healthcare_facilities f ON rie.facility_id = f.id
            LEFT JOIN alerts a ON rie.alert_id = a.id
            WHERE rie.resolution_status IN ('at_risk', 'mitigated', 'partially_resolved')
            """

            values = {}
            if facility_id:
                base_query += " AND rie.facility_id = :facility_id"
                values["facility_id"] = facility_id

            base_query += " ORDER BY rie.total_revenue_at_risk DESC"

            results = await database.fetch_all(base_query, values=values)

            return [
                {
                    'id': row['id'],
                    'facility_name': row['facility_name'],
                    'procedure_name': row['procedure_name'],
                    'procedures_at_risk': row['procedures_at_risk'],
                    'total_revenue_at_risk': float(row['total_revenue_at_risk']),
                    'revenue_recovered': float(row['revenue_recovered']),
                    'resolution_status': row['resolution_status'],
                    'alert': {
                        'title': row['alert_title'],
                        'severity': row['alert_severity']
                    } if row['alert_title'] else None,
                    'risk_identified_at': row['risk_identified_at'].isoformat(),
                    'days_at_risk': (datetime.utcnow() - row['risk_identified_at']).days
                }
                for row in results
            ]

        except Exception as e:
            logger.error(f"Error getting active revenue events: {e}")
            raise

    async def project_revenue_impact(
        self,
        facility_id: str,
        item_sku: str,
        shortage_duration_hours: int
    ) -> Dict:
        """
        Project potential revenue impact based on shortage duration
        """
        try:
            # Get procedures that use this item
            procedures_query = """
            SELECT
                pt.id, pt.name, pt.avg_reimbursement, pt.avg_duration_minutes,
                pt.critical_supplies
            FROM procedure_types pt
            WHERE :item_sku = ANY(pt.critical_supplies)
            """

            procedures = await database.fetch_all(
                procedures_query,
                values={"item_sku": item_sku}
            )

            if not procedures:
                return {
                    'projected_impact': 'No procedures identified for this item',
                    'total_revenue_at_risk': 0
                }

            # Get daily procedure volume (simplified calculation)
            # In production, this would use historical scheduling data
            daily_procedures_per_type = 3  # Average procedures per type per day
            hours_per_day = 24
            procedures_per_hour = daily_procedures_per_type / hours_per_day

            projected_impact = []
            total_revenue_at_risk = Decimal('0')

            for proc in procedures:
                affected_procedures = int(procedures_per_hour * shortage_duration_hours)
                revenue_at_risk = affected_procedures * proc['avg_reimbursement']
                total_revenue_at_risk += revenue_at_risk

                projected_impact.append({
                    'procedure_type': proc['name'],
                    'avg_reimbursement': float(proc['avg_reimbursement']),
                    'affected_procedures': affected_procedures,
                    'revenue_at_risk': float(revenue_at_risk)
                })

            return {
                'facility_id': facility_id,
                'item_sku': item_sku,
                'shortage_duration_hours': shortage_duration_hours,
                'projected_impact': projected_impact,
                'total_revenue_at_risk': float(total_revenue_at_risk),
                'projected_at': datetime.utcnow().isoformat()
            }

        except Exception as e:
            logger.error(f"Error projecting revenue impact: {e}")
            raise