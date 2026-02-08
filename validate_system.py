#!/usr/bin/env python3
"""
Deep SKAI System Validation Script
Comprehensive testing without external dependencies
"""

import asyncio
import json
import time
from datetime import datetime, timedelta
from decimal import Decimal
import sys
import os

# Add the app directory to the path
sys.path.insert(0, os.path.join(os.path.dirname(__file__), '.'))

from app.database import database
from app.services.ifr_engine import IFREngine
from app.services.revenue_service import RevenueService
from app.services.action_engine import ActionEngine
from app.models.schemas import RiskLevel

class SystemValidator:
    """Comprehensive system validation"""

    def __init__(self):
        self.ifr_engine = IFREngine()
        self.revenue_service = RevenueService()
        self.action_engine = ActionEngine()
        self.test_results = {
            'passed': 0,
            'failed': 0,
            'skipped': 0,
            'details': []
        }

    def log_test(self, test_name: str, passed: bool, details: str = ""):
        """Log test result"""
        status = "PASS" if passed else "FAIL"
        print(f"{'✅' if passed else '❌'} {test_name}: {status}")
        if details:
            print(f"   {details}")

        self.test_results['passed' if passed else 'failed'] += 1
        self.test_results['details'].append({
            'test': test_name,
            'status': status,
            'details': details,
            'timestamp': datetime.utcnow().isoformat()
        })

    async def validate_database_connection(self):
        """Test 1: Database connectivity and demo data"""
        try:
            await database.connect()

            # Check demo data exists
            skua_result = await database.fetch_one(
                "SELECT id, name FROM inventory_items WHERE sku = 'SKUA'"
            )

            if skua_result and "3L Sterile Irrigation NaCl" in skua_result['name']:
                self.log_test("Database Connection & Demo Data", True,
                            f"SKUA found: {skua_result['name']}")
            else:
                self.log_test("Database Connection & Demo Data", False,
                            "SKUA demo data not found or incorrect")

        except Exception as e:
            self.log_test("Database Connection & Demo Data", False, str(e))

    async def validate_ifr_calculations(self):
        """Test 2: IFR calculation engine"""

        # Test basic ATP calculation
        atp = self.ifr_engine.calculate_atp(30, 10, 20, Decimal('0.5'))
        expected_atp = 30  # max(30-10, 0) + (0.5 * 20) = 20 + 10
        self.log_test("IFR ATP Calculation", atp == expected_atp,
                     f"ATP: {atp}, Expected: {expected_atp}")

        # Test IFR calculation
        ifr = self.ifr_engine.calculate_ifr(15, 50)
        expected_ifr = Decimal('0.3')
        self.log_test("IFR Ratio Calculation", ifr == expected_ifr,
                     f"IFR: {ifr}, Expected: {expected_ifr}")

        # Test risk level determination
        risk_critical = self.ifr_engine.determine_risk_level(Decimal('0.3'))
        risk_warning = self.ifr_engine.determine_risk_level(Decimal('0.6'))
        risk_normal = self.ifr_engine.determine_risk_level(Decimal('0.8'))

        risk_tests_pass = (
            risk_critical == RiskLevel.CRITICAL and
            risk_warning == RiskLevel.WARNING and
            risk_normal == RiskLevel.NORMAL
        )
        self.log_test("IFR Risk Level Thresholds", risk_tests_pass,
                     f"Critical: {risk_critical}, Warning: {risk_warning}, Normal: {risk_normal}")

    async def validate_demo_scenario(self):
        """Test 3: SKUA crisis scenario validation"""
        try:
            # Get SKUA crisis timeline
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
                END as ifr
            FROM branch_snapshots
            WHERE item_id = (SELECT id FROM inventory_items WHERE sku = 'SKUA')
              AND snapshot_date BETWEEN '2024-03-20T07:30:00Z' AND '2024-03-21T12:00:00Z'
            ORDER BY snapshot_date
            """

            timeline_results = await database.fetch_all(timeline_query)

            if len(timeline_results) > 0:
                # Find crisis point (lowest IFR)
                crisis_point = min(timeline_results, key=lambda x: x['ifr'] if x['ifr'] else 999)

                # Find recovery point (highest IFR after crisis)
                recovery_point = max(timeline_results, key=lambda x: x['ifr'] if x['ifr'] else 0)

                crisis_ifr = float(crisis_point['ifr']) if crisis_point['ifr'] else 0
                recovery_ifr = float(recovery_point['ifr']) if recovery_point['ifr'] else 0

                # Validate crisis scenario
                crisis_valid = crisis_ifr < 0.4  # Should be critical
                recovery_valid = recovery_ifr > 0.7  # Should recover to normal
                timeline_valid = len(timeline_results) >= 5  # Should have multiple points

                scenario_valid = crisis_valid and recovery_valid and timeline_valid

                self.log_test("SKUA Crisis Scenario", scenario_valid,
                            f"Crisis IFR: {crisis_ifr:.2f}, Recovery IFR: {recovery_ifr:.2f}, Timeline points: {len(timeline_results)}")
            else:
                self.log_test("SKUA Crisis Scenario", False, "No timeline data found")

        except Exception as e:
            self.log_test("SKUA Crisis Scenario", False, str(e))

    async def validate_revenue_tracking(self):
        """Test 4: Revenue impact tracking"""
        try:
            # Check revenue impact events
            revenue_query = """
            SELECT
                rie.*,
                pt.name as procedure_name
            FROM revenue_impact_events rie
            JOIN procedure_types pt ON rie.procedure_type_id = pt.id
            WHERE rie.resolution_status = 'at_risk'
            """

            revenue_results = await database.fetch_all(revenue_query)

            if revenue_results:
                total_at_risk = sum(float(r['total_revenue_at_risk']) for r in revenue_results)
                procedures_at_risk = sum(r['procedures_at_risk'] for r in revenue_results)

                # Expected demo values: $68K at risk, 8 procedures
                revenue_valid = 50000 <= total_at_risk <= 100000  # Around $68K
                procedures_valid = procedures_at_risk >= 5  # At least 5 procedures

                self.log_test("Revenue Impact Tracking", revenue_valid and procedures_valid,
                            f"Revenue at risk: ${total_at_risk:,.0f}, Procedures: {procedures_at_risk}")
            else:
                self.log_test("Revenue Impact Tracking", False, "No revenue impact events found")

        except Exception as e:
            self.log_test("Revenue Impact Tracking", False, str(e))

    async def validate_alerts_system(self):
        """Test 5: Alert generation and management"""
        try:
            # Check for active critical alerts
            alerts_query = """
            SELECT
                id, alert_type, title, severity, status, created_at
            FROM alerts
            WHERE status = 'active'
              AND severity = 'critical'
              AND alert_type = 'immediate_fill_ratio'
            """

            alerts_results = await database.fetch_all(alerts_query)

            if alerts_results:
                # Check if SKUA alert exists
                skua_alert = any('SKUA' in alert['title'] for alert in alerts_results)

                self.log_test("Critical Alerts Generation", skua_alert,
                            f"Found {len(alerts_results)} critical alerts, SKUA alert: {skua_alert}")
            else:
                self.log_test("Critical Alerts Generation", False, "No critical alerts found")

        except Exception as e:
            self.log_test("Critical Alerts Generation", False, str(e))

    async def validate_action_recommendations(self):
        """Test 6: Action recommendation system"""
        try:
            # Check action recommendations
            actions_query = """
            SELECT
                ar.*,
                a.title as alert_title
            FROM action_recommendations ar
            LEFT JOIN alerts a ON ar.alert_id = a.id
            WHERE ar.status = 'pending'
            ORDER BY ar.priority
            """

            actions_results = await database.fetch_all(actions_query)

            if actions_results:
                # Check role coverage
                roles_covered = set(action['target_role'] for action in actions_results)
                expected_roles = {'ReceivingLead', 'PharmacyPurchasingLead', 'PeriopSupplyManager'}
                role_coverage = len(roles_covered.intersection(expected_roles)) >= 2

                # Check priority ordering
                priorities = [action['priority'] for action in actions_results]
                priority_ordered = priorities == sorted(priorities)

                self.log_test("Action Recommendations", role_coverage and priority_ordered,
                            f"Actions: {len(actions_results)}, Roles: {len(roles_covered)}, Ordered: {priority_ordered}")
            else:
                self.log_test("Action Recommendations", False, "No action recommendations found")

        except Exception as e:
            self.log_test("Action Recommendations", False, str(e))

    async def validate_edge_cases(self):
        """Test 7: Edge case handling"""

        # Test zero demand
        ifr_zero_demand = self.ifr_engine.calculate_ifr(30, 0)
        self.log_test("Edge Case: Zero Demand", ifr_zero_demand is None,
                     f"IFR with zero demand: {ifr_zero_demand}")

        # Test negative available (committed > on_hand)
        atp_negative = self.ifr_engine.calculate_atp(10, 15, 20, Decimal('0.5'))
        expected_atp_negative = 10  # max(10-15, 0) + (0.5 * 20) = 0 + 10
        self.log_test("Edge Case: Negative Available", atp_negative == expected_atp_negative,
                     f"ATP with over-commitment: {atp_negative}")

        # Test large allocation factor
        atp_large_alloc = self.ifr_engine.calculate_atp(100, 50, 1000, Decimal('2.0'))
        expected_large = 2050  # max(100-50, 0) + (2.0 * 1000) = 50 + 2000
        self.log_test("Edge Case: Large Allocation Factor", atp_large_alloc == expected_large,
                     f"ATP with 2x allocation: {atp_large_alloc}")

    async def validate_data_consistency(self):
        """Test 8: Data consistency checks"""
        try:
            # Check facility inventory consistency
            consistency_query = """
            SELECT
                COUNT(*) as total_items,
                COUNT(CASE WHEN current_stock < 0 THEN 1 END) as negative_stock,
                COUNT(CASE WHEN daily_usage < 0 THEN 1 END) as negative_usage,
                COUNT(CASE WHEN par_level <= 0 THEN 1 END) as invalid_par
            FROM facility_inventory
            """

            consistency_result = await database.fetch_one(consistency_query)

            if consistency_result:
                has_issues = (
                    consistency_result['negative_stock'] > 0 or
                    consistency_result['negative_usage'] > 0 or
                    consistency_result['invalid_par'] > 0
                )

                self.log_test("Data Consistency", not has_issues,
                            f"Issues found - Negative stock: {consistency_result['negative_stock']}, "
                            f"Negative usage: {consistency_result['negative_usage']}, "
                            f"Invalid par: {consistency_result['invalid_par']}")
            else:
                self.log_test("Data Consistency", False, "Could not check consistency")

        except Exception as e:
            self.log_test("Data Consistency", False, str(e))

    async def performance_smoke_test(self):
        """Test 9: Basic performance validation"""
        try:
            # Time a complex query
            start_time = time.time()

            perf_query = """
            SELECT
                f.name as facility_name,
                COUNT(DISTINCT fi.item_id) as item_count,
                AVG(CASE WHEN fi.daily_usage > 0 THEN fi.current_stock / fi.daily_usage ELSE NULL END) as avg_days_cover,
                COUNT(DISTINCT a.id) as alert_count
            FROM healthcare_facilities f
            LEFT JOIN facility_inventory fi ON f.id = fi.facility_id
            LEFT JOIN alerts a ON f.id = a.facility_id AND a.status = 'active'
            GROUP BY f.id, f.name
            ORDER BY f.name
            """

            results = await database.fetch_all(perf_query)
            query_time = time.time() - start_time

            # Should complete in under 1 second for demo data
            performance_ok = query_time < 1.0 and len(results) > 0

            self.log_test("Performance Smoke Test", performance_ok,
                         f"Query time: {query_time:.3f}s, Facilities: {len(results)}")

        except Exception as e:
            self.log_test("Performance Smoke Test", False, str(e))

    async def run_all_validations(self):
        """Run complete validation suite"""
        print("🔍 Deep SKAI System Validation")
        print("=" * 50)

        validations = [
            self.validate_database_connection,
            self.validate_ifr_calculations,
            self.validate_demo_scenario,
            self.validate_revenue_tracking,
            self.validate_alerts_system,
            self.validate_action_recommendations,
            self.validate_edge_cases,
            self.validate_data_consistency,
            self.performance_smoke_test
        ]

        for validation in validations:
            try:
                await validation()
            except Exception as e:
                test_name = validation.__name__.replace('validate_', '').replace('_', ' ').title()
                self.log_test(test_name, False, f"Validation failed: {str(e)}")

        await database.disconnect()

        # Print summary
        print("\n" + "=" * 50)
        print("📊 Validation Summary")
        print("=" * 50)
        print(f"✅ Passed: {self.test_results['passed']}")
        print(f"❌ Failed: {self.test_results['failed']}")
        print(f"⏭️  Skipped: {self.test_results['skipped']}")

        total_tests = self.test_results['passed'] + self.test_results['failed']
        if total_tests > 0:
            success_rate = (self.test_results['passed'] / total_tests) * 100
            print(f"📈 Success Rate: {success_rate:.1f}%")

        if self.test_results['failed'] > 0:
            print("\n❌ Failed Tests:")
            for detail in self.test_results['details']:
                if detail['status'] == 'FAIL':
                    print(f"   • {detail['test']}: {detail['details']}")

        # Save results
        with open('validation_results.json', 'w') as f:
            json.dump(self.test_results, f, indent=2)

        print(f"\n📝 Detailed results saved to: validation_results.json")

        # Return exit code
        return 0 if self.test_results['failed'] == 0 else 1

async def main():
    """Main validation entry point"""
    validator = SystemValidator()
    exit_code = await validator.run_all_validations()
    sys.exit(exit_code)

if __name__ == "__main__":
    asyncio.run(main())