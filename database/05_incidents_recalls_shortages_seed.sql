-- Incidents, Recalls, and Drug Shortages Seed Data
-- Based on openFDA device recalls, FDA drug shortages, and supply chain incidents

-- Device Recalls (openFDA patterns)
INSERT INTO device_recalls (id, recall_number, recall_initiation_date, classification, product_description, brand_name, manufacturer_name, reason_for_recall, action, status, event_id) VALUES
('66666666-6666-6666-6666-666666666001', 'Z-1234-2024', '2024-03-15', 'Class II', 'Flexible Video Endoscope', 'EVIS X1', 'Olympus Corporation', 'Software malfunction may cause image distortion during procedures', 'Remove from service for software update', 'Ongoing', 'E123456'),
('66666666-6666-6666-6666-666666666002', 'Z-1235-2024', '2024-03-10', 'Class I', 'Cardiac Surgery Kit', 'DePuy Synthes', 'DePuy Synthes (J&J)', 'Potential contamination of sterile instruments due to packaging defect', 'Remove all affected lots from inventory', 'Ongoing', 'E123457'),
('66666666-6666-6666-6666-666666666003', 'Z-1236-2024', '2024-02-28', 'Class II', 'Disposable Surgical Gloves', 'Cardinal Health', 'Cardinal Health', 'Higher than expected failure rate causing tears during use', 'Replace with alternative product', 'Ongoing', 'E123458'),
('66666666-6666-6666-6666-666666666004', 'Z-1237-2024', '2024-02-20', 'Class III', 'Pulse Oximeter Sensor', 'Nellcor', 'Covidien (Medtronic)', 'Adhesive may cause skin irritation in sensitive patients', 'Monitor patients for adverse reactions', 'Resolved', 'E123459'),
('66666666-6666-6666-6666-666666666005', 'Z-1238-2024', '2024-01-15', 'Class II', 'Ventilator Circuit', 'Covidien', 'Covidien (Medtronic)', 'Humidifier chamber may leak causing inadequate humidification', 'Inspect and replace if damaged', 'Resolved', 'E123460');

-- Drug Shortages (FDA patterns)
INSERT INTO drug_shortages (id, shortage_id, drug_name, strength, dosage_form, shortage_status, shortage_start_date, reason, shortage_stage, ndc_numbers, manufacturer, estimated_resupply_date) VALUES
('77777777-7777-7777-7777-777777777001', 'SH2024001', 'Sodium Chloride Injection', '0.9%', 'Injection', 'Currently in shortage', '2024-03-18', 'Manufacturing delays due to facility upgrade', 'Stage 2', ARRAY['00338055001', '00338055010'], 'Baxter International', '2024-04-30'),
('77777777-7777-7777-7777-777777777002', 'SH2024002', 'Morphine Sulfate Injection', '10mg/mL', 'Injection', 'Currently in shortage', '2024-03-12', 'Raw material shortage from primary supplier', 'Stage 3', ARRAY['00641607025'], 'West-Ward Pharmaceuticals', '2024-05-15'),
('77777777-7777-7777-7777-777777777003', 'SH2024003', 'Heparin Sodium Injection', '5000 units/mL', 'Injection', 'Resolved', '2024-01-20', 'Quality control issues at manufacturing facility', 'Stage 1', ARRAY['63323054001'], 'Fresenius Kabi', '2024-03-01'),
('77777777-7777-7777-7777-777777777004', 'SH2024004', 'Dextrose Injection', '5%', 'Injection', 'Currently in shortage', '2024-02-15', 'Increased demand exceeding production capacity', 'Stage 2', ARRAY['00409771003'], 'Hospira (Pfizer)', '2024-04-15');

