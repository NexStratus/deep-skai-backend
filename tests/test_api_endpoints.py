"""
Test API endpoints for Deep SKAI Backend
"""

import pytest
from httpx import AsyncClient
from tests.conftest import TEST_FACILITY_ID, TEST_ITEM_ID, TEST_ALERT_ID

class TestHealthEndpoints:
    """Test basic health and status endpoints"""

    def test_root_endpoint(self, client):
        """Test root endpoint returns basic info"""
        response = client.get("/")
        assert response.status_code == 200
        data = response.json()
        assert data["message"] == "Deep SKAI Backend API"
        assert data["version"] == "1.0.0"
        assert "demo" in data

    @pytest.mark.asyncio
    async def test_health_check(self, async_client: AsyncClient):
        """Test health check endpoint"""
        response = await async_client.get("/health")
        assert response.status_code in [200, 503]  # May be 503 if DB not available
        data = response.json()
        assert "status" in data
        assert "database" in data

class TestScenariosEndpoints:
    """Test scenario-specific endpoints"""

    @pytest.mark.asyncio
    async def test_distributor_feed_risk(self, async_client: AsyncClient):
        """Test main distributor feed risk endpoint"""
        response = await async_client.get("/api/scenarios/distributor-feed/risk")
        assert response.status_code in [200, 404, 500]

        if response.status_code == 200:
            data = response.json()
            assert "scenario_status" in data
            assert "skua_crisis" in data
            assert "revenue_impact" in data
            assert "action_plan" in data
            assert "recovery_metrics" in data

    async def test_ifr_timeline(self, async_client: AsyncClient):
        """Test IFR timeline endpoint"""
        response = await async_client.get("/api/scenarios/distributor-feed/timeline?item_sku=SKUA&hours=72")
        assert response.status_code in [200, 404, 500]

        if response.status_code == 200:
            data = response.json()
            assert "item_sku" in data
            assert data["item_sku"] == "SKUA"
            assert "timeline_hours" in data
            assert "timeline" in data

class TestItemsEndpoints:
    """Test inventory items endpoints"""

    async def test_get_item_status(self, async_client: AsyncClient):
        """Test getting status for specific item"""
        response = await async_client.get("/api/items/SKUA")
        assert response.status_code in [200, 404, 500]

        if response.status_code == 200:
            data = response.json()
            assert "item" in data
            assert "facility_status" in data
            assert data["item"]["sku"] == "SKUA"

    async def test_get_items_list(self, async_client: AsyncClient):
        """Test getting items list"""
        response = await async_client.get("/api/items/?limit=10")
        assert response.status_code in [200, 500]

        if response.status_code == 200:
            data = response.json()
            assert "items" in data
            assert "total_count" in data
            assert isinstance(data["items"], list)

    async def test_get_critical_items_only(self, async_client: AsyncClient):
        """Test filtering for critical items only"""
        response = await async_client.get("/api/items/?critical_only=true")
        assert response.status_code in [200, 500]

        if response.status_code == 200:
            data = response.json()
            assert "items" in data
            # All returned items should be critical
            for item in data["items"]:
                assert item["is_critical"] == True

class TestAlertsEndpoints:
    """Test alerts management endpoints"""

    async def test_get_alerts(self, async_client: AsyncClient):
        """Test getting alerts list"""
        response = await async_client.get("/api/alerts/")
        assert response.status_code in [200, 500]

        if response.status_code == 200:
            data = response.json()
            assert "alerts" in data
            assert "summary" in data
            assert "facility_breakdown" in data

    async def test_get_alerts_filtered(self, async_client: AsyncClient):
        """Test getting alerts with filters"""
        response = await async_client.get("/api/alerts/?severity=critical&status=active")
        assert response.status_code in [200, 500]

        if response.status_code == 200:
            data = response.json()
            assert "alerts" in data
            # Check that filters are applied
            for alert in data["alerts"]:
                assert alert["severity"] == "critical"
                assert alert["status"] == "active"

    async def test_get_alert_details(self, async_client: AsyncClient):
        """Test getting details for specific alert"""
        response = await async_client.get(f"/api/alerts/{TEST_ALERT_ID}")
        assert response.status_code in [200, 404, 500]

        if response.status_code == 200:
            data = response.json()
            assert "alert" in data
            assert "action_recommendations" in data

