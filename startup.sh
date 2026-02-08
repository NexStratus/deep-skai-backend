#!/bin/bash
# Deep SKAI Backend Complete Startup Script
# Handles venv activation, PostgreSQL, database setup, and API server startup

set -e  # Exit on any error

echo "🚀 Deep SKAI Backend - Complete Startup"
echo "======================================="

# Check if we're in the right directory
if [ ! -f "main.py" ]; then
    echo "❌ main.py not found. Please run from the project root directory."
    exit 1
fi

# Step 1: Setup virtual environment if needed
if [ ! -d "venv" ]; then
    echo "📦 Virtual environment not found. Creating..."
    ./setup_venv.sh
else
    echo "✅ Virtual environment found"
fi

# Step 2: Activate virtual environment
echo "🔄 Activating virtual environment..."
source venv/bin/activate

# Step 3: Check PostgreSQL
echo ""
echo "🗄️  Checking PostgreSQL..."
if ! command -v psql &> /dev/null; then
    echo "❌ PostgreSQL client not found"
    echo "📦 Install with: sudo apt update && sudo apt install postgresql postgresql-contrib"
    exit 1
fi

echo "✅ PostgreSQL client found"

# Check if PostgreSQL server is running
if ! pg_isready -h localhost -p 5432 &> /dev/null; then
    echo "⚠️  PostgreSQL server not running"
    echo "🚀 Starting PostgreSQL..."

    # Try different start methods
    if command -v systemctl &> /dev/null; then
        sudo systemctl start postgresql
        echo "✅ PostgreSQL started via systemctl"
    elif command -v service &> /dev/null; then
        sudo service postgresql start
        echo "✅ PostgreSQL started via service"
    else
        echo "❌ Cannot start PostgreSQL automatically"
        echo "Please start PostgreSQL manually and re-run this script"
        exit 1
    fi

    # Wait a moment for PostgreSQL to fully start
    sleep 2
fi

# Verify PostgreSQL is now running
if pg_isready -h localhost -p 5432 &> /dev/null; then
    echo "✅ PostgreSQL server is running"
else
    echo "❌ PostgreSQL server failed to start"
    exit 1
fi

# Step 4: Setup database
echo ""
echo "🎯 Setting up database..."

# Check if nexusai_demo database exists
if psql -h localhost -U postgres -lqt | cut -d \| -f 1 | grep -qw nexusai_demo; then
    echo "✅ nexusai_demo database exists"

    # Check if demo data is loaded
    SKUA_COUNT=$(psql -h localhost -U postgres -d nexusai_demo -tAc "SELECT count(*) FROM inventory_items WHERE sku = 'SKUA';" 2>/dev/null || echo "0")

    if [ "$SKUA_COUNT" -gt "0" ]; then
        echo "✅ Demo data already loaded"
    else
        echo "⚠️  Database exists but demo data not loaded"
        echo "🔄 Loading demo data..."
        if [ -f "database/demo_master_seed.sql" ]; then
            cd database
            psql -h localhost -U postgres -d nexusai_demo -f demo_master_seed.sql
            cd ..
            echo "✅ Demo data loaded successfully"
        else
            echo "❌ demo_master_seed.sql not found"
            exit 1
        fi
    fi
else
    echo "🔧 Creating nexusai_demo database..."
    createdb -h localhost -U postgres nexusai_demo
    echo "✅ Database created"

    echo "🔄 Loading demo data..."
    if [ -f "database/demo_master_seed.sql" ]; then
        cd database
        psql -h localhost -U postgres -d nexusai_demo -f demo_master_seed.sql
        cd ..
        echo "✅ Demo data loaded successfully"
    else
        echo "❌ demo_master_seed.sql not found"
        exit 1
    fi
fi

# Step 5: Run system validation (optional but recommended)
echo ""
echo "🔍 Running system validation..."
if python3 validate_system.py; then
    echo "✅ System validation passed"
else
    echo "⚠️  System validation had issues (continuing anyway)"
fi

# Step 6: Start the API server
echo ""
echo "🌐 Starting Deep SKAI API Server..."
echo "=================================="
echo ""
echo "📋 Server Info:"
echo "• API Documentation: http://localhost:8000/docs"
echo "• Health Check: http://localhost:8000/health"
echo "• Main Demo Endpoint: http://localhost:8000/api/scenarios/distributor-feed/risk"
echo ""
echo "🎯 Demo Test Commands:"
echo "curl http://localhost:8000/health"
echo "curl http://localhost:8000/api/scenarios/distributor-feed/risk"
echo "curl http://localhost:8000/api/items/SKUA"
echo "curl http://localhost:8000/api/alerts"
echo ""
echo "🛑 Press Ctrl+C to stop the server"
echo ""

# Start the FastAPI server
python3 main.py