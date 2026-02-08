#!/usr/bin/env python3
"""
Quick Start Script for Deep SKAI Backend
Simplified setup with dependency checking and clear instructions
"""

import subprocess
import sys
import os
from pathlib import Path

def run_command(cmd, description, check=True):
    """Run a command with clear output"""
    print(f"🔄 {description}...")
    try:
        result = subprocess.run(cmd, shell=True, capture_output=True, text=True, check=check)
        if result.returncode == 0:
            print(f"   ✅ {description} completed")
            return True
        else:
            print(f"   ❌ {description} failed: {result.stderr}")
            return False
    except subprocess.CalledProcessError as e:
        print(f"   ❌ {description} failed: {e}")
        return False

def check_prerequisites():
    """Check system prerequisites"""
    print("🔍 Checking Prerequisites")
    print("=" * 30)

    # Check Python 3
    if not run_command("python3 --version", "Checking Python 3"):
        print("📦 Install Python 3: sudo apt install python3 python3-pip python3-venv")
        return False

    # Check PostgreSQL
    if not run_command("psql --version", "Checking PostgreSQL client", check=False):
        print("📦 Install PostgreSQL: sudo apt install postgresql postgresql-contrib")
        return False

    return True

def setup_environment():
    """Setup Python virtual environment"""
    print("\n📦 Setting Up Environment")
    print("=" * 30)

    # Run setup_venv.sh if it exists
    if Path("setup_venv.sh").exists():
        print("🔄 Running virtual environment setup...")
        if run_command("./setup_venv.sh", "Virtual environment setup"):
            return True

    # Fallback to manual venv setup
    if not Path("venv").exists():
        if not run_command("python3 -m venv venv", "Creating virtual environment"):
            return False

    # Activate and install dependencies
    activate_cmd = "source venv/bin/activate"

    if not run_command(f"{activate_cmd} && pip install --upgrade pip", "Upgrading pip"):
        return False

    if Path("requirements.txt").exists():
        if not run_command(f"{activate_cmd} && pip install -r requirements.txt", "Installing requirements"):
            return False
    else:
        deps = "fastapi uvicorn pydantic pydantic-settings sqlalchemy psycopg2-binary databases asyncpg pytest pytest-asyncio httpx python-multipart python-jose passlib"
        if not run_command(f"{activate_cmd} && pip install {deps}", "Installing dependencies"):
            return False

    return True

def start_postgresql():
    """Start PostgreSQL if not running"""
    print("\n🗄️  Starting PostgreSQL")
    print("=" * 25)

    # Check if already running
    if run_command("pg_isready -h localhost -p 5432", "Checking PostgreSQL status", check=False):
        print("   ✅ PostgreSQL already running")
        return True

    # Try to start PostgreSQL
    if run_command("sudo systemctl start postgresql", "Starting PostgreSQL service", check=False):
        return True
    elif run_command("sudo service postgresql start", "Starting PostgreSQL service (alternative)", check=False):
        return True
    else:
        print("   ❌ Could not start PostgreSQL automatically")
        print("   📋 Manual steps:")
        print("   1. sudo systemctl start postgresql")
        print("   2. sudo systemctl enable postgresql")
        return False

def setup_database():
    """Setup demo database"""
    print("\n🎯 Setting Up Database")
    print("=" * 25)

    # Check if database exists
    if run_command('psql -h localhost -U postgres -lqt | grep -q nexusai_demo', "Checking database", check=False):
        print("   ✅ Database exists")
    else:
        if not run_command("createdb -h localhost -U postgres nexusai_demo", "Creating database"):
            return False

    # Load demo data if needed
    demo_check = 'psql -h localhost -U postgres -d nexusai_demo -tAc "SELECT count(*) FROM inventory_items WHERE sku = \'SKUA\';" 2>/dev/null || echo "0"'
    result = subprocess.run(demo_check, shell=True, capture_output=True, text=True)

    if result.stdout.strip() == "0":
        if Path("database/demo_master_seed.sql").exists():
            if not run_command("psql -h localhost -U postgres -d nexusai_demo -f database/demo_master_seed.sql", "Loading demo data"):
                return False
        else:
            print("   ❌ Demo data file not found")
            return False
    else:
        print("   ✅ Demo data already loaded")

    return True

def show_startup_info():
    """Show how to start the application"""
    print("\n🚀 Ready to Start!")
    print("=" * 20)
    print()
    print("💡 Start the API server:")
    print("   source venv/bin/activate")
    print("   python3 main.py")
    print()
    print("🌐 Access points:")
    print("   • API Docs: http://localhost:8000/docs")
    print("   • Health: http://localhost:8000/health")
    print("   • Demo: http://localhost:8000/api/scenarios/distributor-feed/risk")
    print()
    print("🔍 Quick tests:")
    print("   curl http://localhost:8000/health")
    print("   curl http://localhost:8000/api/items/SKUA")
    print()
    print("📋 Or use the complete startup script:")
    print("   ./startup.sh")

def main():
    """Main quick start process"""
    print("🏥 Deep SKAI Backend - Quick Start")
    print("=" * 40)

    # Change to script directory
    os.chdir(Path(__file__).parent)

    success = True

    # Run setup steps
    if not check_prerequisites():
        success = False

    if success and not setup_environment():
        success = False

    if success and not start_postgresql():
        success = False

    if success and not setup_database():
        success = False

    if success:
        show_startup_info()
        print("\n✅ Quick start completed successfully!")

        # Offer to start immediately
        try:
            choice = input("\n🚀 Start the API server now? (y/N): ").lower()
            if choice == 'y':
                print("\n🌐 Starting server...")
                os.system("source venv/bin/activate && python3 main.py")
        except KeyboardInterrupt:
            print("\n👋 Setup complete. Run './startup.sh' when ready.")
    else:
        print("\n❌ Quick start encountered issues")
        print("📋 Try running individual setup scripts:")
        print("   • ./setup_venv.sh")
        print("   • python3 check_requirements.py")
        print("   • ./startup.sh")
        sys.exit(1)

if __name__ == "__main__":
    main()