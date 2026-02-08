-- Demo Scenario Seed Data for Priya Shah's UNC Health Distributor Feed Story
-- Complete data to support the exact narrative flow with revenue tracking

-- Update SKUA to be 3L sterile irrigation NaCl as specified
UPDATE inventory_items SET
    name = '3L Sterile Irrigation NaCl',
    description = '3000mL sterile sodium chloride irrigation solution for surgical procedures',
    unit_cost = 28.50,
    is_critical = true
WHERE sku = 'SKUA';

-- Insert Procedure Types with realistic reimbursement values
INSERT INTO procedure_types (id, name, code, department, avg_reimbursement, avg_duration_minutes, critical_supplies) VALUES
('77777777-7777-7777-7777-777777777001', 'Urological Procedures', 'URO-001', 'Urology', 8500.00, 90, ARRAY['SKUA', 'SKUB']),
('77777777-7777-7777-7777-777777777002', 'Complex Urological Cases', 'URO-002', 'Urology', 12000.00, 150, ARRAY['SKUA', 'SKUA-ALT']),
('77777777-7777-7777-7777-777777777003', 'Outpatient Urological Procedures', 'URO-003', 'Urology', 7000.00, 60, ARRAY['SKUA']),
('77777777-7777-7777-7777-777777777004', 'Emergency Urological Surgery', 'URO-004', 'Emergency/Urology', 15000.00, 180, ARRAY['SKUA', 'SKUA-ALT', 'SKUB']);

-- Add demo personas as users
INSERT INTO users (id, email, name, role, department, organization, password_hash, is_active) VALUES
('99999999-9999-9999-9999-999999999001', 'priya.shah@unchhealth.org', 'Priya Shah', 'SupplyChainDirector', 'Supply Chain Operations', 'UNC Health', '$2b$12$demo_hash_priya', true),
('99999999-9999-9999-9999-999999999002', 'periop.manager@unchhealth.org', 'Maria Rodriguez', 'PeriopSupplyManager', 'Perioperative Services', 'UNC Health', '$2b$12$demo_hash_maria', true),
('99999999-9999-9999-9999-999999999003', 'pharmacy.lead@unchhealth.org', 'David Chen', 'PharmacyPurchasingLead', 'Pharmacy Services', 'UNC Health', '$2b$12$demo_hash_david', true),
('99999999-9999-9999-9999-999999999004', 'receiving.lead@unchhealth.org', 'Sarah Kim', 'ReceivingLead', 'Materials Management', 'UNC Health', '$2b$12$demo_hash_sarah', true),
('99999999-9999-9999-9999-999999999005', 'urology.chief@unchhealth.org', 'Dr. Michael Thompson', 'ServiceChief', 'Urology', 'UNC Health', '$2b$12$demo_hash_michael', true),
('99999999-9999-9999-9999-999999999006', 'triangle.rep@medline.com', 'Jennifer Park', 'DistributorRep', 'Account Management', 'Medline Industries', '$2b$12$demo_hash_jennifer', true);

-- Critical SKUA scenario at UNC Chapel Hill - showing low days of cover
UPDATE facility_inventory SET
    current_stock = 6,           -- Very low stock
    par_level = 25,
    daily_usage = 2.4,          -- 2.5 days of cover
    reorder_point = 15,
    location_code = 'OR-3L-A1'
WHERE facility_id = '22222222-2222-2222-2222-222222222001'
  AND item_id = '55555555-5555-5555-5555-555555555001'; -- SKUA

-- Set realistic inventory for alternatives
UPDATE facility_inventory SET
    current_stock = 8,
    daily_usage = 1.8,
    par_level = 20
WHERE facility_id = '22222222-2222-2222-2222-222222222001'
  AND item_id = '55555555-5555-5555-5555-555555555002'; -- SKUA-ALT

