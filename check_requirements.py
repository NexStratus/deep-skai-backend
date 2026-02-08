#!/usr/bin/env python3
"""
Check System Requirements for Deep SKAI Backend
Simple dependency and environment checker
"""

import subprocess
import sys
import os
from pathlib import Path

def check_python_packages():
    """Check if required Python packages are available"""
    print("🐍 Checking Python Dependencies...")

    required_packages = [
        'fastapi', 'uvicorn', 'pydantic', 'sqlalchemy',
        'psycopg2', 'databases', 'asyncpg'
    ]

    available = []
    missing = []

    for package in required_packages:
        try:
            __import__(package)
            available.append(package)
            print(f"   ✅ {package}")
        except ImportError:
            missing.append(package)
            print(f"   ❌ {package}")

    if missing:
        print(f"\n📦 Install missing packages:")
        print(f"pip3 install {' '.join(missing)}")
        print("or")
        print("pip3 install -r requirements.txt")
    else:
        print("✅ All Python dependencies available")

    return len(missing) == 0

def check_postgresql():
    """Check PostgreSQL availability"""
    print("\n🗄️  Checking PostgreSQL...")

    # Check if psql is available
    try:
        result = subprocess.run(["psql", "--version"], capture_output=True, text=True)
        if result.returncode == 0:
            print(f"   ✅ psql client: {result.stdout.strip()}")
        else:
            print("   ❌ psql client not found")
            return False
    except FileNotFoundError:
        print("   ❌ psql command not found")
        print("   📦 Install: sudo apt install postgresql-client")
        return False

    # Check if PostgreSQL server is running
    try:
        result = subprocess.run([
            "psql", "postgresql://postgres@localhost:5432/postgres", "-c", "SELECT version();"
        ], capture_output=True, text=True)

        if result.returncode == 0:
            print("   ✅ PostgreSQL server running")
            return True
        else:
            print("   ❌ PostgreSQL server not running")
            print("   🚀 Start with: sudo systemctl start postgresql")
            print("   or: sudo service postgresql start")
            return False
    except Exception:
        print("   ❌ Cannot connect to PostgreSQL")
        return False

def check_database():
    """Check if demo database exists"""
    print("\n🎯 Checking Demo Database...")

    try:
        result = subprocess.run([
            "psql", "postgresql://postgres@localhost:5432/nexusai_demo", "-c", "SELECT 1;"
        ], capture_output=True, text=True)

        if result.returncode == 0:
            print("   ✅ nexusai_demo database exists")

            # Check if demo data is loaded
            data_check = subprocess.run([
                "psql", "postgresql://postgres@localhost:5432/nexusai_demo",
                "-c", "SELECT count(*) FROM inventory_items WHERE sku = 'SKUA';"
            ], capture_output=True, text=True)

            if "1" in data_check.stdout:
                print("   ✅ Demo data (SKUA) loaded")
                return True
            else:
                print("   ⚠️  Database exists but demo data not loaded")
                print("   🔄 Load with: psql nexusai_demo -f database/demo_master_seed.sql")
                return False
        else:
            print("   ❌ nexusai_demo database not found")
            print("   🔧 Create with: createdb nexusai_demo")
            return False
    except Exception as e:
        print(f"   ❌ Database check failed: {e}")
        return False

def check_files():
    """Check if required files exist"""
    print("\n📁 Checking Required Files...")

    required_files = [
        "main.py",
        "requirements.txt",
        "database/demo_master_seed.sql",
        "database/schema.sql",
        "app/database.py"
    ]

    all_exist = True
    for file_path in required_files:
        if Path(file_path).exists():
            print(f"   ✅ {file_path}")
        else:
            print(f"   ❌ {file_path}")
            all_exist = False

    return all_exist

def show_next_steps(python_ok, postgres_ok, db_ok, files_ok):
    """Show what to do next based on checks"""
    print("\n" + "=" * 50)
    print("📋 Next Steps")
    print("=" * 50)

    if not files_ok:
        print("❌ Missing required files - check your installation")
        return

    if not python_ok:
        print("1. Install Python dependencies:")
        print("   pip3 install fastapi uvicorn pydantic sqlalchemy psycopg2-binary databases asyncpg")
        print("   or: pip3 install -r requirements.txt")
        print()

    if not postgres_ok:
        print("2. Install and start PostgreSQL:")
        print("   sudo apt update && sudo apt install postgresql postgresql-contrib")
        print("   sudo systemctl start postgresql")
        print("   sudo systemctl enable postgresql")
        print()

    if postgres_ok and not db_ok:
        print("3. Setup database:")
        print("   createdb nexusai_demo")
        print("   psql nexusai_demo -f database/demo_master_seed.sql")
        print()

    if python_ok and postgres_ok and db_ok:
        print("🎉 ALL REQUIREMENTS MET!")
        print("\n🚀 Start the API server:")
        print("   python3 main.py")
        print("\n🌐 Access the API:")
        print("   http://localhost:8000/docs")
        print("\n🔍 Test main endpoint:")
        print("   curl http://localhost:8000/api/scenarios/distributor-feed/risk")

def main():
    """Main requirements check"""
    print("🔍 Deep SKAI Backend Requirements Check")
    print("=" * 50)

    python_ok = check_python_packages()
    postgres_ok = check_postgresql()
    db_ok = check_database() if postgres_ok else False
    files_ok = check_files()

    show_next_steps(python_ok, postgres_ok, db_ok, files_ok)

if __name__ == "__main__":
    main()