-- Users for incident assignment
INSERT INTO users (id, email, name, role, department, organization, password_hash, is_active) VALUES
('88888888-8888-8888-8888-888888888001', 'schen@unchhealth.org', 'Sarah Chen', 'SupplyChainDirector', 'Supply Chain Operations', 'UNC Health', '$2b$12$dummy_hash_1', true),
('88888888-8888-8888-8888-888888888002', 'mrodriguez@unchhealth.org', 'Mike Rodriguez', 'PeriopSupplyManager', 'Perioperative Services', 'UNC Health', '$2b$12$dummy_hash_2', true),
('88888888-8888-8888-8888-888888888003', 'jchen@mountsinai.org', 'Jennifer Chen', 'SupplyChainDirector', 'Supply Chain', 'Mount Sinai Health System', '$2b$12$dummy_hash_3', true),
('88888888-8888-8888-8888-888888888004', 'dkim@cedarssinai.org', 'David Kim', 'ReceivingLead', 'Materials Management', 'Cedars-Sinai Health System', '$2b$12$dummy_hash_4', true);

-- Major Incidents
INSERT INTO incidents (id, incident_number, title, description, severity, status, priority, incident_type, impact_level, facility_id, location_description, occurred_at, detected_at, assigned_to, created_by) VALUES
('99999999-9999-9999-9999-999999999001', 'INC-2024-001', 'Critical Supply Shortage - Cardiac Surgery Kits', 'Critical shortage of sterile cardiac surgery kits (Kit #412) impacting scheduled procedures. Current inventory at 15% of normal levels due to recall and supply disruption.', 'critical', 'active', 'high', 'supply_chain', 'high', '22222222-2222-2222-2222-222222222001', 'UNC Medical Center - Cardiac Surgery Department', '2024-03-20T08:00:00Z', '2024-03-20T08:15:00Z', '88888888-8888-8888-8888-888888888001', '88888888-8888-8888-8888-888888888002'),

('99999999-9999-9999-9999-999999999002', 'INC-2024-002', 'Device Recall - Contaminated Surgical Gloves', 'FDA Class II recall of Cardinal Health surgical gloves due to higher than expected failure rate. 450 units in stock across 3 facilities.', 'high', 'investigating', 'high', 'device_recall', 'medium', '22222222-2222-2222-2222-222222222017', 'Mount Sinai West - OR Complex', '2024-03-10T14:30:00Z', '2024-03-10T15:45:00Z', '88888888-8888-8888-8888-888888888003', '88888888-8888-8888-8888-888888888003'),

('99999999-9999-9999-9999-999999999003', 'INC-2024-003', 'Drug Shortage - Saline Solution', 'Critical shortage of 0.9% Saline injection due to Baxter manufacturing delays. Multiple facilities affected with <50% normal inventory levels.', 'critical', 'active', 'high', 'drug_shortage', 'high', '22222222-2222-2222-2222-222222222001', 'UNC Medical Center - Pharmacy', '2024-03-18T09:00:00Z', '2024-03-18T09:30:00Z', '88888888-8888-8888-8888-888888888001', '88888888-8888-8888-8888-888888888001'),

('99999999-9999-9999-9999-999999999004', 'INC-2024-004', 'Equipment Malfunction - Endoscope Recall', 'Olympus EVIS X1 endoscope recall due to software malfunction. 2 units affected requiring immediate removal from service.', 'high', 'resolved', 'high', 'device_recall', 'medium', '22222222-2222-2222-2222-222222222028', 'Cedars-Sinai Medical Center - GI Lab', '2024-03-15T11:00:00Z', '2024-03-15T11:15:00Z', '88888888-8888-8888-8888-888888888004', '88888888-8888-8888-8888-888888888004'),

('99999999-9999-9999-9999-999999999005', 'INC-2024-005', 'Winter Weather Supply Disruption', 'Severe winter storm affecting transportation routes. Multiple shipments delayed, PPE and fluid deliveries impacted.', 'high', 'investigating', 'medium', 'weather', 'medium', '22222222-2222-2222-2222-222222222002', 'UNC REX Hospital - Receiving Dock', '2024-03-19T16:00:00Z', '2024-03-19T18:00:00Z', '88888888-8888-8888-8888-888888888001', '88888888-8888-8888-8888-888888888002'),

