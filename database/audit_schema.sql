-- Audit and Observability Schema
-- Comprehensive audit trail with integrity verification

-- Audit Events Table
CREATE TABLE audit_events (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    event_type VARCHAR(100) NOT NULL, -- 'data_ingestion', 'alert_trigger', 'action_recommendation', 'user_action'
    event_subtype VARCHAR(100), -- 'branch_snapshot', 'ifr_alert', 'action_completed', etc.

    -- Source tracking
    user_id UUID REFERENCES users(id),
    session_id VARCHAR(255),
    source_ip INET,
    user_agent TEXT,

    -- Entity references
    facility_id UUID REFERENCES healthcare_facilities(id),
    item_id UUID REFERENCES inventory_items(id),
    alert_id UUID REFERENCES alerts(id),
    incident_id UUID REFERENCES incidents(id),
    action_id UUID REFERENCES action_recommendations(id),

    -- Event details
    event_description TEXT NOT NULL,
    event_data JSONB, -- Flexible data storage

    -- Before/after state for changes
    before_state JSONB,
    after_state JSONB,

    -- Integrity and verification
    data_hash VARCHAR(64), -- SHA-256 hash of critical event data
    previous_event_hash VARCHAR(64), -- Creates audit chain

    -- Metadata
    severity VARCHAR(20) CHECK (severity IN ('info', 'warning', 'error', 'critical')),
    tags TEXT[], -- Searchable tags
    correlation_id UUID, -- Link related events

    -- Timing
    event_timestamp TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    processing_duration_ms INTEGER,

    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- System Metrics Table
CREATE TABLE system_metrics (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    metric_name VARCHAR(100) NOT NULL,
    metric_type VARCHAR(50) NOT NULL, -- 'counter', 'gauge', 'histogram', 'timer'

    -- Metric values
    value_numeric DECIMAL(15,6),
    value_text TEXT,
    value_json JSONB,

    -- Dimensions for grouping/filtering
    facility_id UUID REFERENCES healthcare_facilities(id),
    item_category VARCHAR(100),
    supplier_id UUID REFERENCES suppliers(id),
    user_role VARCHAR(100),

    -- Additional dimensions
    dimensions JSONB, -- Flexible dimension storage

    -- Timing
    recorded_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    time_window_start TIMESTAMP WITH TIME ZONE,
    time_window_end TIMESTAMP WITH TIME ZONE,

    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- API Request Logs
CREATE TABLE api_request_logs (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),

    -- Request details
    method VARCHAR(10) NOT NULL,
    endpoint VARCHAR(500) NOT NULL,
    full_url TEXT,
    query_params JSONB,

    -- Authentication/Authorization
    user_id UUID REFERENCES users(id),
    api_key_id VARCHAR(255),
    session_id VARCHAR(255),

    -- Client info
    source_ip INET,
    user_agent TEXT,
    referer TEXT,

    -- Request/Response
    request_headers JSONB,
    request_body_size INTEGER,
    response_status INTEGER,
    response_headers JSONB,
    response_body_size INTEGER,

    -- Performance
    request_timestamp TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    response_timestamp TIMESTAMP WITH TIME ZONE,
    duration_ms INTEGER,

    -- Error tracking
    error_message TEXT,
    error_stack_trace TEXT,

    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Data Quality Monitoring
CREATE TABLE data_quality_checks (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    check_name VARCHAR(200) NOT NULL,
    check_type VARCHAR(100) NOT NULL, -- 'completeness', 'accuracy', 'consistency', 'timeliness', 'validity'

    -- Scope
    table_name VARCHAR(100),
    column_name VARCHAR(100),
    facility_id UUID REFERENCES healthcare_facilities(id),

    -- Check configuration
    check_query TEXT,
    expected_result JSONB,
    tolerance_threshold DECIMAL(10,6),

    -- Results
    actual_result JSONB,
    passed BOOLEAN,
    score DECIMAL(5,2), -- 0-100 quality score

    -- Issue details
    issue_count INTEGER DEFAULT 0,
    issue_description TEXT,
    sample_issues JSONB, -- Sample records with issues

    -- Timing
    check_timestamp TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    execution_duration_ms INTEGER,

    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Alert Lifecycle Tracking
CREATE TABLE alert_lifecycle (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    alert_id UUID REFERENCES alerts(id) NOT NULL,

    -- Lifecycle events
    event_type VARCHAR(50) NOT NULL, -- 'created', 'acknowledged', 'escalated', 'resolved', 'closed'
    event_timestamp TIMESTAMP WITH TIME ZONE DEFAULT NOW(),

    -- Actor information
    user_id UUID REFERENCES users(id),
    automated_system VARCHAR(100), -- If triggered by system

    -- Event details
    previous_status VARCHAR(50),
    new_status VARCHAR(50),
    event_data JSONB,
    notes TEXT,

    -- SLA tracking
    sla_target_hours INTEGER,
    sla_actual_hours DECIMAL(8,2),
    sla_met BOOLEAN,

    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Performance Baselines
CREATE TABLE performance_baselines (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    metric_name VARCHAR(200) NOT NULL,

    -- Scope
    facility_id UUID REFERENCES healthcare_facilities(id),
    item_category VARCHAR(100),
    time_period VARCHAR(50), -- 'hourly', 'daily', 'weekly', 'monthly'

    -- Baseline values
    baseline_value DECIMAL(15,6),
    min_value DECIMAL(15,6),
    max_value DECIMAL(15,6),
    std_deviation DECIMAL(15,6),
    percentile_95 DECIMAL(15,6),

    -- Metadata
    sample_size INTEGER,
    calculation_method TEXT,

    -- Validity period
    valid_from TIMESTAMP WITH TIME ZONE,
    valid_until TIMESTAMP WITH TIME ZONE,

    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Indexes for performance
CREATE INDEX idx_audit_events_timestamp ON audit_events(event_timestamp);
CREATE INDEX idx_audit_events_type ON audit_events(event_type, event_subtype);
CREATE INDEX idx_audit_events_facility ON audit_events(facility_id);
CREATE INDEX idx_audit_events_user ON audit_events(user_id);
CREATE INDEX idx_audit_events_correlation ON audit_events(correlation_id);
CREATE INDEX idx_audit_events_hash ON audit_events(data_hash);

CREATE INDEX idx_system_metrics_name ON system_metrics(metric_name);
CREATE INDEX idx_system_metrics_recorded ON system_metrics(recorded_at);
CREATE INDEX idx_system_metrics_facility ON system_metrics(facility_id);

CREATE INDEX idx_api_logs_timestamp ON api_request_logs(request_timestamp);
CREATE INDEX idx_api_logs_endpoint ON api_request_logs(endpoint);
CREATE INDEX idx_api_logs_status ON api_request_logs(response_status);
CREATE INDEX idx_api_logs_user ON api_request_logs(user_id);
CREATE INDEX idx_api_logs_duration ON api_request_logs(duration_ms);

CREATE INDEX idx_data_quality_timestamp ON data_quality_checks(check_timestamp);
CREATE INDEX idx_data_quality_table ON data_quality_checks(table_name);
CREATE INDEX idx_data_quality_passed ON data_quality_checks(passed);

CREATE INDEX idx_alert_lifecycle_alert ON alert_lifecycle(alert_id);
CREATE INDEX idx_alert_lifecycle_event ON alert_lifecycle(event_type);
CREATE INDEX idx_alert_lifecycle_timestamp ON alert_lifecycle(event_timestamp);

-- Triggers for updated_at columns
CREATE TRIGGER update_performance_baselines_updated_at BEFORE UPDATE ON performance_baselines FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- Function to generate data integrity hash
CREATE OR REPLACE FUNCTION generate_audit_hash(event_data JSONB, previous_hash VARCHAR(64) DEFAULT NULL)
RETURNS VARCHAR(64) AS $$
DECLARE
    hash_input TEXT;
    data_hash VARCHAR(64);
BEGIN
    -- Create deterministic hash input
    hash_input := COALESCE(previous_hash, '') || '|' || COALESCE(event_data::TEXT, '');

    -- Generate SHA-256 hash (would use actual crypto function in production)
    data_hash := encode(digest(hash_input, 'sha256'), 'hex');

    RETURN data_hash;
END;
$$ LANGUAGE plpgsql;

-- Function to create audit event
CREATE OR REPLACE FUNCTION create_audit_event(
    p_event_type VARCHAR(100),
    p_event_subtype VARCHAR(100),
    p_event_description TEXT,
    p_event_data JSONB DEFAULT NULL,
    p_user_id UUID DEFAULT NULL,
    p_facility_id UUID DEFAULT NULL,
    p_item_id UUID DEFAULT NULL,
    p_alert_id UUID DEFAULT NULL,
    p_severity VARCHAR(20) DEFAULT 'info',
    p_correlation_id UUID DEFAULT NULL
)
RETURNS UUID AS $$
DECLARE
    audit_id UUID;
    previous_hash VARCHAR(64);
    new_hash VARCHAR(64);
BEGIN
    -- Get the last event hash for chain integrity
    SELECT data_hash INTO previous_hash
    FROM audit_events
    ORDER BY created_at DESC
    LIMIT 1;

    -- Generate new hash
    new_hash := generate_audit_hash(p_event_data, previous_hash);

    -- Insert audit event
    INSERT INTO audit_events (
        event_type, event_subtype, event_description, event_data,
        user_id, facility_id, item_id, alert_id,
        severity, correlation_id, data_hash, previous_event_hash
    ) VALUES (
        p_event_type, p_event_subtype, p_event_description, p_event_data,
        p_user_id, p_facility_id, p_item_id, p_alert_id,
        p_severity, p_correlation_id, new_hash, previous_hash
    ) RETURNING id INTO audit_id;

    RETURN audit_id;
END;
$$ LANGUAGE plpgsql;

-- Function to record system metric
CREATE OR REPLACE FUNCTION record_metric(
    p_metric_name VARCHAR(100),
    p_metric_type VARCHAR(50),
    p_value_numeric DECIMAL(15,6) DEFAULT NULL,
    p_value_text TEXT DEFAULT NULL,
    p_dimensions JSONB DEFAULT NULL,
    p_facility_id UUID DEFAULT NULL
)
RETURNS UUID AS $$
DECLARE
    metric_id UUID;
BEGIN
    INSERT INTO system_metrics (
        metric_name, metric_type, value_numeric, value_text,
        dimensions, facility_id
    ) VALUES (
        p_metric_name, p_metric_type, p_value_numeric, p_value_text,
        p_dimensions, p_facility_id
    ) RETURNING id INTO metric_id;

    RETURN metric_id;
END;
$$ LANGUAGE plpgsql;

\echo 'Audit and observability schema created successfully'
\echo '- Comprehensive audit trail with integrity hashing'
\echo '- System metrics collection'
\echo '- API request logging'
\echo '- Data quality monitoring'
\echo '- Alert lifecycle tracking'
\echo '- Performance baseline management'
\echo '- Helper functions for easy audit logging'