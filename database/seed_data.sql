-- Seed Data for NexusAI Backend Database
-- Based on data from the nexusai-demo frontend application

-- Insert Healthcare Systems
INSERT INTO healthcare_systems (id, name, description) VALUES
('550e8400-e29b-41d4-a716-446655440001', 'Mount Sinai Health System', 'Large integrated health system in New York'),
('550e8400-e29b-41d4-a716-446655440002', 'Cedars-Sinai Health System', 'Leading healthcare system in Los Angeles'),
('550e8400-e29b-41d4-a716-446655440003', 'UNC Health', 'Academic medical center and health system in North Carolina');

-- Insert Healthcare Facilities (based on healthcare_facilities.json)
INSERT INTO healthcare_facilities (id, system_id, name, type, location, city, state) VALUES
('550e8400-e29b-41d4-a716-446655440011', '550e8400-e29b-41d4-a716-446655440001', 'The Mount Sinai Hospital', 'hospital', POINT(-73.9536, 40.7894), 'New York', 'NY'),
('550e8400-e29b-41d4-a716-446655440012', '550e8400-e29b-41d4-a716-446655440001', 'Mount Sinai West', 'hospital', POINT(-73.9872, 40.7691), 'New York', 'NY'),
('550e8400-e29b-41d4-a716-446655440013', '550e8400-e29b-41d4-a716-446655440001', 'Mount Sinai Morningside', 'hospital', POINT(-73.9636, 40.8051), 'New York', 'NY'),
('550e8400-e29b-41d4-a716-446655440014', '550e8400-e29b-41d4-a716-446655440001', 'Mount Sinai Beth Israel', 'hospital', POINT(-73.9857, 40.7364), 'New York', 'NY'),
('550e8400-e29b-41d4-a716-446655440015', '550e8400-e29b-41d4-a716-446655440001', 'Mount Sinai Brooklyn', 'hospital', POINT(-73.9442, 40.6892), 'Brooklyn', 'NY'),
('550e8400-e29b-41d4-a716-446655440016', '550e8400-e29b-41d4-a716-446655440001', 'Mount Sinai Queens', 'hospital', POINT(-73.8144, 40.7282), 'Queens', 'NY'),
('550e8400-e29b-41d4-a716-446655440021', '550e8400-e29b-41d4-a716-446655440002', 'Cedars-Sinai Medical Center', 'hospital', POINT(-118.3751, 34.0754), 'Los Angeles', 'CA'),
('550e8400-e29b-41d4-a716-446655440022', '550e8400-e29b-41d4-a716-446655440002', 'Cedars-Sinai Marina del Rey', 'hospital', POINT(-118.4540, 33.9806), 'Marina del Rey', 'CA'),
('550e8400-e29b-41d4-a716-446655440031', '550e8400-e29b-41d4-a716-446655440003', 'UNC Medical Center', 'hospital', POINT(-79.0193, 35.9049), 'Chapel Hill', 'NC');

-- Insert Users (based on auth.ts)
INSERT INTO users (id, email, name, role, department, organization) VALUES
('550e8400-e29b-41d4-a716-446655440101', 'schen@unchhealth.org', 'Sarah Chen', 'SupplyChainDirector', 'Supply Chain Operations', 'UNC Health'),
('550e8400-e29b-41d4-a716-446655440102', 'mrodriguez@unchhealth.org', 'Mike Rodriguez', 'PeriopSupplyManager', 'Perioperative Services', 'UNC Health'),
('550e8400-e29b-41d4-a716-446655440103', 'ethompson@unchhealth.org', 'Emma Thompson', 'PharmacyPurchasingLead', 'Pharmacy Services', 'UNC Health'),
('550e8400-e29b-41d4-a716-446655440104', 'dkim@unchhealth.org', 'David Kim', 'ReceivingLead', 'Materials Management', 'UNC Health'),
('550e8400-e29b-41d4-a716-446655440105', 'lwang@unchhealth.org', 'Dr. Lisa Wang', 'ServiceChief', 'Clinical Services', 'UNC Health'),
('550e8400-e29b-41d4-a716-446655440106', 'jtorres@medline.com', 'Jason Torres', 'DistributorRep', 'Account Management', 'Medline Industries');