('99999999-9999-9999-9999-999999999006', 'INC-2024-006', 'Quality Alert - Morphine Shortage', 'Critical shortage of Morphine 10mg/mL injection due to raw material shortage. Pain management protocols activated.', 'critical', 'active', 'high', 'drug_shortage', 'high', '22222222-2222-2222-2222-222222222019', 'Mount Sinai Beth Israel - Pharmacy', '2024-03-12T07:30:00Z', '2024-03-12T08:00:00Z', '88888888-8888-8888-8888-888888888003', '88888888-8888-8888-8888-888888888003');

-- Incident Clinical Impact
INSERT INTO incident_clinical_impact (incident_id, procedures_at_risk, estimated_impact_duration_hours) VALUES
('99999999-9999-9999-9999-999999999001', 12, 48),
('99999999-9999-9999-9999-999999999002', 25, 72),
('99999999-9999-9999-9999-999999999003', 45, 96),
('99999999-9999-9999-9999-999999999004', 8, 24),
('99999999-9999-9999-9999-999999999006', 30, 120);

-- Incident Affected Departments
INSERT INTO incident_affected_departments (incident_id, department_name) VALUES
('99999999-9999-9999-9999-999999999001', 'Cardiac Surgery'),
('99999999-9999-9999-9999-999999999001', 'Central Sterile Processing'),
('99999999-9999-9999-9999-999999999002', 'Operating Room'),
('99999999-9999-9999-9999-999999999002', 'Supply Chain'),
('99999999-9999-9999-9999-999999999003', 'Pharmacy'),
('99999999-9999-9999-9999-999999999003', 'Emergency Department'),
('99999999-9999-9999-9999-999999999003', 'Medical/Surgical Units'),
('99999999-9999-9999-9999-999999999004', 'Gastroenterology'),
('99999999-9999-9999-9999-999999999004', 'Endoscopy'),
('99999999-9999-9999-9999-999999999005', 'Receiving'),
('99999999-9999-9999-9999-999999999005', 'Materials Management'),
('99999999-9999-9999-9999-999999999006', 'Pain Management'),
('99999999-9999-9999-9999-999999999006', 'ICU'),
('99999999-9999-9999-9999-999999999006', 'Emergency Department');

-- Incident Financial Impact
INSERT INTO incident_financial_impact (incident_id, reimbursement_risk, calculation_breakdown, procedure_count, average_reimbursement, delay_probability, value_based_penalties, denial_risk, overtime_costs, vendor_penalties, total_system_risk) VALUES
('99999999-9999-9999-9999-999999999001', 180000.00, '3 cardiac procedures × $60,000 avg reimbursement × 100% delay risk', 3, 60000.00, 1.0, 20000.00, 10000.00, 25000.00, 15000.00, 250000.00),
('99999999-9999-9999-9999-999999999002', 125000.00, '5 procedures × $25,000 avg × 100% recall impact', 5, 25000.00, 1.0, 0.00, 5000.00, 15000.00, 8000.00, 153000.00),
('99999999-9999-9999-9999-999999999003', 315000.00, '15 procedures × $21,000 avg × 100% shortage impact', 15, 21000.00, 1.0, 35000.00, 25000.00, 40000.00, 0.00, 415000.00),
('99999999-9999-9999-9999-999999999006', 450000.00, '10 procedures × $45,000 avg × 100% shortage impact', 10, 45000.00, 1.0, 50000.00, 30000.00, 35000.00, 0.00, 565000.00);

-- Incident Regulatory Context
INSERT INTO incident_regulatory_context (incident_id, fda_class, sterile_processing_required, expiration_considerations) VALUES
('99999999-9999-9999-9999-999999999001', 'Class II Medical Device', true, 'Remaining kits expire in 25 days, new supply delayed'),
('99999999-9999-9999-9999-999999999002', 'Class I Medical Device', false, 'Recalled product must be quarantined, alternative sourcing required'),
('99999999-9999-9999-9999-999999999004', 'Class II Medical Device', true, 'Equipment requires software update and re-validation before use');

