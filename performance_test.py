#!/usr/bin/env python3
"""
Performance and Load Testing for Deep SKAI Backend
"""

import asyncio
import time
import statistics
import json
from datetime import datetime
from concurrent.futures import ThreadPoolExecutor
import sys
import os

# Add the app directory to the path
sys.path.insert(0, os.path.join(os.path.dirname(__file__), '.'))

from app.database import database

class PerformanceTest:
    """Performance testing suite"""

    def __init__(self):
        self.results = {
            'tests': [],
            'summary': {},
            'timestamp': datetime.utcnow().isoformat()
        }

    async def time_query(self, query: str, params: dict = None, iterations: int = 10):
        """Time a database query with multiple iterations"""
        times = []

        for i in range(iterations):
            start_time = time.time()
            try:
                if params:
                    result = await database.fetch_all(query, values=params)
                else:
                    result = await database.fetch_all(query)
                end_time = time.time()
                times.append(end_time - start_time)
            except Exception as e:
                print(f"Query failed on iteration {i}: {e}")
                return None

        return {
            'min_time': min(times),
            'max_time': max(times),
            'avg_time': statistics.mean(times),
            'median_time': statistics.median(times),
            'std_dev': statistics.stdev(times) if len(times) > 1 else 0,
            'iterations': iterations,
            'total_records': len(result) if 'result' in locals() else 0
        }

    async def test_main_scenario_endpoint(self):
        """Performance test for main scenario endpoint query"""
        print("🔥 Testing main scenario endpoint performance...")

        # Simulate the main distributor-feed/risk endpoint query
        main_query = """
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
          AND fi.facility_id = '22222222-2222-2222-2222-222222222001'
        """

        result = await self.time_query(main_query, iterations=20)
        if result:
            self.results['tests'].append({
                'test_name': 'Main Scenario Query',
                'performance': result,
                'acceptable': result['avg_time'] < 0.1  # Should be under 100ms
            })

            print(f"   Average time: {result['avg_time']:.3f}s")
            print(f"   Max time: {result['max_time']:.3f}s")
            print(f"   Records: {result['total_records']}")

    async def test_complex_dashboard_query(self):
        """Test complex multi-table query performance"""
        print("🔥 Testing complex dashboard query...")

        complex_query = """
        SELECT
            f.name as facility_name,
            COUNT(DISTINCT fi.item_id) as total_items,
            COUNT(DISTINCT CASE WHEN i.is_critical THEN fi.item_id END) as critical_items,
            COUNT(DISTINCT a.id) as active_alerts,
            AVG(CASE WHEN fi.daily_usage > 0 THEN fi.current_stock / fi.daily_usage ELSE NULL END) as avg_days_cover,
            SUM(CASE WHEN fi.daily_usage > 0 AND fi.current_stock / fi.daily_usage < 7 THEN 1 ELSE 0 END) as low_stock_items
        FROM healthcare_facilities f
        LEFT JOIN facility_inventory fi ON f.id = fi.facility_id
        LEFT JOIN inventory_items i ON fi.item_id = i.id
        LEFT JOIN alerts a ON f.id = a.facility_id AND a.status = 'active'
        GROUP BY f.id, f.name
        ORDER BY f.name
        """

        result = await self.time_query(complex_query, iterations=15)
        if result:
            self.results['tests'].append({
                'test_name': 'Complex Dashboard Query',
                'performance': result,
                'acceptable': result['avg_time'] < 0.5  # Should be under 500ms
            })

            print(f"   Average time: {result['avg_time']:.3f}s")
            print(f"   Records: {result['total_records']}")

    async def test_ifr_calculation_performance(self):
        """Test IFR calculation query performance"""
        print("🔥 Testing IFR calculation query...")

        ifr_query = """
        SELECT
            ic.*,
            i.sku, i.name as item_name,
            f.name as facility_name
        FROM ifr_calculations ic
        JOIN inventory_items i ON ic.item_id = i.id
        JOIN healthcare_facilities f ON ic.facility_id = f.id
        WHERE ic.calculated_at >= NOW() - INTERVAL '24 hours'
        ORDER BY ic.calculated_at DESC
        """

        result = await self.time_query(ifr_query, iterations=15)
        if result:
            self.results['tests'].append({
                'test_name': 'IFR Calculation Query',
                'performance': result,
                'acceptable': result['avg_time'] < 0.2  # Should be under 200ms
            })

            print(f"   Average time: {result['avg_time']:.3f}s")
            print(f"   Records: {result['total_records']}")

    async def test_concurrent_load(self):
        """Test concurrent query performance"""
        print("🔥 Testing concurrent load (10 simultaneous queries)...")

        simple_query = """
        SELECT COUNT(*) as item_count FROM inventory_items WHERE is_critical = true
        """

        # Run 10 concurrent queries
        start_time = time.time()
        tasks = []
        for i in range(10):
            task = asyncio.create_task(database.fetch_one(simple_query))
            tasks.append(task)

        results = await asyncio.gather(*tasks)
        total_time = time.time() - start_time

        success_count = sum(1 for r in results if r is not None)

        self.results['tests'].append({
            'test_name': 'Concurrent Load Test',
            'performance': {
                'total_time': total_time,
                'successful_queries': success_count,
                'failed_queries': 10 - success_count,
                'avg_time_per_query': total_time / 10
            },
            'acceptable': total_time < 2.0 and success_count == 10
        })

        print(f"   Total time: {total_time:.3f}s")
        print(f"   Successful: {success_count}/10")
        print(f"   Avg per query: {total_time/10:.3f}s")

    async def test_large_result_set(self):
        """Test performance with larger result sets"""
        print("🔥 Testing large result set query...")

        # Query that might return many records
        large_query = """
        SELECT
            fi.*,
            i.sku, i.name,
            f.name as facility_name
        FROM facility_inventory fi
        JOIN inventory_items i ON fi.item_id = i.id
        JOIN healthcare_facilities f ON fi.facility_id = f.id
        ORDER BY f.name, i.sku
        """

        result = await self.time_query(large_query, iterations=5)
        if result:
            self.results['tests'].append({
                'test_name': 'Large Result Set',
                'performance': result,
                'acceptable': result['avg_time'] < 1.0  # Should be under 1 second
            })

            print(f"   Average time: {result['avg_time']:.3f}s")
            print(f"   Records returned: {result['total_records']}")

    async def test_edge_case_performance(self):
        """Test performance with edge case data"""
        print("🔥 Testing edge case scenarios...")

        # Test with zero values
        edge_query = """
        SELECT
            COUNT(*) as total,
            COUNT(CASE WHEN daily_usage = 0 THEN 1 END) as zero_usage,
            COUNT(CASE WHEN current_stock = 0 THEN 1 END) as zero_stock,
            AVG(CASE WHEN daily_usage > 0 THEN current_stock / daily_usage ELSE NULL END) as avg_days_cover
        FROM facility_inventory
        """

        result = await self.time_query(edge_query, iterations=10)
        if result:
            self.results['tests'].append({
                'test_name': 'Edge Case Data Query',
                'performance': result,
                'acceptable': result['avg_time'] < 0.1
            })

            print(f"   Average time: {result['avg_time']:.3f}s")

    async def run_performance_tests(self):
        """Run all performance tests"""
        print("⚡ Deep SKAI Performance Testing")
        print("=" * 50)

        try:
            await database.connect()

            tests = [
                self.test_main_scenario_endpoint,
                self.test_complex_dashboard_query,
                self.test_ifr_calculation_performance,
                self.test_concurrent_load,
                self.test_large_result_set,
                self.test_edge_case_performance
            ]

            for test in tests:
                try:
                    await test()
                    print()
                except Exception as e:
                    print(f"   ❌ Test failed: {e}")

            await database.disconnect()

            # Calculate summary
            total_tests = len(self.results['tests'])
            passed_tests = sum(1 for t in self.results['tests'] if t.get('acceptable', False))

            self.results['summary'] = {
                'total_tests': total_tests,
                'passed_tests': passed_tests,
                'failed_tests': total_tests - passed_tests,
                'pass_rate': (passed_tests / total_tests * 100) if total_tests > 0 else 0
            }

            print("=" * 50)
            print("📊 Performance Test Summary")
            print("=" * 50)
            print(f"✅ Passed: {passed_tests}/{total_tests}")
            print(f"📈 Pass Rate: {self.results['summary']['pass_rate']:.1f}%")

            if self.results['summary']['failed_tests'] > 0:
                print("\n⚠️  Performance Issues Found:")
                for test in self.results['tests']:
                    if not test.get('acceptable', True):
                        print(f"   • {test['test_name']}")

            # Save results
            with open('performance_results.json', 'w') as f:
                json.dump(self.results, f, indent=2)

            print(f"\n📝 Results saved to: performance_results.json")

            return 0 if self.results['summary']['failed_tests'] == 0 else 1

        except Exception as e:
            print(f"❌ Performance testing failed: {e}")
            return 1

async def main():
    """Main performance test entry point"""
    tester = PerformanceTest()
    exit_code = await tester.run_performance_tests()
    sys.exit(exit_code)

if __name__ == "__main__":
    asyncio.run(main())