-- Insert Suppliers
INSERT INTO suppliers (id, name, type, performance_score, on_time_delivery_rate, order_accuracy_rate, lead_time_variance) VALUES
('550e8400-e29b-41d4-a716-446655440201', 'Global Health Supplies', 'distributor', 92.0, 99.0, 98.0, 2),
('550e8400-e29b-41d4-a716-446655440202', 'MedSource Inc.', 'manufacturer', 71.0, 85.0, 96.0, 12),
('550e8400-e29b-41d4-a716-446655440203', 'Reliant Medical', 'distributor', 88.0, 95.0, 99.0, 4),
('550e8400-e29b-41d4-a716-446655440204', 'Cardinal Health', 'distributor', 95.0, 98.0, 97.0, 3),
('550e8400-e29b-41d4-a716-446655440205', 'Medline Industries', 'distributor', 89.0, 96.0, 98.0, 5);

-- Insert Inventory Categories
INSERT INTO inventory_categories (id, name, description) VALUES
('550e8400-e29b-41d4-a716-446655440301', 'Surgical Supplies', 'Equipment and supplies for surgical procedures'),
('550e8400-e29b-41d4-a716-446655440302', 'Anesthesia', 'Anesthesia equipment and medications'),
('550e8400-e29b-41d4-a716-446655440303', 'PPE', 'Personal protective equipment'),
('550e8400-e29b-41d4-a716-446655440304', 'Implants', 'Medical implants and devices'),
('550e8400-e29b-41d4-a716-446655440305', 'Pharmacy', 'Pharmaceutical supplies'),
('550e8400-e29b-41d4-a716-446655440306', 'General Surgery', 'General surgical equipment');

-- Insert Inventory Items
INSERT INTO inventory_items (id, sku, name, category_id, unit_cost, reorder_point, safety_stock_level, is_critical, fda_class) VALUES
('550e8400-e29b-41d4-a716-446655440401', 'KIT-412', 'Cardiac Surgery Kit', '550e8400-e29b-41d4-a716-446655440301', 1250.00, 25, 10, true, 'Class II'),
('550e8400-e29b-41d4-a716-446655440402', 'CAT-789', 'Urinary Catheter', '550e8400-e29b-41d4-a716-446655440301', 12.50, 100, 50, false, 'Class II'),
('550e8400-e29b-41d4-a716-446655440403', 'GLV-N95', 'N95 Mask', '550e8400-e29b-41d4-a716-446655440303', 2.25, 1000, 500, true, 'Class I'),
('550e8400-e29b-41d4-a716-446655440404', 'SAL-500', 'Saline Solution 500ml', '550e8400-e29b-41d4-a716-446655440305', 3.75, 200, 100, true, 'Class I'),
('550e8400-e29b-41d4-a716-446655440405', 'SYR-10', 'Disposable Syringe 10ml', '550e8400-e29b-41d4-a716-446655440306', 0.85, 500, 250, false, 'Class I');

-- Insert System Metrics
INSERT INTO system_metrics (id, metric_name, metric_key, description, unit, category, threshold_critical, threshold_warning) VALUES
('550e8400-e29b-41d4-a716-446655440501', 'Supply Availability', 'supply_availability', 'Percentage of critical medical supplies currently available', '%', 'supply', 85.0, 90.0),
('550e8400-e29b-41d4-a716-446655440502', 'Transport Status', 'transport_status', 'Percentage of delivery routes operational', '%', 'transport', 40.0, 60.0),
('550e8400-e29b-41d4-a716-446655440503', 'Weather Alerts', 'weather_alerts', 'Number of active weather alerts', 'alerts', 'weather', 5.0, 3.0),
('550e8400-e29b-41d4-a716-446655440504', 'Response Time', 'response_time', 'Average response time to disruptions', 'hours', 'response', 4.0, 2.5);

