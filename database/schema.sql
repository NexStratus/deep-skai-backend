-- NexusAI Backend Database Schema
-- PostgreSQL Database Schema for Healthcare Supply Chain Management System

-- Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "postgis";

-- Users and Authentication
CREATE TABLE users (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    email VARCHAR(255) UNIQUE NOT NULL,
    name VARCHAR(255) NOT NULL,
    role VARCHAR(50) NOT NULL CHECK (role IN (
        'SupplyChainDirector',
        'PeriopSupplyManager',
        'PharmacyPurchasingLead',
        'ReceivingLead',
        'ServiceChief',
        'DistributorRep'
    )),
    department VARCHAR(255),
    organization VARCHAR(255),
    avatar_url VARCHAR(500),
    password_hash VARCHAR(255),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    last_login TIMESTAMP WITH TIME ZONE,
    is_active BOOLEAN DEFAULT true
);

-- Healthcare Systems and Facilities
CREATE TABLE healthcare_systems (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name VARCHAR(255) NOT NULL,
    description TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE TABLE healthcare_facilities (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    system_id UUID REFERENCES healthcare_systems(id),
    name VARCHAR(255) NOT NULL,
    type VARCHAR(100), -- hospital, clinic, surgery_center, etc.
    address TEXT,
    city VARCHAR(100),
    state VARCHAR(50),
    zip_code VARCHAR(20),
    country VARCHAR(100) DEFAULT 'US',
    location POINT, -- PostGIS point for lat/lng
    phone VARCHAR(50),
    capacity INTEGER,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Suppliers and Vendors
CREATE TABLE suppliers (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name VARCHAR(255) NOT NULL,
    type VARCHAR(100), -- distributor, manufacturer, vendor
    contact_email VARCHAR(255),
    contact_phone VARCHAR(50),
    address TEXT,
    website VARCHAR(500),
    is_active BOOLEAN DEFAULT true,
    performance_score DECIMAL(5,2), -- 0-100 score
    on_time_delivery_rate DECIMAL(5,2), -- percentage
    order_accuracy_rate DECIMAL(5,2), -- percentage
    lead_time_variance INTEGER, -- days variance
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Inventory Categories and Items
CREATE TABLE inventory_categories (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name VARCHAR(255) NOT NULL,
    description TEXT,
    parent_category_id UUID REFERENCES inventory_categories(id),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE TABLE inventory_items (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    sku VARCHAR(100) UNIQUE NOT NULL,
    name VARCHAR(255) NOT NULL,
    description TEXT,
    category_id UUID REFERENCES inventory_categories(id),
    manufacturer VARCHAR(255),
    unit_of_measure VARCHAR(50), -- each, box, case, etc.
    unit_cost DECIMAL(10,2),
    reorder_point INTEGER,
    safety_stock_level INTEGER,
    shelf_life_days INTEGER,
    is_critical BOOLEAN DEFAULT false,
    requires_sterile_processing BOOLEAN DEFAULT false,
    fda_class VARCHAR(50), -- Class I, Class II, Class III
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Facility Inventory
CREATE TABLE facility_inventory (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    facility_id UUID REFERENCES healthcare_facilities(id),
    item_id UUID REFERENCES inventory_items(id),
    current_stock INTEGER NOT NULL DEFAULT 0,
    allocated_stock INTEGER DEFAULT 0,
    available_stock INTEGER GENERATED ALWAYS AS (current_stock - allocated_stock) STORED,
    reorder_point INTEGER,
    max_stock_level INTEGER,
    location_code VARCHAR(100), -- warehouse bin/location
    expiry_date DATE,
    lot_number VARCHAR(100),
    last_counted_at TIMESTAMP WITH TIME ZONE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    UNIQUE(facility_id, item_id, lot_number)
);

-- Supply Chain Events (external events affecting supply)
CREATE TABLE supply_chain_events (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name VARCHAR(255) NOT NULL,
    description TEXT,
    event_type VARCHAR(100), -- weather, supplier_disruption, regulatory, etc.
    severity INTEGER CHECK (severity BETWEEN 1 AND 100),
    start_date TIMESTAMP WITH TIME ZONE,
    end_date TIMESTAMP WITH TIME ZONE,
    location POINT, -- PostGIS point
    affected_region TEXT, -- description of affected area
    source VARCHAR(255), -- data source
    external_id VARCHAR(255), -- ID from external system
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Incidents (supply chain disruptions)
CREATE TABLE incidents (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    incident_number VARCHAR(50) UNIQUE NOT NULL, -- INC-001, etc.
    title VARCHAR(255) NOT NULL,
    description TEXT,
    severity VARCHAR(20) CHECK (severity IN ('critical', 'high', 'medium', 'low')),
    status VARCHAR(20) CHECK (status IN ('active', 'investigating', 'resolved')),
    priority VARCHAR(20) CHECK (priority IN ('high', 'medium', 'low')),
    incident_type VARCHAR(100), -- supply_chain, quality, regulatory, etc.
    impact_level VARCHAR(20) CHECK (impact_level IN ('high', 'medium', 'low')),

    -- Location and timing
    facility_id UUID REFERENCES healthcare_facilities(id),
    location_description TEXT,
    occurred_at TIMESTAMP WITH TIME ZONE NOT NULL,
    detected_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    resolved_at TIMESTAMP WITH TIME ZONE,

    -- Assignment
    assigned_to UUID REFERENCES users(id),
    created_by UUID REFERENCES users(id),

    -- External references
    supply_chain_event_id UUID REFERENCES supply_chain_events(id),

    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Incident Clinical Impact
CREATE TABLE incident_clinical_impact (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    incident_id UUID REFERENCES incidents(id) ON DELETE CASCADE,
    procedures_at_risk INTEGER,
    estimated_impact_duration_hours INTEGER,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Incident Affected Departments
CREATE TABLE incident_affected_departments (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    incident_id UUID REFERENCES incidents(id) ON DELETE CASCADE,
    department_name VARCHAR(255),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Incident Patient Acuity
CREATE TABLE incident_patient_acuity (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    incident_id UUID REFERENCES incidents(id) ON DELETE CASCADE,
    acuity_level VARCHAR(50), -- High, Medium, Low
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Incident Financial Impact
CREATE TABLE incident_financial_impact (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    incident_id UUID REFERENCES incidents(id) ON DELETE CASCADE,
    reimbursement_risk DECIMAL(12,2),
    calculation_breakdown TEXT,
    procedure_count INTEGER,
    average_reimbursement DECIMAL(12,2),
    delay_probability DECIMAL(5,4), -- 0-1 probability
    value_based_penalties DECIMAL(12,2),
    denial_risk DECIMAL(12,2),
    overtime_costs DECIMAL(12,2),
    vendor_penalties DECIMAL(12,2),
    total_system_risk DECIMAL(12,2),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Incident Regulatory Context
CREATE TABLE incident_regulatory_context (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    incident_id UUID REFERENCES incidents(id) ON DELETE CASCADE,
    fda_class VARCHAR(50),
    sterile_processing_required BOOLEAN DEFAULT false,
    expiration_considerations TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Incident Compliance Requirements
CREATE TABLE incident_compliance_requirements (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    incident_id UUID REFERENCES incidents(id) ON DELETE CASCADE,
    requirement_description TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Incident Data Sources
CREATE TABLE incident_data_sources (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    incident_id UUID REFERENCES incidents(id) ON DELETE CASCADE,
    source_type VARCHAR(50), -- primary, secondary
    source_name VARCHAR(255),
    last_updated TIMESTAMP WITH TIME ZONE,
    data_quality VARCHAR(20) CHECK (data_quality IN ('high', 'medium', 'low')),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Incident Escalation Protocol
CREATE TABLE incident_escalation_protocols (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    incident_id UUID REFERENCES incidents(id) ON DELETE CASCADE,
    escalation_level INTEGER,
    time_to_escalate_hours INTEGER,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Incident Required Actions
CREATE TABLE incident_required_actions (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    incident_id UUID REFERENCES incidents(id) ON DELETE CASCADE,
    action_description TEXT,
    is_completed BOOLEAN DEFAULT false,
    completed_at TIMESTAMP WITH TIME ZONE,
    assigned_to UUID REFERENCES users(id),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Incident Stakeholders
CREATE TABLE incident_stakeholders (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    incident_id UUID REFERENCES incidents(id) ON DELETE CASCADE,
    stakeholder_name VARCHAR(255),
    stakeholder_role VARCHAR(255),
    user_id UUID REFERENCES users(id),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Incident Affected Systems
CREATE TABLE incident_affected_systems (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    incident_id UUID REFERENCES incidents(id) ON DELETE CASCADE,
    system_name VARCHAR(255),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- System Metrics and KPIs
CREATE TABLE system_metrics (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    metric_name VARCHAR(255) NOT NULL,
    metric_key VARCHAR(100) UNIQUE NOT NULL, -- for programmatic access
    description TEXT,
    unit VARCHAR(50),
    category VARCHAR(100), -- supply, transport, weather, response_time, etc.
    threshold_critical DECIMAL(10,2),
    threshold_warning DECIMAL(10,2),
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE TABLE metric_readings (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    metric_id UUID REFERENCES system_metrics(id),
    facility_id UUID REFERENCES healthcare_facilities(id),
    value DECIMAL(10,2) NOT NULL,
    status VARCHAR(20) CHECK (status IN ('critical', 'warning', 'normal')),
    recorded_at TIMESTAMP WITH TIME ZONE NOT NULL,
    source VARCHAR(255),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Alerts and Notifications
CREATE TABLE alerts (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    alert_type VARCHAR(100), -- winter_storm, transport_disruption, etc.
    title VARCHAR(255) NOT NULL,
    message TEXT NOT NULL,
    severity VARCHAR(20) CHECK (severity IN ('critical', 'warning', 'info')),
    status VARCHAR(20) CHECK (status IN ('active', 'acknowledged', 'resolved')),

    -- Context
    facility_id UUID REFERENCES healthcare_facilities(id),
    incident_id UUID REFERENCES incidents(id),
    metric_id UUID REFERENCES system_metrics(id),

    -- Assignment and resolution
    assigned_to UUID REFERENCES users(id),
    acknowledged_by UUID REFERENCES users(id),
    acknowledged_at TIMESTAMP WITH TIME ZONE,
    resolved_by UUID REFERENCES users(id),
    resolved_at TIMESTAMP WITH TIME ZONE,

    -- External reference
    external_id VARCHAR(255),
    source VARCHAR(255),

    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Data Integrations
CREATE TABLE integrations (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name VARCHAR(255) NOT NULL,
    integration_type VARCHAR(100), -- inventory, clinical, supplier, financial, logistics, analytics
    connection_type VARCHAR(50) CHECK (connection_type IN ('api', 'database', 'file', 'webhook')),
    status VARCHAR(20) CHECK (status IN ('active', 'warning', 'error', 'disconnected')),

    -- Connection details
    vendor VARCHAR(255),
    api_version VARCHAR(50),
    endpoint_url VARCHAR(500),

    -- Sync information
    sync_frequency VARCHAR(100), -- "Every 15 minutes", "Hourly", etc.
    last_sync TIMESTAMP WITH TIME ZONE,
    next_sync TIMESTAMP WITH TIME ZONE,

    -- Data quality
    data_quality_score DECIMAL(5,2), -- 0-100
    record_count INTEGER,
    last_error TEXT,

    -- Configuration
    config JSONB, -- Store connection parameters, mappings, etc.
    is_active BOOLEAN DEFAULT true,

    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Integration Sync Logs
CREATE TABLE integration_sync_logs (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    integration_id UUID REFERENCES integrations(id),
    status VARCHAR(20) CHECK (status IN ('success', 'warning', 'error')),
    records_processed INTEGER,
    duration_ms INTEGER,
    message TEXT,
    details JSONB,
    started_at TIMESTAMP WITH TIME ZONE NOT NULL,
    completed_at TIMESTAMP WITH TIME ZONE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Audit Log
CREATE TABLE audit_logs (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    table_name VARCHAR(100) NOT NULL,
    record_id UUID NOT NULL,
    action VARCHAR(20) CHECK (action IN ('INSERT', 'UPDATE', 'DELETE')),
    old_values JSONB,
    new_values JSONB,
    changed_by UUID REFERENCES users(id),
    changed_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    ip_address INET,
    user_agent TEXT
);

-- Sessions (for authentication)
CREATE TABLE user_sessions (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    session_token VARCHAR(255) UNIQUE NOT NULL,
    expires_at TIMESTAMP WITH TIME ZONE NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    last_accessed TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    ip_address INET,
    user_agent TEXT
);

-- Indexes for performance
CREATE INDEX idx_incidents_status ON incidents(status);
CREATE INDEX idx_incidents_severity ON incidents(severity);
CREATE INDEX idx_incidents_facility ON incidents(facility_id);
CREATE INDEX idx_incidents_occurred_at ON incidents(occurred_at);
CREATE INDEX idx_incidents_created_at ON incidents(created_at);

CREATE INDEX idx_alerts_status ON alerts(status);
CREATE INDEX idx_alerts_severity ON alerts(severity);
CREATE INDEX idx_alerts_facility ON alerts(facility_id);
CREATE INDEX idx_alerts_created_at ON alerts(created_at);

CREATE INDEX idx_metric_readings_metric ON metric_readings(metric_id);
CREATE INDEX idx_metric_readings_facility ON metric_readings(facility_id);
CREATE INDEX idx_metric_readings_recorded_at ON metric_readings(recorded_at);

CREATE INDEX idx_facility_inventory_facility ON facility_inventory(facility_id);
CREATE INDEX idx_facility_inventory_item ON facility_inventory(item_id);
CREATE INDEX idx_facility_inventory_expiry ON facility_inventory(expiry_date);

CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_users_role ON users(role);

CREATE INDEX idx_integrations_status ON integrations(status);
CREATE INDEX idx_integrations_type ON integrations(integration_type);

-- Spatial indexes for PostGIS
CREATE INDEX idx_healthcare_facilities_location ON healthcare_facilities USING GIST(location);
CREATE INDEX idx_supply_chain_events_location ON supply_chain_events USING GIST(location);

-- Function to update updated_at timestamp
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ language 'plpgsql';

-- Triggers to auto-update updated_at
CREATE TRIGGER update_users_updated_at BEFORE UPDATE ON users FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_healthcare_systems_updated_at BEFORE UPDATE ON healthcare_systems FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_healthcare_facilities_updated_at BEFORE UPDATE ON healthcare_facilities FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_suppliers_updated_at BEFORE UPDATE ON suppliers FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_inventory_items_updated_at BEFORE UPDATE ON inventory_items FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_facility_inventory_updated_at BEFORE UPDATE ON facility_inventory FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_supply_chain_events_updated_at BEFORE UPDATE ON supply_chain_events FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_incidents_updated_at BEFORE UPDATE ON incidents FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_alerts_updated_at BEFORE UPDATE ON alerts FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_integrations_updated_at BEFORE UPDATE ON integrations FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();