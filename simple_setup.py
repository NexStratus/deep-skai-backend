#!/usr/bin/env python3
"""
Simple Deep SKAI Demo Setup Script
No external dependencies required
"""

import asyncio
import sys
import subprocess
import os
from pathlib import Path

async def setup_database():
    """Setup database with demo data using psql directly"""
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

    # Get database connection details from environment or use defaults
    db_host = os.getenv("DB_HOST", "localhost")
    db_port = os.getenv("DB_PORT", "5432")
    db_name = os.getenv("DB_NAME", "nexusai_demo")
    db_user = os.getenv("DB_USER", "postgres")

    # Construct database URL for psql
    db_url = f"postgresql://{db_user}@{db_host}:{db_port}/{db_name}"

    print(f"📊 Connecting to database: {db_host}:{db_port}/{db_name}")

    try:
        # Test if psql is available
        result = subprocess.run(["psql", "--version"], capture_output=True, text=True)
        if result.returncode != 0:
            print("❌ psql command not found. Please install PostgreSQL client.")
            return False

        print("✅ psql client available")

        # Test database connection
        test_result = subprocess.run([
            "psql", db_url, "-c", "SELECT 1;"
        ], capture_output=True, text=True)

        if test_result.returncode != 0:
            print(f"❌ Cannot connect to database: {test_result.stderr}")
            print("Make sure PostgreSQL is running and database exists")
            return False

        print("✅ Database connection successful")

        # Check if demo data already exists
        check_result = subprocess.run([
            "psql", db_url, "-c", "SELECT count(*) FROM inventory_items WHERE sku = 'SKUA';"
        ], capture_output=True, text=True)

        if check_result.returncode == 0 and "1" in check_result.stdout:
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

    except FileNotFoundError:
        print("❌ psql command not found. Please install PostgreSQL client.")
        return False
    except Exception as e:
        print(f"❌ Database setup failed: {e}")
        return False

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

    print("\n🚀 Start the API Server:")
    print("python3 main.py")
    print("# Then visit: http://localhost:8000/docs")

    print("\n🔍 Test Key Endpoints:")
    print("curl http://localhost:8000/health")
    print("curl http://localhost:8000/api/scenarios/distributor-feed/risk")
    print("curl http://localhost:8000/api/items/SKUA")
    print("curl http://localhost:8000/api/alerts")

    print("\n🔧 Validation Scripts:")
    print("python3 validate_system.py        # System validation")
    print("python3 performance_test.py       # Performance testing")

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

    print("✅ Python version compatible")

    # Setup database
    db_success = await setup_database()
    if not db_success:
        print("\n❌ Database setup failed.")
        print("\n🔧 Manual Setup Instructions:")
        print("1. Make sure PostgreSQL is running")
        print("2. Create database: createdb nexusai_demo")
        print("3. Load data: psql nexusai_demo -f database/demo_master_seed.sql")
        sys.exit(1)

    # Show demo information
    show_demo_info()

    print("\n✅ Setup complete! Ready for demo.")

if __name__ == "__main__":
    asyncio.run(main())