-- Insert Supply Chain Events (based on supply_chain_events.json)
INSERT INTO supply_chain_events (id, name, description, event_type, severity, location, affected_region, start_date, source) VALUES
('550e8400-e29b-41d4-a716-446655440601', 'Baxter Plant Closure (2017)', 'Baxter IV plant closure due to flooding', 'supplier_disruption', 90, POINT(-66.5916, 18.2181), 'Puerto Rico', '2017-09-20T00:00:00Z', 'FDA Alert'),
('550e8400-e29b-41d4-a716-446655440602', 'Winter Storm Alert', 'Severe winter storm affecting Northeast', 'weather', 75, POINT(-77.6413, 43.1566), 'Rochester, NY region', '2024-03-19T00:00:00Z', 'National Weather Service');

-- Insert Incidents (based on incidents.ts)
INSERT INTO incidents (id, incident_number, title, description, severity, status, priority, incident_type, impact_level, facility_id, location_description, occurred_at, assigned_to, created_by) VALUES
('550e8400-e29b-41d4-a716-446655440701', 'INC-001', 'Critical Supply Shortage - Cardiac Surgery Kits', 'Critical shortage of sterile cardiac surgery kits (Kit #412) impacting scheduled procedures. Current inventory at 15% of normal levels.', 'critical', 'active', 'high', 'supply_chain', 'high', '550e8400-e29b-41d4-a716-446655440012', 'Mount Sinai West – Cardiac Surgery', '2024-03-20T08:00:00Z', '550e8400-e29b-41d4-a716-446655440101', '550e8400-e29b-41d4-a716-446655440101');

-- Insert incident clinical impact
INSERT INTO incident_clinical_impact (incident_id, procedures_at_risk, estimated_impact_duration_hours) VALUES
('550e8400-e29b-41d4-a716-446655440701', 12, 48);

-- Insert incident affected departments
INSERT INTO incident_affected_departments (incident_id, department_name) VALUES
('550e8400-e29b-41d4-a716-446655440701', 'Cardiac Surgery'),
('550e8400-e29b-41d4-a716-446655440701', 'Central Sterile');

-- Insert incident patient acuity
INSERT INTO incident_patient_acuity (incident_id, acuity_level) VALUES
('550e8400-e29b-41d4-a716-446655440701', 'High'),
('550e8400-e29b-41d4-a716-446655440701', 'Medium');

-- Insert incident financial impact
INSERT INTO incident_financial_impact (incident_id, reimbursement_risk, calculation_breakdown, procedure_count, average_reimbursement, delay_probability, value_based_penalties, denial_risk, overtime_costs, vendor_penalties, total_system_risk) VALUES
('550e8400-e29b-41d4-a716-446655440701', 180000.00, '3 procedures × $60,000 avg reimbursement × 100% risk (1 emergent case at higher rate)', 3, 60000.00, 1.0, 20000.00, 10000.00, 25000.00, 15000.00, 250000.00);

-- Insert incident regulatory context
INSERT INTO incident_regulatory_context (incident_id, fda_class, sterile_processing_required, expiration_considerations) VALUES
('550e8400-e29b-41d4-a716-446655440701', 'Class II Medical Device', true, 'Kits expire in 14 days, current batch expires in 8 days');

-- Insert incident compliance requirements
INSERT INTO incident_compliance_requirements (incident_id, requirement_description) VALUES
('550e8400-e29b-41d4-a716-446655440701', 'FDA 510(k) clearance'),
('550e8400-e29b-41d4-a716-446655440701', 'Sterile processing validation'),
('550e8400-e29b-41d4-a716-446655440701', 'Cross-facility transfer protocol');

