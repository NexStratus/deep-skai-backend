#!/bin/bash
# Deep SKAI Backend Virtual Environment Setup
# Creates venv and installs all dependencies

set -e  # Exit on any error

echo "🏥 Deep SKAI Backend - Virtual Environment Setup"
echo "================================================"

# Check if Python 3 is available
if ! command -v python3 &> /dev/null; then
    echo "❌ Python 3 not found. Please install Python 3.8+"
    exit 1
fi

echo "✅ Python 3 found: $(python3 --version)"

# Create virtual environment
if [ -d "venv" ]; then
    echo "📁 Virtual environment already exists"
    read -p "Remove existing venv and recreate? (y/N): " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        echo "🗑️  Removing existing venv..."
        rm -rf venv
    else
        echo "ℹ️  Using existing venv"
    fi
fi

if [ ! -d "venv" ]; then
    echo "🔧 Creating virtual environment..."
    python3 -m venv venv
    echo "✅ Virtual environment created"
fi

# Activate virtual environment
echo "🔄 Activating virtual environment..."
source venv/bin/activate

# Upgrade pip
echo "📦 Upgrading pip..."
pip install --upgrade pip

# Install dependencies
echo "📦 Installing Python dependencies..."
if [ -f "requirements.txt" ]; then
    pip install -r requirements.txt
    echo "✅ Dependencies installed from requirements.txt"
else
    echo "⚠️  requirements.txt not found, installing manually..."
    pip install fastapi uvicorn pydantic pydantic-settings sqlalchemy psycopg2-binary databases asyncpg pytest pytest-asyncio httpx python-multipart python-jose passlib
    echo "✅ Dependencies installed manually"
fi

# Check PostgreSQL
echo ""
echo "🗄️  Checking PostgreSQL..."
if command -v psql &> /dev/null; then
    echo "✅ PostgreSQL client found"

    # Check if server is running
    if pg_isready -h localhost -p 5432 &> /dev/null; then
        echo "✅ PostgreSQL server is running"
    else
        echo "⚠️  PostgreSQL server not running"
        echo "Start with: sudo systemctl start postgresql"
    fi
else
    echo "⚠️  PostgreSQL client not found"
    echo "Install with: sudo apt install postgresql postgresql-contrib"
fi

echo ""
echo "🎉 Virtual Environment Setup Complete!"
echo "============================================"
echo ""
echo "📋 Next Steps:"
echo "1. Activate the environment: source venv/bin/activate"
echo "2. Start PostgreSQL: sudo systemctl start postgresql"
echo "3. Run startup script: ./startup.sh"
echo ""
echo "🚀 Or use the all-in-one startup script:"
echo "./startup.sh"
echo ""

# Make the startup script executable
if [ -f "startup.sh" ]; then
    chmod +x startup.sh
    echo "✅ startup.sh is ready to use"
fi

if [ -f "quick_start.py" ]; then
    chmod +x quick_start.py
    echo "✅ quick_start.py is ready to use"
fi