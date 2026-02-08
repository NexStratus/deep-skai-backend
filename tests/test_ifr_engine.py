"""
Test IFR calculation engine and business logic
"""

import pytest
from decimal import Decimal
from datetime import datetime
from app.services.ifr_engine import IFREngine
from app.models.schemas import RiskLevel, AlertSeverity

class TestIFRCalculations:
    """Test IFR calculation business logic"""

    def setup_method(self):
        """Setup test data"""
        self.ifr_engine = IFREngine()

    def test_atp_calculation_basic(self):
        """Test basic ATP calculation"""
        # Test case: 30 on hand, 10 committed, 20 inbound, 0.5 allocation
        atp = self.ifr_engine.calculate_atp(
            branch_on_hand=30,
            committed=10,
            inbound=20,
            allocation_factor=Decimal('0.5')
        )
        # ATP = max(30-10, 0) + (0.5 * 20) = 20 + 10 = 30
        assert atp == 30

    def test_atp_calculation_negative_available(self):
        """Test ATP calculation when committed > on_hand"""
        # Test case: 10 on hand, 15 committed, 20 inbound, 0.8 allocation
        atp = self.ifr_engine.calculate_atp(
            branch_on_hand=10,
            committed=15,
            inbound=20,
            allocation_factor=Decimal('0.8')
        )
        # ATP = max(10-15, 0) + (0.8 * 20) = 0 + 16 = 16
        assert atp == 16

    def test_ifr_calculation_normal(self):
        """Test IFR calculation for normal scenarios"""
        # Test case: ATP=50, demand=50
        ifr = self.ifr_engine.calculate_ifr(atp=50, demand_quantity=50)
        assert ifr == Decimal('1.0')

        # Test case: ATP=35, demand=50
        ifr = self.ifr_engine.calculate_ifr(atp=35, demand_quantity=50)
        assert ifr == Decimal('0.7')

    def test_ifr_calculation_zero_demand(self):
        """Test IFR calculation with zero demand"""
        ifr = self.ifr_engine.calculate_ifr(atp=30, demand_quantity=0)
        assert ifr is None

    def test_risk_level_determination(self):
        """Test risk level thresholds"""
        # Test critical threshold
        assert self.ifr_engine.determine_risk_level(Decimal('0.3')) == RiskLevel.CRITICAL
        assert self.ifr_engine.determine_risk_level(Decimal('0.39')) == RiskLevel.CRITICAL

        # Test warning threshold
        assert self.ifr_engine.determine_risk_level(Decimal('0.4')) == RiskLevel.WARNING
        assert self.ifr_engine.determine_risk_level(Decimal('0.69')) == RiskLevel.WARNING

        # Test normal threshold
        assert self.ifr_engine.determine_risk_level(Decimal('0.7')) == RiskLevel.NORMAL
        assert self.ifr_engine.determine_risk_level(Decimal('1.5')) == RiskLevel.NORMAL

        # Test None value
        assert self.ifr_engine.determine_risk_level(None) == RiskLevel.NORMAL

    def test_alert_severity_mapping(self):
        """Test mapping from risk level to alert severity"""
        assert self.ifr_engine.determine_alert_severity(RiskLevel.CRITICAL) == AlertSeverity.critical
        assert self.ifr_engine.determine_alert_severity(RiskLevel.WARNING) == AlertSeverity.warning
        assert self.ifr_engine.determine_alert_severity(RiskLevel.NORMAL) == AlertSeverity.info

    def test_process_branch_snapshot(self):
        """Test processing a complete branch snapshot"""
        snapshot_data = {
            'branch_on_hand': 15,
            'committed': 42,
            'inbound': 20,
            'allocation_factor': 0.3,
            'demand_quantity': 50
        }

        # Test the synchronous logic components
        atp = self.ifr_engine.calculate_atp(15, 42, 20, Decimal('0.3'))
        ifr = self.ifr_engine.calculate_ifr(atp, 50)
        risk_level = self.ifr_engine.determine_risk_level(ifr)

        assert atp == 6  # max(15-42, 0) + (0.3 * 20) = 0 + 6 = 6
        assert ifr == Decimal('0.12')  # 6/50 = 0.12
        assert risk_level == RiskLevel.CRITICAL