-- Insert current IFR calculations showing the crisis
INSERT INTO ifr_calculations (facility_id, item_id, branch_code, branch_on_hand, committed, inbound, allocation_factor, demand_quantity, snapshot_source, calculated_at) VALUES
-- SKUA Critical scenario: IFR = 0.37
('22222222-2222-2222-2222-222222222001', '55555555-5555-5555-5555-555555555001', 'MED-NC-TRI', 15, 42, 20, 0.3, 50, 'branch_snapshot_2024-03-20_07-30', '2024-03-20T07:30:00Z'),

-- SKUB Warning scenario: IFR = 0.58
('22222222-2222-2222-2222-222222222001', '55555555-5555-5555-5555-555555555004', 'MED-NC-TRI', 28, 35, 40, 0.7, 30, 'branch_snapshot_2024-03-20_07-30', '2024-03-20T07:30:00Z');

-- Insert days of cover tracking
INSERT INTO days_of_cover_tracking (facility_id, item_id, current_stock, daily_usage, recorded_at) VALUES
-- SKUA at Chapel Hill - 2.5 days (CRITICAL)
('22222222-2222-2222-2222-222222222001', '55555555-5555-5555-5555-555555555001', 6, 2.4, '2024-03-20T07:30:00Z'),
-- SKUA at Hillsborough - 4.2 days (WARNING)
('22222222-2222-2222-2222-222222222003', '55555555-5555-5555-5555-555555555001', 3, 0.7, '2024-03-20T07:30:00Z'),
-- SKUB at Chapel Hill - 8.1 days (NORMAL)
('22222222-2222-2222-2222-222222222001', '55555555-5555-5555-5555-555555555004', 8, 1.0, '2024-03-20T07:30:00Z');

