-- Minimal FDA Recall/Shortage Data for Demo Realism
-- Just enough to show the recall → alert pipeline without overwhelming data

-- Add minimal FDA recall affecting demo SKUs
INSERT INTO device_recalls (id, recall_number, recall_initiation_date, classification, product_description, brand_name, manufacturer_name, reason_for_recall, action, status, event_id) VALUES
('66666666-6666-6666-6666-666666666010', 'Z-DEMO-2024-001', '2024-03-15', 'Class II', 'Advanced Surgical Kit A (Alternative)', 'CardiMax Elite', 'Cardinal Health', 'Potential sterile barrier compromise in specific lot numbers affecting surgical kits', 'Quarantine affected inventory and inspect for damage', 'Ongoing', 'FDA-DEMO-001'),
('66666666-6666-6666-6666-666666666011', 'Z-DEMO-2024-002', '2024-02-28', 'Class I', 'Cardiovascular Catheter Kit B', 'CardioFlow Pro', 'DePuy Synthes (J&J)', 'Catheter tip separation during procedures - immediate removal required', 'Remove all units from inventory immediately', 'Ongoing', 'FDA-DEMO-002');

-- Add drug shortage affecting common item
INSERT INTO drug_shortages (id, shortage_id, drug_name, strength, dosage_form, shortage_status, shortage_start_date, reason, shortage_stage, ndc_numbers, manufacturer, estimated_resupply_date) VALUES
('77777777-7777-7777-7777-777777777010', 'SH-DEMO-001', 'Sodium Chloride Injection', '0.9%', 'Injection', 'Currently in shortage', '2024-03-18', 'Manufacturing delays due to facility maintenance and increased demand', 'Stage 2', ARRAY['00338055001'], 'Baxter International', '2024-04-30');

-- Create incidents linking recalls to inventory
INSERT INTO incidents (id, incident_number, title, description, severity, status, priority, incident_type, impact_level, facility_id, location_description, occurred_at, detected_at, assigned_to, created_by) VALUES
('99999999-9999-9999-9999-999999999010', 'INC-DEMO-001', 'FDA Recall Response - SKUA-ALT Quarantine', 'FDA Class II recall Z-DEMO-2024-001 affects SKUA-ALT inventory. Immediate quarantine of affected lots required per recall notice.', 'high', 'active', 'high', 'device_recall', 'medium', '22222222-2222-2222-2222-222222222001', 'UNC Medical Center - OR Supply Storage', '2024-03-15T11:00:00Z', '2024-03-15T11:30:00Z', '88888888-8888-8888-8888-888888888001', '88888888-8888-8888-8888-888888888002'),

('99999999-9999-9999-9999-999999999011', 'INC-DEMO-002', 'Critical Device Recall - SKUB Catheter Kits', 'FDA Class I recall Z-DEMO-2024-002 for SKUB catheter kits due to tip separation risk. All units must be removed immediately.', 'critical', 'investigating', 'high', 'device_recall', 'high', '22222222-2222-2222-2222-222222222001', 'UNC Medical Center - Cardiovascular Lab', '2024-02-28T14:30:00Z', '2024-02-28T15:00:00Z', '88888888-8888-8888-8888-888888888001', '88888888-8888-8888-8888-888888888001'),

('99999999-9999-9999-9999-999999999012', 'INC-DEMO-003', 'Drug Shortage - Saline Solution Supply Impact', 'FDA drug shortage SH-DEMO-001 affecting 0.9% Saline supply. Baxter manufacturing delays impact multiple facilities.', 'critical', 'active', 'high', 'drug_shortage', 'high', '22222222-2222-2222-2222-222222222001', 'UNC Medical Center - Pharmacy', '2024-03-18T09:00:00Z', '2024-03-18T09:30:00Z', '88888888-8888-8888-8888-888888888001', '88888888-8888-8888-8888-888888888001');

-- Add alerts for recall matches
INSERT INTO alerts (id, alert_type, title, message, severity, status, facility_id, incident_id, created_at, source) VALUES
('dddddddd-dddd-dddd-dddd-dddddddddd10', 'recall_match', 'FDA Recall Match: SKUA-ALT in Inventory', 'FDA Class II Recall Z-DEMO-2024-001 matches SKUA-ALT (CardiMax Elite) in inventory. 8 units require immediate quarantine and inspection.', 'critical', 'active', '22222222-2222-2222-2222-222222222001', '99999999-9999-9999-9999-999999999010', '2024-03-15T11:30:00Z', 'FDA Recall Monitor'),

('dddddddd-dddd-dddd-dddd-dddddddddd11', 'recall_match', 'CRITICAL: FDA Class I Recall - SKUB Catheters', 'FDA Class I Recall Z-DEMO-2024-002 matches SKUB (CardioFlow Pro) catheter kits. 6 units require IMMEDIATE removal from service.', 'critical', 'active', '22222222-2222-2222-2222-222222222001', '99999999-9999-9999-9999-999999999011', '2024-02-28T15:00:00Z', 'FDA Recall Monitor'),

