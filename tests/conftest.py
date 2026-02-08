"""
Test configuration and fixtures for Deep SKAI Backend
"""

import pytest
import asyncio
from httpx import AsyncClient
from fastapi.testclient import TestClient
from main import app
from app.database import database

# Configure asyncio mode for pytest-asyncio
pytest_plugins = ('pytest_asyncio',)

@pytest.fixture(scope="session")
def event_loop():
    """Create an instance of the default event loop for the test session."""
    loop = asyncio.get_event_loop_policy().new_event_loop()
    yield loop
    loop.close()

@pytest.fixture(scope="session")
async def test_app():
    """Create test application instance"""
    await database.connect()
    yield app
    await database.disconnect()

@pytest.fixture
def client():
    """Create test client"""
    return TestClient(app)

@pytest.fixture
async def async_client():
    """Create async test client"""
    async with AsyncClient(app=app, base_url="http://test") as ac:
        yield ac

# Test data constants
TEST_FACILITY_ID = "22222222-2222-2222-2222-222222222001"  # UNC Chapel Hill
TEST_ITEM_ID = "55555555-5555-5555-5555-555555555001"      # SKUA
TEST_ALERT_ID = "aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa"    # Demo alert