-- Create the critical alert for SKUA
INSERT INTO alerts (id, alert_type, title, message, severity, status, facility_id, metric_id, created_at, source) VALUES
('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 'immediate_fill_ratio', 'CRITICAL: SKUA IFR Below 0.4 Threshold', 'SKUA (3L Sterile Irrigation NaCl) has IFR of 0.37 at UNC Chapel Hill. Only 9 units available vs demand of 50. Urology procedures at risk.', 'critical', 'active', '22222222-2222-2222-2222-222222222001', 'cccccccc-cccc-cccc-cccc-ccccccccccc7', '2024-03-20T07:35:00Z', 'IFR Monitor');

-- Create revenue impact event for SKUA crisis
INSERT INTO revenue_impact_events (id, alert_id, facility_id, procedure_type_id, procedures_at_risk, avg_reimbursement, resolution_status) VALUES
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', '22222222-2222-2222-2222-222222222001', '77777777-7777-7777-7777-777777777001', 8, 8500.00, 'at_risk');

-- Create role-specific action recommendations
INSERT INTO action_recommendations (id, alert_id, target_role, priority, action_type, title, description, sla_hours, estimated_cost, estimated_revenue_impact, status, assigned_to) VALUES

-- Receiving Lead - Internal lending (highest priority, fastest)
('cccccccc-cccc-cccc-cccc-cccccccccccc', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 'ReceivingLead', 1, 'internal_lending', 'Internal Lending: SKUA from Hillsborough to Chapel Hill', 'Transfer 3 units of SKUA from UNC Hillsborough to Chapel Hill OR. Coordinate with both facilities receiving teams for immediate transfer.', 2, 150.00, 25500.00, 'pending', '99999999-9999-9999-9999-999999999004'),

-- Pharmacy Purchasing Lead - Alternate buy (medium priority)
('dddddddd-dddd-dddd-dddd-dddddddddddd', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 'PharmacyPurchasingLead', 2, 'alternate_buy', 'Emergency Purchase: SKUA-ALT from Cardinal Health', 'Place emergency order for 25 units SKUA-ALT with Cardinal Health. Expedited delivery ETA: Friday 9:00 AM. Unit cost $32.50 vs standard $28.50.', 24, 812.50, 68000.00, 'pending', '99999999-9999-9999-9999-999999999003'),

-- Periop Supply Manager + Service Chief - Case resequencing
('eeeeeeee-eeee-eeee-eeee-eeeeeeeeeeee', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 'PeriopSupplyManager', 3, 'resequence_cases', 'Resequence Urology Cases: Preserve High-Value Procedures', 'Coordinate with Dr. Thompson to resequence Thursday/Friday urology cases. Prioritize complex cases ($12K+ reimbursement) and defer lower-acuity procedures.', 4, 0.00, 36000.00, 'pending', '99999999-9999-9999-9999-999999999002'),

-- Distributor Rep - Escalation
('ffffffff-ffff-ffff-ffff-ffffffffffff', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 'DistributorRep', 4, 'escalation', 'Medline Escalation: Emergency SKUA Allocation', 'Escalate SKUA shortage to Medline Triangle branch management. Request emergency allocation from sister branches or direct manufacturer shipment.', 8, 0.00, 17000.00, 'pending', '99999999-9999-9999-9999-999999999006');

-- Recovery scenario data - Later snapshots showing improvement
INSERT INTO ifr_calculations (facility_id, item_id, branch_code, branch_on_hand, committed, inbound, allocation_factor, demand_quantity, snapshot_source, calculated_at) VALUES
-- SKUA recovery: IFR = 0.92 (after actions)
('22222222-2222-2222-2222-222222222001', '55555555-5555-5555-5555-555555555001', 'MED-NC-TRI', 35, 25, 80, 0.8, 50, 'branch_snapshot_2024-03-21_08-00', '2024-03-21T08:00:00Z');

-- Days of cover improvement
INSERT INTO days_of_cover_tracking (facility_id, item_id, current_stock, daily_usage, recorded_at) VALUES
-- SKUA at Chapel Hill after actions - 4.2 days (improved from 2.5)
('22222222-2222-2222-2222-222222222001', '55555555-5555-5555-5555-555555555001', 10, 2.4, '2024-03-21T08:00:00Z');

-- Add more detailed branch snapshots for the 72-hour timeline
INSERT INTO branch_snapshots (snapshot_date, branch_code, item_id, branch_on_hand, committed, inbound, allocation_factor, next_branch_eta) VALUES
-- March 20 crisis snapshots
('2024-03-20T07:30:00Z', 'MED-NC-TRI', '55555555-5555-5555-5555-555555555001', 15, 42, 20, 0.3, '2024-03-22T08:00:00Z'), -- IFR = 0.37 CRITICAL
('2024-03-20T08:30:00Z', 'MED-NC-TRI', '55555555-5555-5555-5555-555555555001', 14, 45, 20, 0.3, '2024-03-22T08:00:00Z'), -- Getting worse
('2024-03-20T09:30:00Z', 'MED-NC-TRI', '55555555-5555-5555-5555-555555555001', 12, 48, 15, 0.2, '2024-03-25T08:00:00Z'), -- Worst point

-- March 20 afternoon - Actions begin to take effect
('2024-03-20T13:30:00Z', 'MED-NC-TRI', '55555555-5555-5555-5555-555555555001', 12, 45, 60, 0.6, '2024-03-22T08:00:00Z'), -- Emergency inbound
('2024-03-20T16:30:00Z', 'MED-NC-TRI', '55555555-5555-5555-5555-555555555001', 15, 42, 80, 0.7, '2024-03-21T14:00:00Z'), -- Faster ETA

-- March 21 - Recovery
('2024-03-21T08:00:00Z', 'MED-NC-TRI', '55555555-5555-5555-5555-555555555001', 35, 25, 80, 0.8, '2024-03-21T14:00:00Z'), -- IFR = 0.92 RECOVERED
('2024-03-21T12:00:00Z', 'MED-NC-TRI', '55555555-5555-5555-5555-555555555001', 42, 22, 100, 0.9, '2024-03-22T08:00:00Z'), -- Full recovery

-- SKUB comparative data (remains stable)
('2024-03-20T07:30:00Z', 'MED-NC-TRI', '55555555-5555-5555-5555-555555555004', 28, 35, 40, 0.7, '2024-03-23T08:00:00Z'), -- IFR = 0.58 WARNING
('2024-03-20T16:30:00Z', 'MED-NC-TRI', '55555555-5555-5555-5555-555555555004', 30, 32, 50, 0.8, '2024-03-22T08:00:00Z'), -- Improving
('2024-03-21T08:00:00Z', 'MED-NC-TRI', '55555555-5555-5555-5555-555555555004', 32, 28, 60, 0.85, '2024-03-22T08:00:00Z'); -- IFR = 0.85 NORMAL

-- Create distributor feed ingestion log entries
INSERT INTO distributor_feed_ingestion (id, feed_type, distributor_code, file_name, records_processed, records_successful, records_failed, processing_started_at, processing_completed_at, status, summary_stats) VALUES
('12345678-1234-1234-1234-123456789001', 'branch_snapshot', 'MED-NC-TRI', 'medline_branch_snapshot_20240320_0730.csv', 145, 145, 0, '2024-03-20T07:30:15Z', '2024-03-20T07:31:23Z', 'completed', '{"skus_processed": 145, "critical_alerts_generated": 1, "warning_alerts_generated": 2}'),
('12345678-1234-1234-1234-123456789002', 'order_status', 'MED-NC-TRI', 'medline_order_status_20240320_0730.csv', 23, 23, 0, '2024-03-20T07:31:30Z', '2024-03-20T07:32:15Z', 'completed', '{"pos_updated": 23, "backorders_identified": 3}'),
('12345678-1234-1234-1234-123456789003', 'branch_snapshot', 'MED-NC-TRI', 'medline_branch_snapshot_20240321_0800.csv', 145, 145, 0, '2024-03-21T08:00:15Z', '2024-03-21T08:01:18Z', 'completed', '{"skus_processed": 145, "critical_alerts_resolved": 1, "ifr_improvements": 12}');

-- Summary verification queries
\echo 'Demo Scenario Seed Data Summary:'
\echo '================================'

SELECT 'UNC Facilities' as metric, count(*)::text as value FROM healthcare_facilities WHERE system_id = '11111111-1111-1111-1111-111111111001'
UNION ALL
SELECT 'Demo Personas', count(*)::text FROM users WHERE email LIKE '%unchhealth.org' OR email LIKE '%medline.com'
UNION ALL
SELECT 'Procedure Types', count(*)::text FROM procedure_types
UNION ALL
SELECT 'SKUA Current Stock (Chapel Hill)', current_stock::text FROM facility_inventory WHERE facility_id = '22222222-2222-2222-2222-222222222001' AND item_id = '55555555-5555-5555-5555-555555555001'
UNION ALL
SELECT 'SKUA Days of Cover (Chapel Hill)', ROUND(current_stock / daily_usage, 1)::text FROM facility_inventory WHERE facility_id = '22222222-2222-2222-2222-222222222001' AND item_id = '55555555-5555-5555-5555-555555555001'
UNION ALL
SELECT 'Current SKUA IFR', ROUND(ifr, 2)::text FROM ifr_calculations WHERE facility_id = '22222222-2222-2222-2222-222222222001' AND item_id = '55555555-5555-5555-5555-555555555001' ORDER BY calculated_at DESC LIMIT 1
UNION ALL
SELECT 'Revenue at Risk', ('$' || ROUND(total_revenue_at_risk/1000,0)::text || 'K') FROM revenue_impact_events WHERE resolution_status = 'at_risk'
UNION ALL
SELECT 'Action Recommendations', count(*)::text FROM action_recommendations WHERE status = 'pending'
UNION ALL
SELECT 'Branch Snapshots (72h)', count(*)::text FROM branch_snapshots WHERE item_id = '55555555-5555-5555-5555-555555555001' AND snapshot_date >= '2024-03-20T07:30:00Z'
ORDER BY metric;

\echo ''
\echo 'Ready for Demo Scenario:'
\echo '- SKUA IFR crisis detected at 07:30 (IFR = 0.37)'
\echo '- 8 urology procedures at risk ($68K revenue)'
\echo '- 4 role-specific actions recommended'
\echo '- Recovery timeline shows IFR → 0.92 by Friday 08:00'
\echo '- Days of cover improves from 2.5 → 4.2 days'