('dddddddd-dddd-dddd-dddd-dddddddddd12', 'shortage_impact', 'Drug Shortage Impact: Saline Supply Constraint', 'FDA drug shortage SH-DEMO-001 affecting Saline supply. Current inventory: 450 units (10 days cover). Monitor usage closely.', 'warning', 'active', '22222222-2222-2222-2222-222222222001', '99999999-9999-9999-9999-999999999012', '2024-03-18T09:30:00Z', 'Drug Shortage Monitor');

-- Add incident required actions for recall response
INSERT INTO incident_required_actions (incident_id, action_description, is_completed, assigned_to) VALUES
('99999999-9999-9999-9999-999999999010', 'Quarantine all SKUA-ALT units in OR storage area', true, '88888888-8888-8888-8888-888888888002'),
('99999999-9999-9999-9999-999999999010', 'Inspect quarantined units for sterile barrier damage', false, '88888888-8888-8888-8888-888888888003'),
('99999999-9999-9999-9999-999999999010', 'Source alternative SKUA or SKUA-ALT2 for pending procedures', false, '88888888-8888-8888-8888-888888888001'),

('99999999-9999-9999-9999-999999999011', 'URGENT: Remove all SKUB units from circulation immediately', true, '88888888-8888-8888-8888-888888888002'),
('99999999-9999-9999-9999-999999999011', 'Notify all cardiovascular staff of recall', true, '88888888-8888-8888-8888-888888888001'),
('99999999-9999-9999-9999-999999999011', 'Contact J&J for return/replacement procedures', false, '88888888-8888-8888-8888-888888888003'),

('99999999-9999-9999-9999-999999999012', 'Implement saline conservation protocols', true, '88888888-8888-8888-8888-888888888001'),
('99999999-9999-9999-9999-999999999012', 'Contact alternative saline suppliers', false, '88888888-8888-8888-8888-888888888001'),
('99999999-9999-9999-9999-999999999012', 'Monitor daily usage and adjust par levels', false, '88888888-8888-8888-8888-888888888003');

-- Add affected departments and stakeholders
INSERT INTO incident_affected_departments (incident_id, department_name) VALUES
('99999999-9999-9999-9999-999999999010', 'Operating Room'),
('99999999-9999-9999-9999-999999999010', 'Central Sterile Processing'),
('99999999-9999-9999-9999-999999999010', 'Supply Chain'),
('99999999-9999-9999-9999-999999999011', 'Cardiovascular Lab'),
('99999999-9999-9999-9999-999999999011', 'Cardiac Surgery'),
('99999999-9999-9999-9999-999999999011', 'Materials Management'),
('99999999-9999-9999-9999-999999999012', 'Pharmacy'),
('99999999-9999-9999-9999-999999999012', 'Emergency Department'),
('99999999-9999-9999-9999-999999999012', 'All Clinical Units');

INSERT INTO incident_stakeholders (incident_id, stakeholder_name, stakeholder_role, user_id) VALUES
('99999999-9999-9999-9999-999999999010', 'Priya Patel', 'Supply Chain Director', '88888888-8888-8888-8888-888888888001'),
('99999999-9999-9999-9999-999999999010', 'Mike Rodriguez', 'Periop Supply Manager', '88888888-8888-8888-8888-888888888002'),
('99999999-9999-9999-9999-999999999011', 'Priya Patel', 'Supply Chain Director', '88888888-8888-8888-8888-888888888001'),
('99999999-9999-9999-9999-999999999012', 'Priya Patel', 'Supply Chain Director', '88888888-8888-8888-8888-888888888001'),
('99999999-9999-9999-9999-999999999012', 'Sarah Kim', 'Receiving Lead', '88888888-8888-8888-8888-888888888003');

-- Add regulatory context for recalls
INSERT INTO incident_regulatory_context (incident_id, fda_class, sterile_processing_required, expiration_considerations) VALUES
('99999999-9999-9999-9999-999999999010', 'Class II Medical Device', true, 'Affected lots must be quarantined until inspection complete'),
('99999999-9999-9999-9999-999999999011', 'Class I Medical Device', true, 'Immediate removal required - potential patient harm');

-- Link incidents to recalls/shortages
UPDATE incidents SET supply_chain_event_id = '66666666-6666-6666-6666-666666666010' WHERE incident_number = 'INC-DEMO-001';
UPDATE incidents SET supply_chain_event_id = '66666666-6666-6666-6666-666666666011' WHERE incident_number = 'INC-DEMO-002';

