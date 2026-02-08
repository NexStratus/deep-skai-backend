-- Enhanced NexusAI Backend Database Schema
-- Additional tables for comprehensive supply chain management

-- Extend the base schema with new tables for orders, shipments, and enhanced tracking

-- Purchase Orders (EDI 850)
CREATE TABLE purchase_orders (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    po_number VARCHAR(50) UNIQUE NOT NULL,
    facility_id UUID REFERENCES healthcare_facilities(id),
    supplier_id UUID REFERENCES suppliers(id),
    order_date TIMESTAMP WITH TIME ZONE NOT NULL,
    need_by_date TIMESTAMP WITH TIME ZONE,
    total_amount DECIMAL(12,2),
    status VARCHAR(50) CHECK (status IN ('draft', 'submitted', 'confirmed', 'partial', 'complete', 'cancelled')),
    created_by UUID REFERENCES users(id),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Purchase Order Line Items
CREATE TABLE purchase_order_lines (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    po_id UUID REFERENCES purchase_orders(id) ON DELETE CASCADE,
    item_id UUID REFERENCES inventory_items(id),
    line_number INTEGER,
    qty_ordered INTEGER NOT NULL,
    unit_price DECIMAL(10,2),
    total_price DECIMAL(12,2) GENERATED ALWAYS AS (qty_ordered * unit_price) STORED,
    need_by_date TIMESTAMP WITH TIME ZONE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Order Status/Acknowledgment (EDI 855)
CREATE TABLE order_acknowledgments (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    po_line_id UUID REFERENCES purchase_order_lines(id),
    qty_confirmed INTEGER,
    qty_backordered INTEGER DEFAULT 0,
    promised_eta TIMESTAMP WITH TIME ZONE,
    status_code VARCHAR(10), -- AC (accepted), R (rejected), etc.
    ack_date TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    notes TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Advance Shipment Notices (EDI 856)
CREATE TABLE advance_shipment_notices (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    asn_number VARCHAR(50) UNIQUE NOT NULL,
    po_id UUID REFERENCES purchase_orders(id),
    supplier_id UUID REFERENCES suppliers(id),
    facility_id UUID REFERENCES healthcare_facilities(id),
    carrier VARCHAR(255),
    tracking_number VARCHAR(100),
    ship_date TIMESTAMP WITH TIME ZONE,
    estimated_arrival TIMESTAMP WITH TIME ZONE,
    temperature_min DECIMAL(5,2), -- for cold chain items
    temperature_max DECIMAL(5,2),
    notes TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- ASN Line Items with Tote/Container tracking
CREATE TABLE asn_line_items (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    asn_id UUID REFERENCES advance_shipment_notices(id) ON DELETE CASCADE,
    po_line_id UUID REFERENCES purchase_order_lines(id),
    item_id UUID REFERENCES inventory_items(id),
    tote_id VARCHAR(50),
    qty_shipped INTEGER NOT NULL,
    lot_number VARCHAR(100),
    expiry_date DATE,
    serial_numbers TEXT[], -- array for serialized items
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Distributor Branch Snapshots
CREATE TABLE branch_snapshots (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    snapshot_date TIMESTAMP WITH TIME ZONE NOT NULL,
    branch_code VARCHAR(20) NOT NULL,
    item_id UUID REFERENCES inventory_items(id),
    branch_on_hand INTEGER NOT NULL,
    committed INTEGER DEFAULT 0,
    inbound INTEGER DEFAULT 0,
    allocation_factor DECIMAL(5,4) DEFAULT 1.0, -- 0-1 allocation percentage
    next_branch_eta TIMESTAMP WITH TIME ZONE,
    atp INTEGER GENERATED ALWAYS AS (GREATEST(branch_on_hand - committed, 0) + ROUND(allocation_factor * inbound)) STORED, -- Available to Promise
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    UNIQUE(snapshot_date, branch_code, item_id)
);

-- Enhanced Inventory Items with additional fields
ALTER TABLE inventory_items ADD COLUMN IF NOT EXISTS gtin_di VARCHAR(14); -- Device Identifier from GUDID
ALTER TABLE inventory_items ADD COLUMN IF NOT EXISTS ndc11 VARCHAR(11); -- Normalized NDC
ALTER TABLE inventory_items ADD COLUMN IF NOT EXISTS brand VARCHAR(255);
ALTER TABLE inventory_items ADD COLUMN IF NOT EXISTS catalog_number VARCHAR(100);
ALTER TABLE inventory_items ADD COLUMN IF NOT EXISTS device_id VARCHAR(100); -- GUDID deviceId
ALTER TABLE inventory_items ADD COLUMN IF NOT EXISTS labeler_name VARCHAR(255);
ALTER TABLE inventory_items ADD COLUMN IF NOT EXISTS route VARCHAR(100); -- for drugs
ALTER TABLE inventory_items ADD COLUMN IF NOT EXISTS dosage_form VARCHAR(100); -- for drugs
ALTER TABLE inventory_items ADD COLUMN IF NOT EXISTS strength VARCHAR(100); -- for drugs

-- Enhanced Suppliers with performance metrics as JSONB
ALTER TABLE suppliers ADD COLUMN IF NOT EXISTS performance_metrics JSONB;

-- Recalls table for FDA recall tracking
CREATE TABLE device_recalls (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    recall_number VARCHAR(50) UNIQUE NOT NULL,
    recall_initiation_date DATE,
    classification VARCHAR(20), -- Class I, Class II, Class III
    product_description TEXT,
    brand_name VARCHAR(255),
    manufacturer_name VARCHAR(255),
    reason_for_recall TEXT,
    action VARCHAR(100), -- Remove, Repair, Replace, etc.
    distribution_pattern TEXT,
    quantity_in_commerce VARCHAR(100),
    event_id VARCHAR(20), -- FDA event ID
    status VARCHAR(50),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Drug Shortages table
CREATE TABLE drug_shortages (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    shortage_id VARCHAR(50),
    drug_name VARCHAR(255) NOT NULL,
    strength VARCHAR(100),
    dosage_form VARCHAR(100),
    shortage_status VARCHAR(50), -- Currently in shortage, Resolved, etc.
    shortage_start_date DATE,
    shortage_end_date DATE,
    reason TEXT,
    shortage_stage VARCHAR(50), -- Stage 1, Stage 2, Stage 3
    ndc_numbers TEXT[], -- Array of affected NDCs
    manufacturer VARCHAR(255),
    estimated_resupply_date DATE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- NOAA Weather Events
CREATE TABLE weather_events (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    event_id VARCHAR(50),
    event_type VARCHAR(100), -- Thunderstorm, Winter Storm, Hurricane, etc.
    state VARCHAR(2),
    county_fips VARCHAR(5),
    county_name VARCHAR(100),
    begin_date_time TIMESTAMP WITH TIME ZONE,
    end_date_time TIMESTAMP WITH TIME ZONE,
    magnitude DECIMAL(8,2),
    magnitude_type VARCHAR(20), -- MPH, Inches, etc.
    event_narrative TEXT,
    damage_property DECIMAL(12,2),
    damage_crops DECIMAL(12,2),
    location_geom POINT, -- Spatial point
    source VARCHAR(100) DEFAULT 'NOAA',
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Calculated metrics for immediate fill ratios and alerts
CREATE TABLE calculated_metrics (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    facility_id UUID REFERENCES healthcare_facilities(id),
    item_id UUID REFERENCES inventory_items(id),
    po_line_id UUID REFERENCES purchase_order_lines(id),
    metric_type VARCHAR(50), -- immediate_fill_ratio, days_of_cover, etc.
    metric_value DECIMAL(10,4),
    calculated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    severity VARCHAR(20) CHECK (severity IN ('critical', 'warning', 'normal')),
    context JSONB, -- Store calculation details
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Enhanced facility inventory with additional tracking
ALTER TABLE facility_inventory ADD COLUMN IF NOT EXISTS par_level INTEGER;
ALTER TABLE facility_inventory ADD COLUMN IF NOT EXISTS daily_usage DECIMAL(8,2);
ALTER TABLE facility_inventory ADD COLUMN IF NOT EXISTS days_of_cover DECIMAL(8,2) GENERATED ALWAYS AS (
    CASE
        WHEN daily_usage > 0 THEN current_stock / daily_usage
        ELSE NULL
    END
) STORED;

-- Enhanced integrations configuration
ALTER TABLE integrations ADD COLUMN IF NOT EXISTS source_url VARCHAR(500);
ALTER TABLE integrations ADD COLUMN IF NOT EXISTS file_date TIMESTAMP WITH TIME ZONE;
ALTER TABLE integrations ADD COLUMN IF NOT EXISTS source_last_updated TIMESTAMP WITH TIME ZONE;

-- Indexes for performance
CREATE INDEX idx_po_facility ON purchase_orders(facility_id);
CREATE INDEX idx_po_supplier ON purchase_orders(supplier_id);
CREATE INDEX idx_po_date ON purchase_orders(order_date);
CREATE INDEX idx_po_status ON purchase_orders(status);

CREATE INDEX idx_branch_snapshots_date ON branch_snapshots(snapshot_date);
CREATE INDEX idx_branch_snapshots_item ON branch_snapshots(item_id);
CREATE INDEX idx_branch_snapshots_branch ON branch_snapshots(branch_code);

CREATE INDEX idx_device_recalls_date ON device_recalls(recall_initiation_date);
CREATE INDEX idx_device_recalls_class ON device_recalls(classification);
CREATE INDEX idx_device_recalls_brand ON device_recalls(brand_name);

CREATE INDEX idx_drug_shortages_name ON drug_shortages(drug_name);
CREATE INDEX idx_drug_shortages_status ON drug_shortages(shortage_status);
CREATE INDEX idx_drug_shortages_start ON drug_shortages(shortage_start_date);

CREATE INDEX idx_weather_events_date ON weather_events(begin_date_time);
CREATE INDEX idx_weather_events_type ON weather_events(event_type);
CREATE INDEX idx_weather_events_location ON weather_events USING GIST(location_geom);

CREATE INDEX idx_calculated_metrics_facility ON calculated_metrics(facility_id);
CREATE INDEX idx_calculated_metrics_item ON calculated_metrics(item_id);
CREATE INDEX idx_calculated_metrics_type ON calculated_metrics(metric_type);
CREATE INDEX idx_calculated_metrics_severity ON calculated_metrics(severity);

-- Update triggers for new tables
CREATE TRIGGER update_purchase_orders_updated_at BEFORE UPDATE ON purchase_orders FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_device_recalls_updated_at BEFORE UPDATE ON device_recalls FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_drug_shortages_updated_at BEFORE UPDATE ON drug_shortages FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();