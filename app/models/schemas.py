"""
Pydantic schemas for Deep SKAI API models
"""

from datetime import datetime
from decimal import Decimal
from typing import List, Optional, Dict, Any
from pydantic import BaseModel, Field
from enum import Enum

# Enums for consistent status values
class AlertSeverity(str, Enum):
    critical = "critical"
    warning = "warning"
    info = "info"

class AlertStatus(str, Enum):
    active = "active"
    acknowledged = "acknowledged"
    resolved = "resolved"

class RiskLevel(str, Enum):
    CRITICAL = "CRITICAL"
    WARNING = "WARNING"
    NORMAL = "NORMAL"

class ResolutionStatus(str, Enum):
    at_risk = "at_risk"
    mitigated = "mitigated"
    partially_resolved = "partially_resolved"
    fully_resolved = "fully_resolved"
    loss_realized = "loss_realized"

# Base schemas
class InventoryItem(BaseModel):
    id: str
    sku: str
    name: str
    description: Optional[str] = None
    category_id: Optional[str] = None
    manufacturer: Optional[str] = None
    unit_of_measure: str
    unit_cost: Decimal
    is_critical: bool = False
    ndc11: Optional[str] = None

class Facility(BaseModel):
    id: str
    name: str
    address: Optional[str] = None
    city: Optional[str] = None
    state: Optional[str] = None
    zip_code: Optional[str] = None
    facility_type: Optional[str] = None
    bed_count: Optional[int] = None

class FacilityInventory(BaseModel):
    facility_id: str
    item_id: str
    current_stock: int
    par_level: int
    daily_usage: Decimal
    reorder_point: int
    location_code: Optional[str] = None
    days_of_cover: Optional[Decimal] = None

class IFRCalculation(BaseModel):
    id: str
    facility_id: str
    item_id: str
    branch_code: str
    branch_on_hand: int
    committed: int
    inbound: int
    allocation_factor: Decimal
    demand_quantity: int
    atp: int
    ifr: Optional[Decimal] = None
    risk_level: RiskLevel
    calculated_at: datetime

class Alert(BaseModel):
    id: str
    alert_type: str
    title: str
    message: str
    severity: AlertSeverity
    status: AlertStatus
    facility_id: Optional[str] = None
    incident_id: Optional[str] = None
    created_at: datetime
    acknowledged_at: Optional[datetime] = None
    resolved_at: Optional[datetime] = None
    source: Optional[str] = None

class RevenueImpactEvent(BaseModel):
    id: str
    alert_id: Optional[str] = None
    facility_id: str
    procedure_type_id: str
    procedures_at_risk: int
    avg_reimbursement: Decimal
    total_revenue_at_risk: Decimal
    procedures_delayed: int = 0
    procedures_cancelled: int = 0
    procedures_preserved: int = 0
    revenue_lost: Decimal = Decimal('0.00')
    revenue_recovered: Decimal = Decimal('0.00')
    resolution_status: ResolutionStatus
    risk_identified_at: datetime
    actions_completed_at: Optional[datetime] = None

class ActionRecommendation(BaseModel):
    id: str
    alert_id: Optional[str] = None
    target_role: str
    priority: int
    action_type: str
    title: str
    description: str
    sla_hours: Optional[int] = None
    estimated_cost: Optional[Decimal] = None
    estimated_revenue_impact: Optional[Decimal] = None
    status: str = "pending"
    assigned_to: Optional[str] = None
    created_at: datetime

# Response schemas for API endpoints
class RiskResponse(BaseModel):
    facility_id: str
    facility_name: str
    critical_items: List[Dict[str, Any]]
    warning_items: List[Dict[str, Any]]
    total_revenue_at_risk: Decimal
    active_alerts_count: int
    pending_actions_count: int
    last_updated: datetime

class ItemStatusResponse(BaseModel):
    item: InventoryItem
    facility_status: List[FacilityInventory]
    current_ifr: Optional[IFRCalculation] = None
    recent_alerts: List[Alert]
    days_of_cover_trend: List[Dict[str, Any]]

class AlertsResponse(BaseModel):
    active_alerts: List[Alert]
    total_count: int
    critical_count: int
    warning_count: int
    facility_breakdown: Dict[str, int]

class MetricsResponse(BaseModel):
    facility_id: str
    facility_name: str
    total_items: int
    critical_items: int
    warning_items: int
    normal_items: int
    avg_days_of_cover: Decimal
    low_stock_items: List[Dict[str, Any]]
    last_calculated: datetime

class DistributorFeedRiskResponse(BaseModel):
    """Response for the main distributor feed scenario endpoint"""
    scenario_status: str
    timeline: str
    skua_crisis: Dict[str, Any]
    revenue_impact: Dict[str, Any]
    action_plan: List[ActionRecommendation]
    recovery_metrics: Dict[str, Any]
    next_updates: List[str]