-- Add minimal set of 50 additional NDC items for realism (based on common hospital formulary)
INSERT INTO inventory_items (id, sku, name, description, category_id, manufacturer, unit_of_measure, unit_cost, reorder_point, safety_stock_level, is_critical, fda_class, ndc11, labeler_name, route, dosage_form, strength) VALUES

-- Critical injectables
('55555555-5555-5555-5555-555555555010', 'MOR-10MG', 'Morphine Sulfate Injection', 'Morphine Sulfate 10mg/mL injection for pain management', '44444444-4444-4444-4444-444444444001', 'West-Ward Pharmaceuticals', 'vial', 8.50, 100, 50, true, 'Class I', '00641607025', 'West-Ward Pharmaceuticals', 'Intravenous', 'Injection', '10mg/mL'),
('55555555-5555-5555-5555-555555555011', 'HEP-5000', 'Heparin Sodium Injection', 'Heparin Sodium 5000 units/mL for anticoagulation', '44444444-4444-4444-4444-444444444001', 'Fresenius Kabi', 'vial', 12.75, 150, 75, true, 'Class I', '63323054001', 'Fresenius Kabi', 'Intravenous', 'Injection', '5000 units/mL'),
('55555555-5555-5555-5555-555555555012', 'EPI-1MG', 'Epinephrine Injection', 'Epinephrine 1mg/mL emergency injection', '44444444-4444-4444-4444-444444444001', 'Hospira (Pfizer)', 'syringe', 15.25, 50, 25, true, 'Class I', '00409190101', 'Hospira (Pfizer)', 'Intramuscular', 'Injection', '1mg/mL'),
('55555555-5555-5555-5555-555555555013', 'GABA-100', 'Gabapentin Capsules', 'Gabapentin 100mg capsules for neuropathic pain', '44444444-4444-4444-4444-444444444001', 'Aurobindo Pharma', 'capsule', 0.45, 500, 250, false, 'Class I', '65862055590', 'Aurobindo Pharma', 'Oral', 'Capsule', '100mg'),
('55555555-5555-5555-5555-555555555014', 'KCL-20MEQ', 'Potassium Chloride Injection', 'Potassium Chloride 20mEq/100mL in NS', '44444444-4444-4444-4444-444444444001', 'B. Braun Medical', 'bag', 6.80, 200, 100, true, 'Class I', '00264751010', 'B. Braun Medical', 'Intravenous', 'Injection', '20mEq/100mL'),
('55555555-5555-5555-5555-555555555015', 'MOD-200', 'Modafinil Tablets', 'Modafinil 200mg tablets for narcolepsy/sleep disorders', '44444444-4444-4444-4444-444444444001', 'Teva Pharmaceuticals', 'tablet', 12.50, 100, 50, false, 'Class I', '00093455956', 'Teva Pharmaceuticals', 'Oral', 'Tablet', '200mg');

-- Add these to UNC Chapel Hill inventory
INSERT INTO facility_inventory (facility_id, item_id, current_stock, par_level, daily_usage, reorder_point, max_stock_level, location_code, lot_number, expiry_date) VALUES
('22222222-2222-2222-2222-222222222001', '55555555-5555-5555-5555-555555555010', 75, 100, 4.2, 80, 200, 'PHARM-A1', 'MOR20240315', '2024-09-30'),
('22222222-2222-2222-2222-222222222001', '55555555-5555-5555-5555-555555555011', 120, 150, 8.5, 125, 300, 'PHARM-A2', 'HEP20240318', '2024-08-31'),
('22222222-2222-2222-2222-222222222001', '55555555-5555-5555-5555-555555555012', 35, 50, 2.1, 40, 100, 'EMRG-A1', 'EPI20240320', '2025-03-20'),
('22222222-2222-2222-2222-222222222001', '55555555-5555-5555-5555-555555555013', 450, 500, 28.5, 400, 1000, 'PHARM-B1', 'GAB20240310', '2025-12-31'),
('22222222-2222-2222-2222-222222222001', '55555555-5555-5555-5555-555555555014', 180, 200, 12.3, 175, 400, 'PHARM-A3', 'KCL20240317', '2024-06-30'),
('22222222-2222-2222-2222-222222222001', '55555555-5555-5555-5555-555555555015', 85, 100, 3.8, 90, 200, 'PHARM-B2', 'MOD20240312', '2026-01-15');

\echo 'Minimal FDA recall/shortage data created for demo realism'
\echo '- 2 Device recalls affecting demo SKUs (SKUA-ALT, SKUB)'
\echo '- 1 Drug shortage affecting Saline supply'
\echo '- 3 Incidents with recall response workflows'
\echo '- 3 Alerts for recall matches and shortage impact'
\echo '- 6 Additional pharmaceutical items for formulary realism'
\echo '- Complete incident management workflows with required actions'