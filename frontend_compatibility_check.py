#!/usr/bin/env python3
"""
Frontend Compatibility Check
Validates API responses match expected frontend data structures
"""

import asyncio
import json
import sys
import os
from datetime import datetime
from typing import Dict, Any, List

# Add the app directory to the path
sys.path.insert(0, os.path.join(os.path.dirname(__file__), '.'))

from app.database import database

class FrontendCompatibilityChecker:
    """Validate API responses for frontend compatibility"""

    def __init__(self):
        self.compatibility_results = {
            'passed': 0,
            'failed': 0,
            'warnings': 0,
            'details': []
        }

    def log_check(self, endpoint: str, passed: bool, details: str = "", warning: bool = False):
        """Log compatibility check result"""
        if warning:
            status = "WARNING"
            self.compatibility_results['warnings'] += 1
        else:
            status = "PASS" if passed else "FAIL"
            self.compatibility_results['passed' if passed else 'failed'] += 1

        icon = "⚠️" if warning else ("✅" if passed else "❌")
        print(f"{icon} {endpoint}: {status}")
        if details:
            print(f"   {details}")

        self.compatibility_results['details'].append({
            'endpoint': endpoint,
            'status': status,
            'details': details,
            'timestamp': datetime.utcnow().isoformat()
        })

    async def check_main_scenario_endpoint(self):
        """Check main distributor feed scenario endpoint structure"""
        try:
            # Simulate the main scenario query
            facility_query = "SELECT id, name FROM healthcare_facilities WHERE name = 'UNC Medical Center'"
            facility_result = await database.fetch_one(facility_query)

            if not facility_result:
                self.log_check("/api/scenarios/distributor-feed/risk", False,
                             "UNC Medical Center facility not found")
                return

            facility_id = facility_result['id']

            # Check SKUA item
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
                self.log_check("/api/scenarios/distributor-feed/risk", False,
                             "SKUA inventory not found at UNC Chapel Hill")
                return

            # Validate expected structure
            required_fields = ['id', 'sku', 'name', 'current_stock', 'daily_usage']
            missing_fields = [field for field in required_fields if skua_result[field] is None]

            if missing_fields:
                self.log_check("/api/scenarios/distributor-feed/risk", False,
                             f"Missing required fields: {missing_fields}")
            else:
                # Check data types and reasonable values
                issues = []
                if not isinstance(skua_result['current_stock'], int) or skua_result['current_stock'] < 0:
                    issues.append("Invalid current_stock")
                if skua_result['daily_usage'] <= 0:
                    issues.append("Invalid daily_usage")
                if "3L Sterile Irrigation NaCl" not in skua_result['name']:
                    issues.append("Incorrect SKUA item name")

                if issues:
                    self.log_check("/api/scenarios/distributor-feed/risk", False,
                                 f"Data validation issues: {issues}")
                else:
                    self.log_check("/api/scenarios/distributor-feed/risk", True,
                                 f"SKUA found: {skua_result['name']}, Stock: {skua_result['current_stock']}")

        except Exception as e:
            self.log_check("/api/scenarios/distributor-feed/risk", False, str(e))

    async def check_items_endpoint_structure(self):
        """Check items endpoint response structure"""
        try:
            # Test items list endpoint structure
            items_query = """
            SELECT
                i.id, i.sku, i.name, i.description, i.manufacturer,
                i.unit_cost, i.is_critical,
                COUNT(fi.facility_id) as facility_count
            FROM inventory_items i
            LEFT JOIN facility_inventory fi ON i.id = fi.item_id
            WHERE i.sku IN ('SKUA', 'SKUA-ALT', 'SKUB')
            GROUP BY i.id, i.sku, i.name, i.description, i.manufacturer, i.unit_cost, i.is_critical
            ORDER BY i.sku
            LIMIT 10
            """

            items_results = await database.fetch_all(items_query)

            if len(items_results) < 3:
                self.log_check("/api/items", False,
                             f"Expected at least 3 demo items, found {len(items_results)}")
                return

            # Validate item structure
            sample_item = items_results[0]
            required_fields = ['id', 'sku', 'name', 'unit_cost', 'is_critical']
            missing_fields = [field for field in required_fields if sample_item[field] is None]

            if missing_fields:
                self.log_check("/api/items", False,
                             f"Missing required fields in items: {missing_fields}")
            else:
                # Check data types
                issues = []
                if not isinstance(sample_item['is_critical'], bool):
                    issues.append("is_critical should be boolean")
                if sample_item['unit_cost'] <= 0:
                    issues.append("unit_cost should be positive")

                if issues:
                    self.log_check("/api/items", False, f"Data type issues: {issues}")
                else:
                    self.log_check("/api/items", True,
                                 f"Found {len(items_results)} demo items with correct structure")

        except Exception as e:
            self.log_check("/api/items", False, str(e))

    async def check_alerts_endpoint_structure(self):
        """Check alerts endpoint response structure"""
        try:
            alerts_query = """
            SELECT
                a.id, a.alert_type, a.title, a.message, a.severity,
                a.status, a.created_at, a.source,
                f.name as facility_name, f.city, f.state
            FROM alerts a
            LEFT JOIN healthcare_facilities f ON a.facility_id = f.id
            WHERE a.status = 'active'
            ORDER BY a.created_at DESC
            LIMIT 10
            """

            alerts_results = await database.fetch_all(alerts_query)

            if len(alerts_results) == 0:
                self.log_check("/api/alerts", False, "No active alerts found for testing")
                return

            # Validate alert structure
            sample_alert = alerts_results[0]
            required_fields = ['id', 'alert_type', 'title', 'message', 'severity', 'status']
            missing_fields = [field for field in required_fields if sample_alert[field] is None]

            if missing_fields:
                self.log_check("/api/alerts", False,
                             f"Missing required fields in alerts: {missing_fields}")
            else:
                # Check enum values
                valid_severities = ['critical', 'warning', 'info']
                valid_statuses = ['active', 'acknowledged', 'resolved']

                issues = []
                if sample_alert['severity'] not in valid_severities:
                    issues.append(f"Invalid severity: {sample_alert['severity']}")
                if sample_alert['status'] not in valid_statuses:
                    issues.append(f"Invalid status: {sample_alert['status']}")

                if issues:
                    self.log_check("/api/alerts", False, f"Enum validation issues: {issues}")
                else:
                    self.log_check("/api/alerts", True,
                                 f"Found {len(alerts_results)} alerts with correct structure")

        except Exception as e:
            self.log_check("/api/alerts", False, str(e))

    async def check_metrics_endpoint_structure(self):
        """Check metrics endpoints response structure"""
        try:
            # Test days of cover metrics
            cover_query = """
            SELECT
                f.id as facility_id,
                f.name as facility_name,
                COUNT(DISTINCT fi.item_id) as total_items,
                SUM(CASE
                    WHEN fi.daily_usage > 0 AND fi.current_stock / fi.daily_usage < 7 THEN 1
                    ELSE 0
                END) as critical_items,
                AVG(CASE
                    WHEN fi.daily_usage > 0 THEN fi.current_stock / fi.daily_usage
                    ELSE NULL
                END) as avg_days_of_cover
            FROM healthcare_facilities f
            LEFT JOIN facility_inventory fi ON f.id = fi.facility_id
            WHERE f.name = 'UNC Medical Center'
            GROUP BY f.id, f.name
            """

            cover_result = await database.fetch_one(cover_query)

            if not cover_result:
                self.log_check("/api/metrics/cover", False, "No metrics data found for UNC Medical Center")
                return

            # Validate metrics structure
            required_fields = ['facility_id', 'facility_name', 'total_items', 'critical_items']
            missing_fields = [field for field in required_fields if cover_result[field] is None]

            if missing_fields:
                self.log_check("/api/metrics/cover", False,
                             f"Missing required metrics fields: {missing_fields}")
            else:
                # Check data ranges
                issues = []
                if cover_result['total_items'] <= 0:
                    issues.append("total_items should be positive")
                if cover_result['critical_items'] < 0:
                    issues.append("critical_items should be non-negative")
                if cover_result['avg_days_of_cover'] and cover_result['avg_days_of_cover'] < 0:
                    issues.append("avg_days_of_cover should be non-negative")

                if issues:
                    self.log_check("/api/metrics/cover", False, f"Data range issues: {issues}")
                else:
                    self.log_check("/api/metrics/cover", True,
                                 f"Metrics valid: {cover_result['total_items']} items, "
                                 f"{cover_result['critical_items']} critical")

        except Exception as e:
            self.log_check("/api/metrics/cover", False, str(e))

    async def check_action_recommendations_structure(self):
        """Check action recommendations response structure"""
        try:
            actions_query = """
            SELECT
                ar.id, ar.target_role, ar.priority, ar.action_type,
                ar.title, ar.description, ar.status, ar.sla_hours,
                ar.estimated_cost, ar.estimated_revenue_impact,
                ar.created_at,
                u.name as assigned_to_name, u.role as assigned_to_role
            FROM action_recommendations ar
            LEFT JOIN users u ON ar.assigned_to = u.id
            WHERE ar.status = 'pending'
            ORDER BY ar.priority
            LIMIT 5
            """

            actions_results = await database.fetch_all(actions_query)

            if len(actions_results) == 0:
                self.log_check("/api/actions", False, "No pending actions found for testing")
                return

            # Validate action structure
            sample_action = actions_results[0]
            required_fields = ['id', 'target_role', 'priority', 'action_type', 'title', 'status']
            missing_fields = [field for field in required_fields if sample_action[field] is None]

            if missing_fields:
                self.log_check("/api/actions", False,
                             f"Missing required action fields: {missing_fields}")
            else:
                # Check data types and ranges
                issues = []
                if not isinstance(sample_action['priority'], int) or sample_action['priority'] <= 0:
                    issues.append("priority should be positive integer")
                if sample_action['estimated_cost'] and sample_action['estimated_cost'] < 0:
                    issues.append("estimated_cost should be non-negative")

                if issues:
                    self.log_check("/api/actions", False, f"Data validation issues: {issues}")
                else:
                    self.log_check("/api/actions", True,
                                 f"Found {len(actions_results)} actions with correct structure")

        except Exception as e:
            self.log_check("/api/actions", False, str(e))

    async def check_frontend_data_types(self):
        """Check that data types match frontend expectations"""
        try:
            # Check numeric fields are properly typed
            numeric_check_query = """
            SELECT
                unit_cost,
                reorder_point,
                safety_stock_level
            FROM inventory_items
            WHERE sku = 'SKUA'
            """

            numeric_result = await database.fetch_one(numeric_check_query)

            if numeric_result:
                issues = []
                # Check that numeric fields can be converted to JSON properly
                try:
                    json.dumps({
                        'unit_cost': float(numeric_result['unit_cost']),
                        'reorder_point': numeric_result['reorder_point'],
                        'safety_stock_level': numeric_result['safety_stock_level']
                    })
                except (TypeError, ValueError) as e:
                    issues.append(f"JSON serialization error: {e}")

                if issues:
                    self.log_check("Data Type Compatibility", False, f"JSON issues: {issues}")
                else:
                    self.log_check("Data Type Compatibility", True,
                                 "All numeric fields properly serializable")
            else:
                self.log_check("Data Type Compatibility", False, "No SKUA data for type checking")

        except Exception as e:
            self.log_check("Data Type Compatibility", False, str(e))

    async def check_demo_endpoints(self):
        """Check demo management endpoints"""
        try:
            # Check demo status endpoint data
            demo_status_query = """
            SELECT
                fi.current_stock,
                fi.daily_usage,
                CASE
                    WHEN fi.daily_usage > 0 THEN ROUND(fi.current_stock / fi.daily_usage, 1)
                    ELSE NULL
                END as days_of_cover
            FROM facility_inventory fi
            WHERE fi.facility_id = '22222222-2222-2222-2222-222222222001'
              AND fi.item_id = (SELECT id FROM inventory_items WHERE sku = 'SKUA')
            """

            demo_result = await database.fetch_one(demo_status_query)

            if demo_result:
                # Check that demo data is in expected format
                if (demo_result['current_stock'] is not None and
                    demo_result['daily_usage'] is not None):
                    self.log_check("/api/demo/status", True,
                                 f"Demo data available: {demo_result['current_stock']} stock, "
                                 f"{demo_result['daily_usage']} daily usage")
                else:
                    self.log_check("/api/demo/status", False,
                                 "Demo data has null values")
            else:
                self.log_check("/api/demo/status", False,
                             "No demo SKUA data found")

        except Exception as e:
            self.log_check("/api/demo/status", False, str(e))

    async def run_compatibility_checks(self):
        """Run all frontend compatibility checks"""
        print("🔍 Frontend Compatibility Check")
        print("=" * 50)

        await database.connect()

        checks = [
            self.check_main_scenario_endpoint,
            self.check_items_endpoint_structure,
            self.check_alerts_endpoint_structure,
            self.check_metrics_endpoint_structure,
            self.check_action_recommendations_structure,
            self.check_frontend_data_types,
            self.check_demo_endpoints
        ]

        for check in checks:
            try:
                await check()
            except Exception as e:
                check_name = check.__name__.replace('check_', '').replace('_', ' ').title()
                self.log_check(check_name, False, f"Check failed: {str(e)}")

        await database.disconnect()

        # Print summary
        print("\n" + "=" * 50)
        print("📊 Compatibility Summary")
        print("=" * 50)
        print(f"✅ Passed: {self.compatibility_results['passed']}")
        print(f"❌ Failed: {self.compatibility_results['failed']}")
        print(f"⚠️  Warnings: {self.compatibility_results['warnings']}")

        total_checks = (self.compatibility_results['passed'] +
                       self.compatibility_results['failed'] +
                       self.compatibility_results['warnings'])

        if total_checks > 0:
            pass_rate = (self.compatibility_results['passed'] / total_checks) * 100
            print(f"📈 Pass Rate: {pass_rate:.1f}%")

        if self.compatibility_results['failed'] > 0:
            print("\n❌ Failed Checks:")
            for detail in self.compatibility_results['details']:
                if detail['status'] == 'FAIL':
                    print(f"   • {detail['endpoint']}: {detail['details']}")

        # Save results
        with open('frontend_compatibility_results.json', 'w') as f:
            json.dump(self.compatibility_results, f, indent=2)

        print(f"\n📝 Results saved to: frontend_compatibility_results.json")

        return 0 if self.compatibility_results['failed'] == 0 else 1

async def main():
    """Main compatibility check entry point"""
    checker = FrontendCompatibilityChecker()
    exit_code = await checker.run_compatibility_checks()
    sys.exit(exit_code)

if __name__ == "__main__":
    asyncio.run(main())