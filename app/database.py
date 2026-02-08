"""
Database configuration and connection management for Deep SKAI Backend
"""

import os
from dotenv import load_dotenv
from databases import Database
from sqlalchemy import create_engine, MetaData
from sqlalchemy.ext.declarative import declarative_base
from sqlalchemy.orm import sessionmaker

# Load environment variables from .env file
load_dotenv()

# Database configuration
DATABASE_URL = os.getenv(
    "DATABASE_URL",
    "postgresql://postgres@localhost:5432/nexusai_demo"
)

# Database instance for async operations
database = Database(DATABASE_URL)

# SQLAlchemy setup for ORM models
engine = create_engine(DATABASE_URL)
SessionLocal = sessionmaker(autocommit=False, autoflush=False, bind=engine)
Base = declarative_base()

# Metadata for query building
metadata = MetaData()

async def init_db():
    """Initialize database connection and verify schema"""
    try:
        # Test connection
        await database.fetch_one("SELECT 1")
        print("✅ Database connection verified")

        # Verify key demo tables exist
        tables_to_check = [
            'healthcare_facilities',
            'inventory_items',
            'facility_inventory',
            'alerts',
            'branch_snapshots',
            'ifr_calculations',
            'revenue_impact_events',
            'action_recommendations'
        ]

        for table in tables_to_check:
            result = await database.fetch_one(
                f"SELECT count(*) as cnt FROM information_schema.tables WHERE table_name = '{table}'"
            )
            if result['cnt'] == 0:
                raise Exception(f"Required table '{table}' not found in database")

        print("✅ All required tables verified")

        # Verify demo data exists
        skua_count = await database.fetch_one(
            "SELECT count(*) as cnt FROM inventory_items WHERE sku = 'SKUA'"
        )
        if skua_count['cnt'] == 0:
            raise Exception("Demo data not found - run database seed scripts first")

        print("✅ Demo data verified")

    except Exception as e:
        print(f"❌ Database initialization failed: {e}")
        raise

def get_db():
    """Dependency for getting database session"""
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()