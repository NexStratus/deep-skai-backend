"""
Immediate Fill Ratio (IFR) Calculation Engine
Core business logic for supply chain risk assessment
"""

from decimal import Decimal
from typing import Dict, List, Optional, Tuple
from datetime import datetime, timedelta
import logging
from app.database import database
from app.models.schemas import RiskLevel, AlertSeverity

logger = logging.getLogger(__name__)

class IFREngine:
    """Immediate Fill Ratio calculation and risk assessment engine"""

    # Business rule thresholds
    CRITICAL_THRESHOLD = Decimal('0.4')
    WARNING_THRESHOLD = Decimal('0.7')

    @staticmethod
    def calculate_atp(branch_on_hand: int, committed: int, inbound: int, allocation_factor: Decimal) -> int:
        """
        Calculate Available to Promise (ATP)
        ATP = max(on_hand - committed, 0) + (allocation_factor * inbound)
        """
        available = max(branch_on_hand - committed, 0)
        allocated_inbound = int(allocation_factor * inbound)
        return available + allocated_inbound

    @staticmethod
    def calculate_ifr(atp: int, demand_quantity: int) -> Optional[Decimal]:
        """
        Calculate Immediate Fill Ratio (IFR)
        IFR = ATP / demand_quantity
        """
        if demand_quantity <= 0:
            return None
        return Decimal(atp) / Decimal(demand_quantity)

    @staticmethod
    def determine_risk_level(ifr: Optional[Decimal]) -> RiskLevel:
        """Determine risk level based on IFR thresholds"""
        if ifr is None:
            return RiskLevel.NORMAL

        if ifr < IFREngine.CRITICAL_THRESHOLD:
            return RiskLevel.CRITICAL
        elif ifr < IFREngine.WARNING_THRESHOLD:
            return RiskLevel.WARNING
        else:
            return RiskLevel.NORMAL

    @staticmethod
    def determine_alert_severity(risk_level: RiskLevel) -> AlertSeverity:
        """Map risk level to alert severity"""
        if risk_level == RiskLevel.CRITICAL:
            return AlertSeverity.critical
        elif risk_level == RiskLevel.WARNING:
            return AlertSeverity.warning
        else:
            return AlertSeverity.info

    async def process_branch_snapshot(self, snapshot_data: Dict) -> Dict:
        """
        Process a single branch snapshot and calculate IFR metrics
        """
        try:
            # Extract snapshot data
            branch_on_hand = snapshot_data['branch_on_hand']
            committed = snapshot_data['committed']
            inbound = snapshot_data['inbound']
            allocation_factor = Decimal(str(snapshot_data['allocation_factor']))
            demand_quantity = snapshot_data.get('demand_quantity', 50)  # Default demand

            # Calculate ATP and IFR
            atp = self.calculate_atp(branch_on_hand, committed, inbound, allocation_factor)
            ifr = self.calculate_ifr(atp, demand_quantity)
            risk_level = self.determine_risk_level(ifr)

            return {
                'atp': atp,
                'ifr': float(ifr) if ifr else None,
                'risk_level': risk_level.value,
                'alert_severity': self.determine_alert_severity(risk_level).value,
                'calculated_at': datetime.utcnow()
            }

        except Exception as e:
            logger.error(f"Error processing branch snapshot: {e}")
            raise

    async def get_current_ifr_status(self, facility_id: str, item_id: str) -> Optional[Dict]:
        """Get current IFR status for a specific facility and item"""
        query = """
        SELECT
            ic.*,
            i.sku,
            i.name as item_name,
            f.name as facility_name
        FROM ifr_calculations ic
        JOIN inventory_items i ON ic.item_id = i.id
        JOIN healthcare_facilities f ON ic.facility_id = f.id
        WHERE ic.facility_id = :facility_id
          AND ic.item_id = :item_id
        ORDER BY ic.calculated_at DESC
        LIMIT 1
        """

        result = await database.fetch_one(
            query,
            values={"facility_id": facility_id, "item_id": item_id}
        )

        if result:
            return dict(result)
        return None

    async def get_facility_risk_summary(self, facility_id: str) -> Dict:
        """Get comprehensive risk summary for a facility"""

        # Get current IFR calculations for all items at facility
        ifr_query = """
        SELECT
            ic.*,
            i.sku,
            i.name as item_name,
            i.is_critical
        FROM ifr_calculations ic
        JOIN inventory_items i ON ic.item_id = i.id
        WHERE ic.facility_id = :facility_id
          AND ic.calculated_at >= NOW() - INTERVAL '24 hours'
        ORDER BY ic.calculated_at DESC
        """

        ifr_results = await database.fetch_all(ifr_query, values={"facility_id": facility_id})

        # Categorize by risk level
        critical_items = []
        warning_items = []
        normal_items = []

        for row in ifr_results:
            item_data = {
                'sku': row['sku'],
                'name': row['item_name'],
                'ifr': float(row['ifr']) if row['ifr'] else None,
                'atp': row['atp'],
                'risk_level': row['risk_level'],
                'is_critical': row['is_critical'],
                'calculated_at': row['calculated_at']
            }

            if row['risk_level'] == 'CRITICAL':
                critical_items.append(item_data)
            elif row['risk_level'] == 'WARNING':
                warning_items.append(item_data)
            else:
                normal_items.append(item_data)

        # Get facility name
        facility_query = "SELECT name FROM healthcare_facilities WHERE id = :facility_id"
        facility_result = await database.fetch_one(facility_query, values={"facility_id": facility_id})
        facility_name = facility_result['name'] if facility_result else "Unknown Facility"

        # Get revenue at risk
        revenue_query = """
        SELECT COALESCE(SUM(total_revenue_at_risk), 0) as total_revenue_at_risk
        FROM revenue_impact_events
        WHERE facility_id = :facility_id
          AND resolution_status = 'at_risk'
        """
        revenue_result = await database.fetch_one(revenue_query, values={"facility_id": facility_id})
        total_revenue_at_risk = revenue_result['total_revenue_at_risk'] if revenue_result else Decimal('0')

        # Get active alerts count
        alerts_query = """
        SELECT COUNT(*) as active_alerts
        FROM alerts
        WHERE facility_id = :facility_id
          AND status = 'active'
        """
        alerts_result = await database.fetch_one(alerts_query, values={"facility_id": facility_id})
        active_alerts_count = alerts_result['active_alerts'] if alerts_result else 0

        # Get pending actions count
        actions_query = """
        SELECT COUNT(*) as pending_actions
        FROM action_recommendations ar
        JOIN alerts a ON ar.alert_id = a.id
        WHERE a.facility_id = :facility_id
          AND ar.status = 'pending'
        """
        actions_result = await database.fetch_one(actions_query, values={"facility_id": facility_id})
        pending_actions_count = actions_result['pending_actions'] if actions_result else 0

        return {
            'facility_id': facility_id,
            'facility_name': facility_name,
            'critical_items': critical_items,
            'warning_items': warning_items,
            'normal_items': normal_items,
            'total_revenue_at_risk': float(total_revenue_at_risk),
            'active_alerts_count': active_alerts_count,
            'pending_actions_count': pending_actions_count,
            'last_updated': datetime.utcnow()
        }

    async def trigger_ifr_alert(self, facility_id: str, item_id: str, ifr_data: Dict) -> Optional[str]:
        """
        Create an alert if IFR crosses critical or warning thresholds
        Returns alert ID if created, None otherwise
        """
        try:
            risk_level = ifr_data['risk_level']

            # Only create alerts for CRITICAL or WARNING
            if risk_level not in ['CRITICAL', 'WARNING']:
                return None

            # Check if similar alert already exists and is active
            existing_alert_query = """
            SELECT id FROM alerts
            WHERE facility_id = :facility_id
              AND alert_type = 'immediate_fill_ratio'
              AND status = 'active'
              AND message LIKE '%' || (SELECT sku FROM inventory_items WHERE id = :item_id) || '%'
            """

            existing = await database.fetch_one(
                existing_alert_query,
                values={"facility_id": facility_id, "item_id": item_id}
            )

            if existing:
                logger.info(f"IFR alert already exists for facility {facility_id}, item {item_id}")
                return existing['id']

            # Get item and facility details
            details_query = """
            SELECT
                i.sku, i.name as item_name,
                f.name as facility_name
            FROM inventory_items i, healthcare_facilities f
            WHERE i.id = :item_id AND f.id = :facility_id
            """

            details = await database.fetch_one(
                details_query,
                values={"facility_id": facility_id, "item_id": item_id}
            )

            if not details:
                logger.error(f"Could not find item or facility details")
                return None

            # Create alert
            alert_id = f"alert-{datetime.utcnow().strftime('%Y%m%d-%H%M%S')}-{details['sku']}"
            ifr_value = ifr_data['ifr']
            atp = ifr_data['atp']

            severity = 'critical' if risk_level == 'CRITICAL' else 'warning'
            threshold = 0.4 if risk_level == 'CRITICAL' else 0.7

            title = f"{'CRITICAL' if risk_level == 'CRITICAL' else 'WARNING'}: {details['sku']} IFR Below {threshold} Threshold"

            message = f"{details['sku']} ({details['item_name']}) has IFR of {ifr_value:.2f} at {details['facility_name']}. Only {atp} units available vs demand. {'Immediate action required.' if risk_level == 'CRITICAL' else 'Monitor closely.'}"

            insert_alert_query = """
            INSERT INTO alerts (id, alert_type, title, message, severity, status, facility_id, created_at, source)
            VALUES (:id, 'immediate_fill_ratio', :title, :message, :severity, 'active', :facility_id, NOW(), 'IFR Monitor')
            """

            await database.execute(
                insert_alert_query,
                values={
                    "id": alert_id,
                    "title": title,
                    "message": message,
                    "severity": severity,
                    "facility_id": facility_id
                }
            )

            logger.info(f"Created IFR alert {alert_id} for {details['sku']} at {details['facility_name']}")
            return alert_id

        except Exception as e:
            logger.error(f"Error creating IFR alert: {e}")
            return None