-- Insert incident data sources
INSERT INTO incident_data_sources (incident_id, source_type, source_name, last_updated, data_quality) VALUES
('550e8400-e29b-41d4-a716-446655440701', 'primary', 'Oracle SCM - Inventory_Levels table', '2024-03-20T06:12:00Z', 'high'),
('550e8400-e29b-41d4-a716-446655440701', 'secondary', 'Epic Surgical Scheduler - OR_Bookings', '2024-03-20T06:12:00Z', 'high'),
('550e8400-e29b-41d4-a716-446655440701', 'secondary', 'Vendor Portal - Shipment_Status', '2024-03-20T06:12:00Z', 'high');

-- Insert incident escalation protocol
INSERT INTO incident_escalation_protocols (incident_id, escalation_level, time_to_escalate_hours) VALUES
('550e8400-e29b-41d4-a716-446655440701', 2, 12);

-- Insert incident required actions
INSERT INTO incident_required_actions (incident_id, action_description, assigned_to) VALUES
('550e8400-e29b-41d4-a716-446655440701', 'Notify Chief Medical Officer', '550e8400-e29b-41d4-a716-446655440101'),
('550e8400-e29b-41d4-a716-446655440701', 'Contact backup suppliers', '550e8400-e29b-41d4-a716-446655440102'),
('550e8400-e29b-41d4-a716-446655440701', 'Review emergency protocols', '550e8400-e29b-41d4-a716-446655440105');

-- Insert incident stakeholders
INSERT INTO incident_stakeholders (incident_id, stakeholder_name, stakeholder_role, user_id) VALUES
('550e8400-e29b-41d4-a716-446655440701', 'Sarah Chen', 'Supply Chain Director', '550e8400-e29b-41d4-a716-446655440101'),
('550e8400-e29b-41d4-a716-446655440701', 'Dr. Lisa Wang', 'Service Chief', '550e8400-e29b-41d4-a716-446655440105');

-- Insert incident affected systems
INSERT INTO incident_affected_systems (incident_id, system_name) VALUES
('550e8400-e29b-41d4-a716-446655440701', 'Inventory Management'),
('550e8400-e29b-41d4-a716-446655440701', 'Surgery Scheduling');

-- Insert Alerts (based on KpiContext.tsx)
INSERT INTO alerts (id, alert_type, title, message, severity, status, facility_id, created_by) VALUES
('550e8400-e29b-41d4-a716-446655440801', 'winter_storm_warning', 'Severe Winter Storm Warning', 'Severe winter storm approaching Rochester - 12-18 inches of snow expected', 'critical', 'active', '550e8400-e29b-41d4-a716-446655440031', '550e8400-e29b-41d4-a716-446655440101'),
('550e8400-e29b-41d4-a716-446655440802', 'transport_disruption', 'Transport Route Closure', 'I-90 closure between Buffalo and Syracuse - alternative routes needed', 'critical', 'active', '550e8400-e29b-41d4-a716-446655440031', '550e8400-e29b-41d4-a716-446655440101'),
('550e8400-e29b-41d4-a716-446655440803', 'airport_delays', 'Airport Cargo Delays', 'Rochester airport experiencing delays - cargo flights impacted', 'warning', 'active', '550e8400-e29b-41d4-a716-446655440031', '550e8400-e29b-41d4-a716-446655440101');

-- Insert Integrations (based on DataIntegrationsView.tsx)
INSERT INTO integrations (id, name, integration_type, connection_type, status, vendor, api_version, sync_frequency, data_quality_score, record_count, last_sync) VALUES
('550e8400-e29b-41d4-a716-446655440901', 'Oracle SCM', 'inventory', 'api', 'active', 'Oracle', 'v2.1', 'Every 15 minutes', 98.5, 156789, '2024-03-20T10:30:00Z'),
('550e8400-e29b-41d4-a716-446655440902', 'Epic EHR', 'clinical', 'api', 'active', 'Epic Systems', 'v3.0', 'Real-time', 97.2, 892341, '2024-03-20T10:32:00Z'),
('550e8400-e29b-41d4-a716-446655440903', 'Medline Vendor Portal', 'supplier', 'api', 'warning', 'Medline', 'v1.5', 'Hourly', 85.7, 23456, '2024-03-20T09:15:00Z'),
('550e8400-e29b-41d4-a716-446655440904', 'Weather Service API', 'analytics', 'api', 'active', 'NOAA', 'v2.0', 'Every 30 minutes', 99.1, 1245, '2024-03-20T10:00:00Z');