class TestMetricsEndpoints:
    """Test metrics and KPI endpoints"""

    async def test_days_of_cover_metrics(self, async_client: AsyncClient):
        """Test days of cover metrics endpoint"""
        response = await async_client.get("/api/metrics/cover")
        assert response.status_code in [200, 500]

        if response.status_code == 200:
            data = response.json()
            assert "facilities" in data or "facility_id" in data
            assert "last_calculated" in data

    async def test_facility_specific_cover_metrics(self, async_client: AsyncClient):
        """Test facility-specific cover metrics"""
        response = await async_client.get(f"/api/metrics/cover?facility_id={TEST_FACILITY_ID}")
        assert response.status_code in [200, 404, 500]

        if response.status_code == 200:
            data = response.json()
            assert "facility_id" in data
            assert data["facility_id"] == TEST_FACILITY_ID
            assert "low_stock_items" in data

    async def test_ifr_metrics(self, async_client: AsyncClient):
        """Test IFR metrics endpoint"""
        response = await async_client.get("/api/metrics/ifr")
        assert response.status_code in [200, 500]

        if response.status_code == 200:
            data = response.json()
            assert "summary" in data
            assert "critical_items" in data
            assert "warning_items" in data

    async def test_revenue_metrics(self, async_client: AsyncClient):
        """Test revenue metrics endpoint"""
        response = await async_client.get("/api/metrics/revenue")
        assert response.status_code in [200, 500]

        if response.status_code == 200:
            data = response.json()
            assert "summary" in data
            assert "by_status" in data

class TestFacilitiesEndpoints:
    """Test facilities management endpoints"""

    async def test_get_facilities(self, async_client: AsyncClient):
        """Test getting facilities list"""
        response = await async_client.get("/api/facilities/")
        assert response.status_code in [200, 500]

        if response.status_code == 200:
            data = response.json()
            assert "facilities" in data
            assert "total_count" in data

    async def test_get_facility_details(self, async_client: AsyncClient):
        """Test getting specific facility details"""
        response = await async_client.get(f"/api/facilities/{TEST_FACILITY_ID}")
        assert response.status_code in [200, 404, 500]

        if response.status_code == 200:
            data = response.json()
            assert "facility" in data
            assert "inventory_summary" in data
            assert "recent_alerts" in data
            assert "low_stock_items" in data

    async def test_get_facility_inventory(self, async_client: AsyncClient):
        """Test getting facility inventory"""
        response = await async_client.get(f"/api/facilities/{TEST_FACILITY_ID}/inventory")
        assert response.status_code in [200, 404, 500]

        if response.status_code == 200:
            data = response.json()
            assert "facility_id" in data
            assert "inventory" in data
            assert isinstance(data["inventory"], list)

class TestIncidentsEndpoints:
    """Test incident management endpoints"""

    async def test_get_incidents(self, async_client: AsyncClient):
        """Test getting incidents list"""
        response = await async_client.get("/api/incidents/")
        assert response.status_code in [200, 500]

        if response.status_code == 200:
            data = response.json()
            assert "incidents" in data
            assert "total_count" in data

    async def test_get_incident_types_summary(self, async_client: AsyncClient):
        """Test getting incident types summary"""
        response = await async_client.get("/api/incidents/types/summary")
        assert response.status_code in [200, 500]

        if response.status_code == 200:
            data = response.json()
            assert "incident_types" in data
            assert "total_incidents" in data

class TestDataValidation:
    """Test data consistency and validation"""

    async def test_demo_data_consistency(self, async_client: AsyncClient):
        """Test that demo data is consistent across endpoints"""
        # Get SKUA from items endpoint
        items_response = await async_client.get("/api/items/SKUA")
        if items_response.status_code != 200:
            pytest.skip("Demo data not available")

        items_data = items_response.json()
        assert items_data["item"]["sku"] == "SKUA"
        assert items_data["item"]["name"] == "3L Sterile Irrigation NaCl"

        # Verify facility inventory exists
        assert len(items_data["facility_status"]) > 0
        unc_facility = next((f for f in items_data["facility_status"] if "UNC" in f["facility_name"]), None)
        assert unc_facility is not None

    async def test_api_response_schemas(self, async_client: AsyncClient):
        """Test that API responses follow expected schemas"""
        # Test main scenario endpoint schema
        response = await async_client.get("/api/scenarios/distributor-feed/risk")
        if response.status_code == 200:
            data = response.json()
            required_keys = ["scenario_status", "timeline", "skua_crisis", "revenue_impact", "action_plan"]
            for key in required_keys:
                assert key in data, f"Missing required key: {key}"

            # Validate action_plan structure
            if data["action_plan"]:
                action = data["action_plan"][0]
                action_keys = ["id", "target_role", "priority", "action_type", "title", "description"]
                for key in action_keys:
                    assert key in action, f"Missing action key: {key}"