-- Incident Data Sources
INSERT INTO incident_data_sources (incident_id, source_type, source_name, last_updated, data_quality) VALUES
('99999999-9999-9999-9999-999999999001', 'primary', 'Oracle SCM - Inventory_Levels', '2024-03-20T06:12:00Z', 'high'),
('99999999-9999-9999-9999-999999999001', 'secondary', 'Epic - OR_Schedule', '2024-03-20T06:12:00Z', 'high'),
('99999999-9999-9999-9999-999999999002', 'primary', 'FDA Recall Database', '2024-03-10T15:30:00Z', 'high'),
('99999999-9999-9999-9999-999999999002', 'secondary', 'Supplier Portal - Cardinal Health', '2024-03-10T16:00:00Z', 'medium'),
('99999999-9999-9999-9999-999999999003', 'primary', 'FDA Drug Shortage Database', '2024-03-18T09:00:00Z', 'high'),
('99999999-9999-9999-9999-999999999003', 'secondary', 'Baxter Supplier Portal', '2024-03-18T10:30:00Z', 'medium');

-- Incident Required Actions
INSERT INTO incident_required_actions (incident_id, action_description, is_completed, assigned_to) VALUES
('99999999-9999-9999-9999-999999999001', 'Contact alternative suppliers for emergency cardiac kit supply', false, '88888888-8888-8888-8888-888888888001'),
('99999999-9999-9999-9999-999999999001', 'Notify CMO and cardiac surgery team of supply constraint', true, '88888888-8888-8888-8888-888888888002'),
('99999999-9999-9999-9999-999999999001', 'Review emergency protocol for critical supply shortages', false, '88888888-8888-8888-8888-888888888001'),
('99999999-9999-9999-9999-999999999002', 'Quarantine all affected glove lots', true, '88888888-8888-8888-8888-888888888003'),
('99999999-9999-9999-9999-999999999002', 'Source alternative surgical gloves from backup supplier', false, '88888888-8888-8888-8888-888888888003'),
('99999999-9999-9999-9999-999999999003', 'Implement saline conservation protocols', true, '88888888-8888-8888-8888-888888888001'),
('99999999-9999-9999-9999-999999999003', 'Contact Fresenius Kabi for emergency supply', false, '88888888-8888-8888-8888-888888888001');

-- Incident Stakeholders
INSERT INTO incident_stakeholders (incident_id, stakeholder_name, stakeholder_role, user_id) VALUES
('99999999-9999-9999-9999-999999999001', 'Sarah Chen', 'Supply Chain Director', '88888888-8888-8888-8888-888888888001'),
('99999999-9999-9999-9999-999999999001', 'Mike Rodriguez', 'Periop Supply Manager', '88888888-8888-8888-8888-888888888002'),
('99999999-9999-9999-9999-999999999002', 'Jennifer Chen', 'Supply Chain Director', '88888888-8888-8888-8888-888888888003'),
('99999999-9999-9999-9999-999999999003', 'Sarah Chen', 'Supply Chain Director', '88888888-8888-8888-8888-888888888001'),
('99999999-9999-9999-9999-999999999004', 'David Kim', 'Receiving Lead', '88888888-8888-8888-8888-888888888004');

-- Link incidents to device recalls where applicable
UPDATE incidents SET supply_chain_event_id = (SELECT id FROM device_recalls WHERE recall_number = 'Z-1235-2024') WHERE incident_number = 'INC-2024-001';
UPDATE incidents SET supply_chain_event_id = (SELECT id FROM device_recalls WHERE recall_number = 'Z-1236-2024') WHERE incident_number = 'INC-2024-002';
UPDATE incidents SET supply_chain_event_id = (SELECT id FROM device_recalls WHERE recall_number = 'Z-1234-2024') WHERE incident_number = 'INC-2024-004';

-- Summary:
-- 5 Device Recalls (Class I-III with varying severity)
-- 4 Drug Shortages (current and resolved)
-- 6 Major Incidents covering recall responses, shortages, weather disruption
-- Comprehensive incident data with clinical, financial, regulatory impact
-- Linked to real items in inventory and facilities
-- Action items and stakeholder assignments for realistic workflow