-- Insert Metric Readings (current KPI values)
INSERT INTO metric_readings (metric_id, facility_id, value, status, recorded_at, source) VALUES
('550e8400-e29b-41d4-a716-446655440501', '550e8400-e29b-41d4-a716-446655440031', 85.0, 'critical', '2024-03-20T10:30:00Z', 'Oracle SCM'),
('550e8400-e29b-41d4-a716-446655440502', '550e8400-e29b-41d4-a716-446655440031', 32.0, 'critical', '2024-03-20T10:30:00Z', 'Transportation API'),
('550e8400-e29b-41d4-a716-446655440503', '550e8400-e29b-41d4-a716-446655440031', 3.0, 'warning', '2024-03-20T10:30:00Z', 'Weather Service API'),
('550e8400-e29b-41d4-a716-446655440504', '550e8400-e29b-41d4-a716-446655440031', 2.3, 'normal', '2024-03-20T10:30:00Z', 'Internal Monitoring');

-- Insert Facility Inventory
INSERT INTO facility_inventory (facility_id, item_id, current_stock, reorder_point, max_stock_level, location_code) VALUES
('550e8400-e29b-41d4-a716-446655440012', '550e8400-e29b-41d4-a716-446655440401', 4, 25, 50, 'A-12-3'), -- Cardiac Surgery Kits - critically low
('550e8400-e29b-41d4-a716-446655440012', '550e8400-e29b-41d4-a716-446655440402', 150, 100, 300, 'B-5-1'), -- Catheters
('550e8400-e29b-41d4-a716-446655440012', '550e8400-e29b-41d4-a716-446655440403', 2500, 1000, 5000, 'C-1-1'), -- N95 Masks
('550e8400-e29b-41d4-a716-446655440012', '550e8400-e29b-41d4-a716-446655440404', 180, 200, 500, 'D-3-2'), -- Saline Solution - below reorder
('550e8400-e29b-41d4-a716-446655440012', '550e8400-e29b-41d4-a716-446655440405', 750, 500, 1000, 'E-2-1'); -- Syringes

-- Additional seed data for more realistic scenarios
INSERT INTO incidents (id, incident_number, title, description, severity, status, priority, incident_type, impact_level, facility_id, location_description, occurred_at, assigned_to, created_by) VALUES
('550e8400-e29b-41d4-a716-446655440702', 'INC-002', 'Delayed Shipment - PPE Supplies', 'Expected PPE shipment delayed due to weather conditions affecting primary supplier route', 'high', 'investigating', 'high', 'supply_chain', 'medium', '550e8400-e29b-41d4-a716-446655440011', 'Mount Sinai Main - Emergency Department', '2024-03-20T14:30:00Z', '550e8400-e29b-41d4-a716-446655440102', '550e8400-e29b-41d4-a716-446655440103'),
('550e8400-e29b-41d4-a716-446655440703', 'INC-003', 'Quality Alert - Contaminated Batch', 'Quality control detected potential contamination in surgical glove batch SG-2024-0315', 'critical', 'active', 'high', 'quality', 'high', '550e8400-e29b-41d4-a716-446655440021', 'Cedars-Sinai Medical Center - OR Suite', '2024-03-19T09:15:00Z', '550e8400-e29b-41d4-a716-446655440105', '550e8400-e29b-41d4-a716-446655440104');