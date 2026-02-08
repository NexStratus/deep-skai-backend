-- Revenue Tracking and Demo Enhancement Schema
-- Supports financial impact calculation and recovery tracking

-- Revenue Impact Configuration
CREATE TABLE procedure_types (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name VARCHAR(255) NOT NULL,
    code VARCHAR(50) UNIQUE NOT NULL,
    department VARCHAR(100),
    avg_reimbursement DECIMAL(10,2) NOT NULL,
    avg_duration_minutes INTEGER,
    critical_supplies TEXT[], -- Array of critical item SKUs
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Revenue Impact Events
CREATE TABLE revenue_impact_events (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    incident_id UUID REFERENCES incidents(id),
    alert_id UUID REFERENCES alerts(id),
    facility_id UUID REFERENCES healthcare_facilities(id),
    procedure_type_id UUID REFERENCES procedure_types(id),

    -- Risk calculation
    procedures_at_risk INTEGER NOT NULL,
    avg_reimbursement DECIMAL(10,2) NOT NULL,
    total_revenue_at_risk DECIMAL(12,2) GENERATED ALWAYS AS (procedures_at_risk * avg_reimbursement) STORED,

    -- Outcome tracking
    procedures_delayed INTEGER DEFAULT 0,
    procedures_cancelled INTEGER DEFAULT 0,
    procedures_preserved INTEGER DEFAULT 0,
    revenue_lost DECIMAL(12,2) DEFAULT 0,
    revenue_recovered DECIMAL(12,2) DEFAULT 0,

    -- Timeline
    risk_identified_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    actions_completed_at TIMESTAMP WITH TIME ZONE,
    resolution_status VARCHAR(50) CHECK (resolution_status IN ('at_risk', 'mitigated', 'partially_resolved', 'fully_resolved', 'loss_realized')),

    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Action Recommendations by Role
CREATE TABLE action_recommendations (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    alert_id UUID REFERENCES alerts(id),
    incident_id UUID REFERENCES incidents(id),

    -- Role targeting
    target_role VARCHAR(100) NOT NULL, -- matches user roles
    priority INTEGER NOT NULL, -- 1 = highest priority

    -- Action details
    action_type VARCHAR(100) NOT NULL, -- 'internal_lending', 'alternate_buy', 'resequence_cases', 'escalation'
    title VARCHAR(255) NOT NULL,
    description TEXT NOT NULL,
    sla_hours INTEGER, -- Service level agreement
    estimated_cost DECIMAL(10,2),
    estimated_revenue_impact DECIMAL(10,2),

    -- Status tracking
    status VARCHAR(50) DEFAULT 'pending' CHECK (status IN ('pending', 'in_progress', 'completed', 'cancelled', 'expired')),
    assigned_to UUID REFERENCES users(id),
    started_at TIMESTAMP WITH TIME ZONE,
    completed_at TIMESTAMP WITH TIME ZONE,
    notes TEXT,

    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Enhanced IFR Calculations Table
CREATE TABLE ifr_calculations (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    facility_id UUID REFERENCES healthcare_facilities(id),
    item_id UUID REFERENCES inventory_items(id),
    branch_code VARCHAR(50),

    -- Source data
    branch_on_hand INTEGER NOT NULL,
    committed INTEGER NOT NULL,
    inbound INTEGER NOT NULL,
    allocation_factor DECIMAL(5,4) NOT NULL,
    demand_quantity INTEGER NOT NULL,

    -- Calculated values
    atp INTEGER GENERATED ALWAYS AS (GREATEST(branch_on_hand - committed, 0) + ROUND(allocation_factor * inbound)) STORED,
    ifr DECIMAL(8,4) GENERATED ALWAYS AS (
        CASE
            WHEN demand_quantity > 0 THEN
                (GREATEST(branch_on_hand - committed, 0) + allocation_factor * inbound) / demand_quantity::DECIMAL
            ELSE NULL
        END
    ) STORED,

    -- Risk classification
    risk_level VARCHAR(20) GENERATED ALWAYS AS (
        CASE
            WHEN demand_quantity > 0 AND (GREATEST(branch_on_hand - committed, 0) + allocation_factor * inbound) / demand_quantity::DECIMAL < 0.4 THEN 'CRITICAL'
            WHEN demand_quantity > 0 AND (GREATEST(branch_on_hand - committed, 0) + allocation_factor * inbound) / demand_quantity::DECIMAL < 0.7 THEN 'WARNING'
            ELSE 'NORMAL'
        END
    ) STORED,

    calculated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    snapshot_source VARCHAR(255), -- Reference to source data

    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Days of Cover Tracking
CREATE TABLE days_of_cover_tracking (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    facility_id UUID REFERENCES healthcare_facilities(id),
    item_id UUID REFERENCES inventory_items(id),

    current_stock INTEGER NOT NULL,
    daily_usage DECIMAL(8,2) NOT NULL,
    days_of_cover DECIMAL(8,2) GENERATED ALWAYS AS (
        CASE
            WHEN daily_usage > 0 THEN current_stock / daily_usage
            ELSE NULL
        END
    ) STORED,

    risk_level VARCHAR(20) GENERATED ALWAYS AS (
        CASE
            WHEN daily_usage > 0 AND current_stock / daily_usage <= 2.5 THEN 'CRITICAL'
            WHEN daily_usage > 0 AND current_stock / daily_usage <= 7.0 THEN 'WARNING'
            ELSE 'NORMAL'
        END
    ) STORED,

    recorded_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Distributor Feed Ingestion Log
CREATE TABLE distributor_feed_ingestion (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    feed_type VARCHAR(100) NOT NULL, -- 'branch_snapshot', 'order_status', 'asn_update'
    distributor_code VARCHAR(50) NOT NULL,
    file_name VARCHAR(255),

    records_processed INTEGER,
    records_successful INTEGER,
    records_failed INTEGER,

    processing_started_at TIMESTAMP WITH TIME ZONE,
    processing_completed_at TIMESTAMP WITH TIME ZONE,
    status VARCHAR(50) CHECK (status IN ('processing', 'completed', 'failed', 'partial')),

    error_details JSONB,
    summary_stats JSONB,

    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Indexes for performance
CREATE INDEX idx_revenue_impact_facility ON revenue_impact_events(facility_id);
CREATE INDEX idx_revenue_impact_incident ON revenue_impact_events(incident_id);
CREATE INDEX idx_revenue_impact_status ON revenue_impact_events(resolution_status);

CREATE INDEX idx_action_recommendations_role ON action_recommendations(target_role);
CREATE INDEX idx_action_recommendations_status ON action_recommendations(status);
CREATE INDEX idx_action_recommendations_alert ON action_recommendations(alert_id);

CREATE INDEX idx_ifr_calculations_facility_item ON ifr_calculations(facility_id, item_id);
CREATE INDEX idx_ifr_calculations_risk ON ifr_calculations(risk_level);
CREATE INDEX idx_ifr_calculations_calculated_at ON ifr_calculations(calculated_at);

CREATE INDEX idx_days_cover_facility_item ON days_of_cover_tracking(facility_id, item_id);
CREATE INDEX idx_days_cover_risk ON days_of_cover_tracking(risk_level);
CREATE INDEX idx_days_cover_recorded ON days_of_cover_tracking(recorded_at);

-- Triggers for updated_at
CREATE TRIGGER update_revenue_impact_events_updated_at BEFORE UPDATE ON revenue_impact_events FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_action_recommendations_updated_at BEFORE UPDATE ON action_recommendations FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();