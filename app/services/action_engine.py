"""
Action Recommendation Engine
Generates and manages role-specific action recommendations
"""

from decimal import Decimal
from typing import Dict, List, Optional, Tuple
from datetime import datetime, timedelta
import logging
from app.database import database
from app.models.schemas import RiskLevel

logger = logging.getLogger(__name__)

class ActionEngine:
    """Service for generating and managing role-specific action recommendations"""

    # Role-based action priorities and capabilities
    ROLE_CAPABILITIES = {
        'ReceivingLead': {
            'actions': ['internal_lending', 'emergency_transfer', 'inventory_verification'],
            'max_cost_authorization': 1000,
            'typical_sla_hours': 2
        },
        'PharmacyPurchasingLead': {
            'actions': ['alternate_buy', 'emergency_purchase', 'supplier_negotiation'],
            'max_cost_authorization': 10000,
            'typical_sla_hours': 24
        },
        'PeriopSupplyManager': {
            'actions': ['resequence_cases', 'procedure_coordination', 'clinical_substitution'],
            'max_cost_authorization': 0,
            'typical_sla_hours': 4
        },
        'SupplyChainDirector': {
            'actions': ['escalation', 'strategic_sourcing', 'executive_coordination'],
            'max_cost_authorization': 50000,
            'typical_sla_hours': 8
        },
        'DistributorRep': {
            'actions': ['escalation', 'allocation_request', 'emergency_delivery'],
            'max_cost_authorization': 0,
            'typical_sla_hours': 8
        },
        'ServiceChief': {
            'actions': ['case_postponement', 'clinical_protocol_change', 'patient_coordination'],
            'max_cost_authorization': 0,
            'typical_sla_hours': 6
        }
    }

    async def generate_action_recommendations(
        self,
        alert_id: str,
        facility_id: str,
        item_id: str,
        risk_level: RiskLevel,
        shortage_context: Dict
    ) -> List[str]:
        """
        Generate comprehensive action recommendations based on risk level and context
        """
        try:
            # Get item and facility details
            context_query = """
            SELECT
                i.sku, i.name as item_name, i.is_critical, i.unit_cost,
                f.name as facility_name,
                fi.current_stock, fi.par_level, fi.daily_usage
            FROM inventory_items i
            JOIN healthcare_facilities f ON f.id = :facility_id
            JOIN facility_inventory fi ON fi.item_id = i.id AND fi.facility_id = f.id
            WHERE i.id = :item_id
            """

            context = await database.fetch_one(
                context_query,
                values={"facility_id": facility_id, "item_id": item_id}
            )

            if not context:
                raise Exception("Could not retrieve item/facility context")

            # Get available users by role at this facility
            users_query = """
            SELECT id, name, role, email
            FROM users
            WHERE organization = (
                SELECT COALESCE(hs.name, 'UNC Health')
                FROM healthcare_facilities f
                LEFT JOIN healthcare_systems hs ON f.system_id = hs.id
                WHERE f.id = :facility_id
            )
            AND is_active = true
            """

            users = await database.fetch_all(users_query, values={"facility_id": facility_id})
            users_by_role = {user['role']: user for user in users}

            generated_actions = []

            # Generate actions based on risk level and item criticality
            if risk_level == RiskLevel.CRITICAL:
                actions = await self._generate_critical_actions(
                    alert_id, context, shortage_context, users_by_role
                )
                generated_actions.extend(actions)

            elif risk_level == RiskLevel.WARNING:
                actions = await self._generate_warning_actions(
                    alert_id, context, shortage_context, users_by_role
                )
                generated_actions.extend(actions)

            # Sort by priority and return IDs
            generated_actions.sort(key=lambda x: x['priority'])
            action_ids = []

            for action in generated_actions:
                action_id = await self._create_action_recommendation(action)
                if action_id:
                    action_ids.append(action_id)

            logger.info(f"Generated {len(action_ids)} action recommendations for alert {alert_id}")
            return action_ids

        except Exception as e:
            logger.error(f"Error generating action recommendations: {e}")
            raise

    async def _generate_critical_actions(
        self,
        alert_id: str,
        context: Dict,
        shortage_context: Dict,
        users_by_role: Dict
    ) -> List[Dict]:
        """Generate actions for critical risk situations"""
        actions = []

        # Priority 1: Immediate internal lending (fastest response)
        if 'ReceivingLead' in users_by_role:
            actions.append({
                'alert_id': alert_id,
                'target_role': 'ReceivingLead',
                'priority': 1,
                'action_type': 'internal_lending',
                'title': f'URGENT: Internal Transfer - {context["sku"]}',
                'description': f'Immediate internal lending of {context["sku"]} ({context["item_name"]}) from other facilities. Contact sister facilities within network for emergency transfer. Current stock: {context["current_stock"]}, Daily usage: {context["daily_usage"]}.',
                'sla_hours': 2,
                'estimated_cost': Decimal('150.00'),  # Transfer costs
                'estimated_revenue_impact': self._calculate_revenue_impact(context, 8),  # 8 hours savings
                'assigned_to': users_by_role['ReceivingLead']['id']
            })

        # Priority 2: Emergency purchase with alternates
        if 'PharmacyPurchasingLead' in users_by_role:
            emergency_cost = context['unit_cost'] * Decimal('1.15') * 25  # 15% premium on 25 units
            actions.append({
                'alert_id': alert_id,
                'target_role': 'PharmacyPurchasingLead',
                'priority': 2,
                'action_type': 'alternate_buy',
                'title': f'Emergency Purchase: {context["sku"]} Alternatives',
                'description': f'Place emergency order for {context["sku"]} or approved alternatives. Contact Cardinal Health, Medline, and backup suppliers. Authorize premium pricing if necessary. Target: 25 units minimum.',
                'sla_hours': 24,
                'estimated_cost': emergency_cost,
                'estimated_revenue_impact': self._calculate_revenue_impact(context, 24),
                'assigned_to': users_by_role['PharmacyPurchasingLead']['id']
            })

        # Priority 3: Clinical case management
        if 'PeriopSupplyManager' in users_by_role:
            actions.append({
                'alert_id': alert_id,
                'target_role': 'PeriopSupplyManager',
                'priority': 3,
                'action_type': 'resequence_cases',
                'title': f'CRITICAL: Resequence Cases Using {context["sku"]}',
                'description': f'Coordinate with clinical teams to resequence procedures requiring {context["sku"]}. Prioritize highest-acuity and highest-reimbursement cases. Defer elective procedures if necessary.',
                'sla_hours': 4,
                'estimated_cost': Decimal('0.00'),
                'estimated_revenue_impact': self._calculate_revenue_impact(context, 48),
                'assigned_to': users_by_role['PeriopSupplyManager']['id']
            })

        # Priority 4: Distributor escalation
        if 'DistributorRep' in users_by_role:
            actions.append({
                'alert_id': alert_id,
                'target_role': 'DistributorRep',
                'priority': 4,
                'action_type': 'escalation',
                'title': f'Distributor Escalation: {context["sku"]} Emergency Allocation',
                'description': f'Escalate {context["sku"]} shortage to distributor management. Request emergency allocation from alternative branches or direct manufacturer shipment. Leverage contract terms for critical supply guarantee.',
                'sla_hours': 8,
                'estimated_cost': Decimal('0.00'),
                'estimated_revenue_impact': self._calculate_revenue_impact(context, 12),
                'assigned_to': users_by_role['DistributorRep']['id']
            })

        return actions

    async def _generate_warning_actions(
        self,
        alert_id: str,
        context: Dict,
        shortage_context: Dict,
        users_by_role: Dict
    ) -> List[Dict]:
        """Generate actions for warning-level risk situations"""
        actions = []

        # Priority 1: Proactive sourcing
        if 'PharmacyPurchasingLead' in users_by_role:
            actions.append({
                'alert_id': alert_id,
                'target_role': 'PharmacyPurchasingLead',
                'priority': 1,
                'action_type': 'proactive_sourcing',
                'title': f'Proactive Sourcing: {context["sku"]} Stock Building',
                'description': f'Proactively source additional {context["sku"]} inventory. Contact primary and secondary suppliers for availability and lead times. Build safety stock above par level.',
                'sla_hours': 48,
                'estimated_cost': context['unit_cost'] * 20,  # 20 additional units
                'estimated_revenue_impact': self._calculate_revenue_impact(context, 72),
                'assigned_to': users_by_role['PharmacyPurchasingLead']['id']
            })

        # Priority 2: Monitoring and coordination
        if 'ReceivingLead' in users_by_role:
            actions.append({
                'alert_id': alert_id,
                'target_role': 'ReceivingLead',
                'priority': 2,
                'action_type': 'enhanced_monitoring',
                'title': f'Enhanced Monitoring: {context["sku"]} Usage Tracking',
                'description': f'Implement enhanced monitoring for {context["sku"]} usage and inventory levels. Daily stock verification and usage reporting. Coordinate with clinical teams on consumption patterns.',
                'sla_hours': 24,
                'estimated_cost': Decimal('0.00'),
                'estimated_revenue_impact': self._calculate_revenue_impact(context, 24),
                'assigned_to': users_by_role['ReceivingLead']['id']
            })

        return actions

    def _calculate_revenue_impact(self, context: Dict, hours_saved: int) -> Decimal:
        """
        Calculate estimated revenue impact based on timing improvement
        Simplified calculation - in production would use procedure scheduling data
        """
        # Estimate procedures affected per day
        daily_usage = float(context.get('daily_usage', 2.4))
        procedures_per_day = daily_usage / 2  # Rough estimate: 2 units per procedure

        # Average procedure reimbursement
        avg_reimbursement = Decimal('8500.00')  # From demo data

        # Calculate impact based on timing
        hours_per_day = 24
        procedures_affected = procedures_per_day * (hours_saved / hours_per_day)

        return Decimal(str(procedures_affected)) * avg_reimbursement

    async def _create_action_recommendation(self, action_data: Dict) -> Optional[str]:
        """
        Create an action recommendation record in the database
        """
        try:
            action_id = f"action-{datetime.utcnow().strftime('%Y%m%d-%H%M%S')}-{action_data['priority']}"

            insert_query = """
            INSERT INTO action_recommendations (
                id, alert_id, target_role, priority, action_type, title, description,
                sla_hours, estimated_cost, estimated_revenue_impact, status, assigned_to, created_at
            ) VALUES (
                :id, :alert_id, :target_role, :priority, :action_type, :title, :description,
                :sla_hours, :estimated_cost, :estimated_revenue_impact, 'pending', :assigned_to, NOW()
            )
            """

            await database.execute(insert_query, values={
                "id": action_id,
                **action_data
            })

            logger.info(f"Created action recommendation {action_id}")
            return action_id

        except Exception as e:
            logger.error(f"Error creating action recommendation: {e}")
            return None

    async def update_action_status(
        self,
        action_id: str,
        status: str,
        notes: Optional[str] = None
    ) -> bool:
        """
        Update the status of an action recommendation
        """
        try:
            update_fields = ["status = :status", "updated_at = NOW()"]
            values = {"action_id": action_id, "status": status}

            if status == 'in_progress':
                update_fields.append("started_at = NOW()")
            elif status == 'completed':
                update_fields.append("completed_at = NOW()")

            if notes:
                update_fields.append("notes = :notes")
                values["notes"] = notes

            update_query = f"""
            UPDATE action_recommendations
            SET {', '.join(update_fields)}
            WHERE id = :action_id
            """

            result = await database.execute(update_query, values=values)

            if result > 0:
                logger.info(f"Updated action {action_id} status to {status}")
                return True
            else:
                logger.warning(f"Action {action_id} not found for status update")
                return False

        except Exception as e:
            logger.error(f"Error updating action status: {e}")
            raise

    async def get_actions_by_role(
        self,
        target_role: str,
        status: Optional[str] = None,
        facility_id: Optional[str] = None
    ) -> List[Dict]:
        """
        Get action recommendations assigned to a specific role
        """
        try:
            base_query = """
            SELECT
                ar.*,
                a.title as alert_title,
                a.severity as alert_severity,
                f.name as facility_name,
                u.name as assigned_to_name
            FROM action_recommendations ar
            LEFT JOIN alerts a ON ar.alert_id = a.id
            LEFT JOIN healthcare_facilities f ON a.facility_id = f.id
            LEFT JOIN users u ON ar.assigned_to = u.id
            WHERE ar.target_role = :target_role
            """

            values = {"target_role": target_role}
            conditions = []

            if status:
                conditions.append("ar.status = :status")
                values["status"] = status

            if facility_id:
                conditions.append("a.facility_id = :facility_id")
                values["facility_id"] = facility_id

            if conditions:
                base_query += " AND " + " AND ".join(conditions)

            base_query += " ORDER BY ar.priority, ar.created_at DESC"

            results = await database.fetch_all(base_query, values=values)

            return [
                {
                    'id': row['id'],
                    'alert_id': row['alert_id'],
                    'priority': row['priority'],
                    'action_type': row['action_type'],
                    'title': row['title'],
                    'description': row['description'],
                    'status': row['status'],
                    'sla_hours': row['sla_hours'],
                    'estimated_cost': float(row['estimated_cost']) if row['estimated_cost'] else 0,
                    'estimated_revenue_impact': float(row['estimated_revenue_impact']) if row['estimated_revenue_impact'] else 0,
                    'facility_name': row['facility_name'],
                    'assigned_to_name': row['assigned_to_name'],
                    'alert': {
                        'title': row['alert_title'],
                        'severity': row['alert_severity']
                    } if row['alert_title'] else None,
                    'created_at': row['created_at'].isoformat(),
                    'started_at': row['started_at'].isoformat() if row['started_at'] else None,
                    'completed_at': row['completed_at'].isoformat() if row['completed_at'] else None
                }
                for row in results
            ]

        except Exception as e:
            logger.error(f"Error getting actions by role {target_role}: {e}")
            raise

    async def get_action_performance_metrics(self, days: int = 30) -> Dict:
        """
        Get performance metrics for action recommendations
        """
        try:
            metrics_query = """
            SELECT
                target_role,
                COUNT(*) as total_actions,
                COUNT(CASE WHEN status = 'completed' THEN 1 END) as completed_actions,
                COUNT(CASE WHEN status = 'in_progress' THEN 1 END) as in_progress_actions,
                COUNT(CASE WHEN status = 'pending' THEN 1 END) as pending_actions,
                AVG(CASE
                    WHEN completed_at IS NOT NULL AND started_at IS NOT NULL
                    THEN EXTRACT(EPOCH FROM (completed_at - started_at))/3600
                END) as avg_completion_hours,
                SUM(CASE WHEN status = 'completed' THEN estimated_revenue_impact ELSE 0 END) as total_revenue_impact_realized
            FROM action_recommendations
            WHERE created_at >= :start_date
            GROUP BY target_role
            ORDER BY total_actions DESC
            """

            start_date = datetime.utcnow() - timedelta(days=days)
            results = await database.fetch_all(metrics_query, values={"start_date": start_date})

            return {
                'time_period_days': days,
                'by_role': [
                    {
                        'role': row['target_role'],
                        'total_actions': row['total_actions'],
                        'completed_actions': row['completed_actions'],
                        'in_progress_actions': row['in_progress_actions'],
                        'pending_actions': row['pending_actions'],
                        'completion_rate': round(row['completed_actions'] / row['total_actions'] * 100, 1) if row['total_actions'] > 0 else 0,
                        'avg_completion_hours': round(float(row['avg_completion_hours']), 1) if row['avg_completion_hours'] else None,
                        'total_revenue_impact_realized': float(row['total_revenue_impact_realized']) if row['total_revenue_impact_realized'] else 0
                    }
                    for row in results
                ],
                'overall': {
                    'total_actions': sum(row['total_actions'] for row in results),
                    'total_completed': sum(row['completed_actions'] for row in results),
                    'overall_completion_rate': round(
                        sum(row['completed_actions'] for row in results) /
                        sum(row['total_actions'] for row in results) * 100, 1
                    ) if sum(row['total_actions'] for row in results) > 0 else 0,
                    'total_revenue_impact': sum(float(row['total_revenue_impact_realized']) for row in results)
                },
                'calculated_at': datetime.utcnow().isoformat()
            }

        except Exception as e:
            logger.error(f"Error getting action performance metrics: {e}")
            raise