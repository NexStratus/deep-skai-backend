#!/usr/bin/env python3
"""
Deep SKAI Demo Setup Script
Initializes database with demo data and validates API functionality
"""

import asyncio
import sys
import subprocess
import os
from pathlib import Path
import httpx
from app.database import database, init_db

async def setup_database():
    """Setup database with demo data"""
    print("🔧 Setting up Deep SKAI demo database...")

    # Check if database files exist
    db_dir = Path("database")
    required_files = [
        "demo_master_seed.sql",
        "schema.sql",
        "enhanced_schema.sql",
        "revenue_tracking_schema.sql",
        "demo_scenario_seed.sql"
    ]

    missing_files = []
    for file in required_files:
        if not (db_dir / file).exists():
            missing_files.append(file)

    if missing_files:
        print(f"❌ Missing database files: {', '.join(missing_files)}")
        return False

    # Get database connection details
    db_url = os.getenv("DATABASE_URL", "postgresql://postgres:password@localhost:5432/nexusai_demo")

    print(f"📊 Connecting to database: {db_url}")

    try:
        # Test database connection
        await database.connect()
        print("✅ Database connection successful")

        # Check if demo data already exists
        result = await database.fetch_one("SELECT count(*) as cnt FROM inventory_items WHERE sku = 'SKUA'")
        if result and result['cnt'] > 0:
            print("ℹ️  Demo data already exists in database")
            choice = input("Do you want to reload demo data? (y/N): ").lower()
            if choice != 'y':
                return True

        # Run database setup via psql
        print("🔄 Loading demo data...")
        result = subprocess.run([
            "psql", db_url, "-f", "database/demo_master_seed.sql"
        ], capture_output=True, text=True)

        if result.returncode == 0:
            print("✅ Demo data loaded successfully")
            return True
        else:
            print(f"❌ Error loading demo data: {result.stderr}")
            return False

    except Exception as e:
        print(f"❌ Database setup failed: {e}")
        return False

    finally:
        await database.disconnect()

async def validate_api():
    """Validate API functionality"""
    print("\n🔍 Validating API endpoints...")

    base_url = "http://localhost:8000"
    endpoints_to_test = [
        "/",
        "/health",
        "/api/scenarios/distributor-feed/risk",
        "/api/items/SKUA",
        "/api/alerts",
        "/api/metrics/cover",
        "/api/facilities"
    ]

    async with httpx.AsyncClient() as client:
        for endpoint in endpoints_to_test:
            try:
                response = await client.get(f"{base_url}{endpoint}", timeout=10.0)
                if response.status_code == 200:
                    print(f"✅ {endpoint}")
                elif response.status_code == 404:
                    print(f"⚠️  {endpoint} (404 - may need demo data)")
                else:
                    print(f"❌ {endpoint} ({response.status_code})")
            except httpx.ConnectError:
                print(f"❌ {endpoint} (connection failed - is API running?)")
            except Exception as e:
                print(f"❌ {endpoint} (error: {e})")

def show_demo_info():
    """Show demo information and next steps"""
    print("\n🎯 Deep SKAI Demo Ready!")
    print("=" * 50)
    print("\n📋 Demo Scenario: UNC Health Distributor Feed")
    print("• SKUA (3L Sterile Irrigation NaCl) shortage crisis")
    print("• IFR monitoring with critical threshold at 0.37")
    print("• $68K revenue at risk from 8 urology procedures")
    print("• 4 role-specific action recommendations")
    print("• 72-hour crisis and recovery timeline")

    print("\n🚀 API Endpoints:")
    print("• Main Demo: GET /api/scenarios/distributor-feed/risk")
    print("• SKUA Status: GET /api/items/SKUA")
    print("• Active Alerts: GET /api/alerts")
    print("• Days of Cover: GET /api/metrics/cover")
    print("• API Docs: http://localhost:8000/docs")

    print("\n🔧 Next Steps:")
    print("1. Start the API server: python main.py")
    print("2. Run tests: pytest tests/ -v")
    print("3. Generate CSV files: python database/generate_demo_csvs.py")
    print("4. View API documentation: http://localhost:8000/docs")

    print("\n📊 Key Demo Data Points:")
    print("• UNC Chapel Hill: Primary facility")
    print("• SKUA IFR Crisis: 0.37 → 0.92 recovery")
    print("• Days of Cover: 2.5 → 4.2 days improvement")
    print("• Revenue Recovery: Track $68K preservation")

async def main():
    """Main setup function"""
    print("🏥 Deep SKAI Backend Demo Setup")
    print("=" * 40)

    # Check Python version
    if sys.version_info < (3, 8):
        print("❌ Python 3.8+ required")
        sys.exit(1)

    # Check if requirements are installed
    try:
        import fastapi
        import databases
        import psycopg2
        print("✅ Python dependencies available")
    except ImportError as e:
        print(f"❌ Missing dependency: {e}")
        print("Run: pip install -r requirements.txt")
        sys.exit(1)

    # Setup database
    db_success = await setup_database()
    if not db_success:
        print("\n❌ Database setup failed. Please check your PostgreSQL configuration.")
        sys.exit(1)

    # Test API if it's running
    print("\n🔍 Testing API endpoints (if server is running)...")
    await validate_api()

    # Show demo information
    show_demo_info()

    print("\n✅ Setup complete! Ready for demo.")

if __name__ == "__main__":
    asyncio.run(main())