class TestIFRBusinessRules:
    """Test IFR business rules and edge cases"""

    def setup_method(self):
        self.ifr_engine = IFREngine()

    def test_demo_scenario_skua_crisis(self):
        """Test the specific SKUA crisis scenario from demo data"""
        # Crisis point: 15 on hand, 42 committed, 20 inbound, 0.3 allocation, 50 demand
        atp = self.ifr_engine.calculate_atp(
            branch_on_hand=15,
            committed=42,
            inbound=20,
            allocation_factor=Decimal('0.3')
        )
        ifr = self.ifr_engine.calculate_ifr(atp, 50)
        risk_level = self.ifr_engine.determine_risk_level(ifr)

        assert atp == 6
        assert ifr == Decimal('0.12')
        assert risk_level == RiskLevel.CRITICAL

    def test_demo_scenario_skua_recovery(self):
        """Test the SKUA recovery scenario"""
        # Recovery point: 35 on hand, 25 committed, 80 inbound, 0.8 allocation, 50 demand
        atp = self.ifr_engine.calculate_atp(
            branch_on_hand=35,
            committed=25,
            inbound=80,
            allocation_factor=Decimal('0.8')
        )
        ifr = self.ifr_engine.calculate_ifr(atp, 50)
        risk_level = self.ifr_engine.determine_risk_level(ifr)

        assert atp == 74  # max(35-25, 0) + (0.8 * 80) = 10 + 64 = 74
        assert ifr == Decimal('1.48')  # 74/50 = 1.48
        assert risk_level == RiskLevel.NORMAL

    def test_boundary_conditions(self):
        """Test boundary conditions for IFR thresholds"""
        # Test exact boundary values
        critical_boundary = Decimal('0.4')
        warning_boundary = Decimal('0.7')

        # Just below critical threshold
        assert self.ifr_engine.determine_risk_level(Decimal('0.399')) == RiskLevel.CRITICAL

        # Exactly at critical threshold (should be WARNING)
        assert self.ifr_engine.determine_risk_level(critical_boundary) == RiskLevel.WARNING

        # Just below warning threshold
        assert self.ifr_engine.determine_risk_level(Decimal('0.699')) == RiskLevel.WARNING

        # Exactly at warning threshold (should be NORMAL)
        assert self.ifr_engine.determine_risk_level(warning_boundary) == RiskLevel.NORMAL

    def test_large_numbers(self):
        """Test calculations with large inventory numbers"""
        # Test with large facility numbers
        atp = self.ifr_engine.calculate_atp(
            branch_on_hand=10000,
            committed=5000,
            inbound=15000,
            allocation_factor=Decimal('0.6')
        )
        ifr = self.ifr_engine.calculate_ifr(atp, 8000)

        assert atp == 14000  # max(10000-5000, 0) + (0.6 * 15000) = 5000 + 9000
        assert ifr == Decimal('1.75')  # 14000/8000

    def test_precision_handling(self):
        """Test decimal precision in calculations"""
        # Test with precise decimal values
        ifr = self.ifr_engine.calculate_ifr(atp=33, demand_quantity=100)
        assert ifr == Decimal('0.33')

        # Test rounding behavior
        ifr = self.ifr_engine.calculate_ifr(atp=1, demand_quantity=3)
        # Should maintain precision
        assert abs(ifr - Decimal('0.3333333333333333333333333333')) < Decimal('0.0001')

class TestIFRValidation:
    """Test input validation and error handling"""

    def setup_method(self):
        self.ifr_engine = IFREngine()

    def test_negative_inputs(self):
        """Test handling of negative input values"""
        # Negative on_hand should work (though unusual)
        atp = self.ifr_engine.calculate_atp(-5, 10, 20, Decimal('0.5'))
        assert atp == 10  # max(-5-10, 0) + (0.5 * 20) = 0 + 10

        # Negative committed
        atp = self.ifr_engine.calculate_atp(30, -5, 20, Decimal('0.5'))
        assert atp == 45  # max(30-(-5), 0) + (0.5 * 20) = 35 + 10

        # Negative inbound should work
        atp = self.ifr_engine.calculate_atp(30, 10, -20, Decimal('0.5'))
        assert atp == 10  # max(30-10, 0) + (0.5 * -20) = 20 + (-10) = 10

    def test_zero_values(self):
        """Test handling of zero values"""
        # All zeros
        atp = self.ifr_engine.calculate_atp(0, 0, 0, Decimal('0'))
        assert atp == 0

        # Zero allocation factor
        atp = self.ifr_engine.calculate_atp(30, 10, 100, Decimal('0'))
        assert atp == 20  # max(30-10, 0) + (0 * 100) = 20

    def test_allocation_factor_extremes(self):
        """Test extreme allocation factor values"""
        # Allocation factor > 1 (full allocation plus extra)
        atp = self.ifr_engine.calculate_atp(30, 10, 100, Decimal('1.5'))
        assert atp == 170  # max(30-10, 0) + (1.5 * 100) = 20 + 150

        # Very small allocation factor
        atp = self.ifr_engine.calculate_atp(30, 10, 100, Decimal('0.001'))
        assert atp == 20  # max(30-10, 0) + (0.001 * 100) = 20 + 0 (rounded to int)