-- Demo-Focused Seed Data for Priya's UNC Health Distributor Feed Story
-- Must-haves only: UNC facilities, 4 distributors, demo SKUs, IFR scenarios

-- Clean slate for demo focus
TRUNCATE TABLE healthcare_systems CASCADE;
TRUNCATE TABLE healthcare_facilities CASCADE;
TRUNCATE TABLE suppliers CASCADE;
TRUNCATE TABLE inventory_items CASCADE;
TRUNCATE TABLE facility_inventory CASCADE;
TRUNCATE TABLE purchase_orders CASCADE;
TRUNCATE TABLE branch_snapshots CASCADE;
TRUNCATE TABLE alerts CASCADE;
TRUNCATE TABLE users CASCADE;

-- Healthcare System (UNC Health focus)
INSERT INTO healthcare_systems (id, name, description) VALUES
('11111111-1111-1111-1111-111111111001', 'UNC Health', 'Academic medical center and integrated health system serving North Carolina');

-- Focused UNC Facilities (Chapel Hill, Hillsborough + realism)
INSERT INTO healthcare_facilities (id, system_id, name, type, address, city, state, zip_code, location, capacity) VALUES
('22222222-2222-2222-2222-222222222001', '11111111-1111-1111-1111-111111111001', 'UNC Medical Center', 'hospital', '101 Manning Dr', 'Chapel Hill', 'NC', '27514', POINT(-79.0193, 35.9049), 804),
('22222222-2222-2222-2222-222222222003', '11111111-1111-1111-1111-111111111001', 'UNC Hospitals Hillsborough Campus', 'hospital', '420 Waterstone Dr', 'Hillsborough', 'NC', '27278', POINT(-79.1031, 36.0754), 74),
('22222222-2222-2222-2222-222222222002', '11111111-1111-1111-1111-111111111001', 'UNC REX Hospital', 'hospital', '4420 Lake Boone Trail', 'Raleigh', 'NC', '27607', POINT(-78.7047, 35.8279), 665),
('22222222-2222-2222-2222-222222222004', '11111111-1111-1111-1111-111111111001', 'UNC Nash Health Care', 'hospital', '2460 Curtis Ellis Dr', 'Rocky Mount', 'NC', '27804', POINT(-77.8136, 35.9382), 353),
('22222222-2222-2222-2222-222222222005', '11111111-1111-1111-1111-111111111001', 'UNC Johnston Health Clayton', 'hospital', '46 Hospital Dr', 'Clayton', 'NC', '27520', POINT(-78.4608, 35.6504), 146);

-- Key Distributors with JSONB Performance Metrics
INSERT INTO suppliers (id, name, type, contact_email, contact_phone, website, performance_score, on_time_delivery_rate, order_accuracy_rate, lead_time_variance, performance_metrics, is_active) VALUES
('33333333-3333-3333-3333-333333333001', 'Medline Industries (Triangle Branch)', 'distributor', 'triangle@medline.com', '1-919-555-0100', 'https://www.medline.com', 94.5, 96.2, 98.1, 3, '{"avg_lead_time_days": 2, "fill_rate_pct": 96.2, "contract_compliance": 94.5, "quality_score": 97.8, "branch_code": "MED-NC-TRI", "service_territory": "Research Triangle", "warehouse_location": "RTP, NC"}', true),

('33333333-3333-3333-3333-333333333002', 'Cardinal Health', 'distributor', 'customer.service@cardinalhealth.com', '1-614-757-5000', 'https://www.cardinalhealth.com', 96.1, 97.8, 97.3, 2, '{"avg_lead_time_days": 1, "fill_rate_pct": 97.8, "contract_compliance": 96.1, "quality_score": 98.5, "branch_code": "CAR-NC-001", "service_territory": "North Carolina", "warehouse_location": "Charlotte, NC"}', true),

('33333333-3333-3333-3333-333333333003', 'Owens & Minor', 'distributor', 'info@owens-minor.com', '1-804-723-7000', 'https://www.owens-minor.com', 91.7, 94.3, 96.8, 4, '{"avg_lead_time_days": 3, "fill_rate_pct": 94.3, "contract_compliance": 91.7, "quality_score": 95.2, "branch_code": "OWM-NC-001", "service_territory": "Eastern NC", "warehouse_location": "Greensboro, NC"}', true),

('33333333-3333-3333-3333-333333333004', 'McKesson Corporation', 'distributor', 'customer.support@mckesson.com', '1-214-952-5000', 'https://www.mckesson.com', 93.8, 95.7, 97.9, 3, '{"avg_lead_time_days": 2, "fill_rate_pct": 95.7, "contract_compliance": 93.8, "quality_score": 96.9, "branch_code": "MCK-NC-001", "service_territory": "Central NC", "warehouse_location": "Durham, NC"}', true);

-- Demo SKUs with Synthetic GUDID/NDC Fields
INSERT INTO inventory_categories (id, name, description) VALUES
('44444444-4444-4444-4444-444444444001', 'Surgical Supplies', 'Primary surgical instruments and supplies'),
('44444444-4444-4444-4444-444444444002', 'Alternative Surgical', 'Alternative surgical products for substitution'),
('44444444-4444-4444-4444-444444444003', 'Cardiovascular', 'Specialized cardiovascular devices');

INSERT INTO inventory_items (id, sku, name, description, category_id, manufacturer, unit_of_measure, unit_cost, reorder_point, safety_stock_level, is_critical, fda_class, gtin_di, catalog_number, device_id, labeler_name, brand, ndc11) VALUES

-- Primary Demo SKU
('55555555-5555-5555-5555-555555555001', 'SKUA', 'Advanced Surgical Kit A', 'Primary advanced surgical instrument kit with specialized tools for complex procedures', '44444444-4444-4444-4444-444444444001', 'Medline Industries', 'kit', 425.00, 50, 25, true, 'Class II', '00643169100001', 'ASK-A-2024', 'M100001234', 'Medline Industries', 'SurgiMax Pro', NULL),

-- Alternative SKUs for substitution scenarios
('55555555-5555-5555-5555-555555555002', 'SKUA-ALT', 'Advanced Surgical Kit A (Alternative)', 'Alternative version of SKUA from different manufacturer', '44444444-4444-4444-4444-444444444002', 'Cardinal Health', 'kit', 450.00, 40, 20, true, 'Class II', '00643169100002', 'ASK-A-ALT-24', 'C100002345', 'Cardinal Health', 'CardiMax Elite', NULL),

('55555555-5555-5555-5555-555555555003', 'SKUA-ALT2', 'Advanced Surgical Kit A (Alternative 2)', 'Second alternative for SKUA with enhanced features', '44444444-4444-4444-4444-444444444002', 'Owens & Minor', 'kit', 475.00, 30, 15, true, 'Class II', '00643169100003', 'ASK-A-ENH-24', 'O100003456', 'Owens & Minor', 'O&M Precision', NULL),

-- Secondary Demo SKU (different product category)
('55555555-5555-5555-5555-555555555004', 'SKUB', 'Cardiovascular Catheter Kit B', 'Specialized catheter kit for cardiovascular procedures', '44444444-4444-4444-4444-444444444003', 'Johnson & Johnson', 'kit', 850.00, 25, 12, true, 'Class III', '00643169200001', 'CCK-B-2024', 'J200001234', 'DePuy Synthes (J&J)', 'CardioFlow Pro', NULL),

-- Additional items for realism (with NDC codes for drugs/fluids)
('55555555-5555-5555-5555-555555555005', 'SAL-500', 'Saline Solution 500mL', '0.9% Sodium Chloride Injection USP', '44444444-4444-4444-4444-444444444001', 'Baxter International', 'bag', 3.75, 500, 250, true, 'Class I', NULL, 'SAL-500-09', NULL, 'Baxter International', 'Baxter', '00338055001'),

('55555555-5555-5555-5555-555555555006', 'GLV-N95', 'N95 Respirator Mask', 'NIOSH-approved N95 particulate respirator', '44444444-4444-4444-4444-444444444001', '3M Healthcare', 'box', 45.00, 100, 50, true, 'Class I', NULL, 'N95-1860', NULL, '3M Healthcare', '3M', NULL);

-- Users for Demo
INSERT INTO users (id, email, name, role, department, organization, password_hash, is_active) VALUES
('88888888-8888-8888-8888-888888888001', 'priya.patel@unchhealth.org', 'Priya Patel', 'SupplyChainDirector', 'Supply Chain Operations', 'UNC Health', '$2b$12$demo_hash_1', true),
('88888888-8888-8888-8888-888888888002', 'mike.rodriguez@unchhealth.org', 'Mike Rodriguez', 'PeriopSupplyManager', 'Perioperative Services', 'UNC Health', '$2b$12$demo_hash_2', true),
('88888888-8888-8888-8888-888888888003', 'sarah.kim@unchhealth.org', 'Sarah Kim', 'ReceivingLead', 'Materials Management', 'UNC Health', '$2b$12$demo_hash_3', true);

-- Facility Inventory for Demo SKUs (powers "days of cover")
INSERT INTO facility_inventory (facility_id, item_id, current_stock, par_level, daily_usage, reorder_point, max_stock_level, location_code, lot_number, expiry_date) VALUES

-- UNC Chapel Hill - Primary Demo Items
('22222222-2222-2222-2222-222222222001', '55555555-5555-5555-5555-555555555001', 18, 50, 3.2, 40, 100, 'OR-A1-1', 'SKUA-20240315', '2024-12-31'), -- SKUA - 5.6 days cover
('22222222-2222-2222-2222-222222222001', '55555555-5555-5555-5555-555555555002', 8, 40, 2.1, 30, 80, 'OR-A1-2', 'SKUAALT-20240310', '2024-11-30'), -- SKUA-ALT - 3.8 days cover
('22222222-2222-2222-2222-222222222001', '55555555-5555-5555-5555-555555555003', 12, 30, 1.8, 25, 60, 'OR-A1-3', 'SKUAALT2-20240312', '2024-10-31'), -- SKUA-ALT2 - 6.7 days cover
('22222222-2222-2222-2222-222222222001', '55555555-5555-5555-5555-555555555004', 6, 25, 1.1, 20, 50, 'CV-B2-1', 'SKUB-20240318', '2025-06-30'), -- SKUB - 5.5 days cover
('22222222-2222-2222-2222-222222222001', '55555555-5555-5555-5555-555555555005', 450, 800, 45.0, 600, 1600, 'FL-D3-1', 'SAL-20240320', '2024-08-15'), -- Saline - 10 days cover
('22222222-2222-2222-2222-222222222001', '55555555-5555-5555-5555-555555555006', 2800, 5000, 125.0, 4000, 10000, 'PPE-C1-1', 'N95-20240319', '2025-01-15'), -- N95 - 22.4 days cover

-- UNC Hillsborough - Smaller facility
('22222222-2222-2222-2222-222222222003', '55555555-5555-5555-5555-555555555001', 4, 15, 0.8, 12, 30, 'OR-H1-1', 'SKUA-20240316', '2024-12-31'), -- SKUA - 5 days cover
('22222222-2222-2222-2222-222222222003', '55555555-5555-5555-5555-555555555004', 2, 8, 0.3, 6, 16, 'CV-H2-1', 'SKUB-20240317', '2025-06-30'), -- SKUB - 6.7 days cover
('22222222-2222-2222-2222-222222222003', '55555555-5555-5555-5555-555555555005', 95, 150, 8.5, 120, 300, 'FL-H3-1', 'SAL-20240318', '2024-08-15'), -- Saline - 11.2 days cover

-- UNC REX - Medium facility
('22222222-2222-2222-2222-222222222002', '55555555-5555-5555-5555-555555555001', 32, 45, 2.8, 35, 90, 'OR-R1-1', 'SKUA-20240314', '2024-12-31'), -- SKUA - 11.4 days cover
('22222222-2222-2222-2222-222222222002', '55555555-5555-5555-5555-555555555004', 14, 20, 1.0, 16, 40, 'CV-R2-1', 'SKUB-20240315', '2025-06-30'), -- SKUB - 14 days cover
('22222222-2222-2222-2222-222222222002', '55555555-5555-5555-5555-555555555005', 720, 900, 38.5, 750, 1800, 'FL-R3-1', 'SAL-20240317', '2024-08-15'); -- Saline - 18.7 days cover

-- 90 Days of Purchase Orders (Recent focus for IFR scenarios)
INSERT INTO purchase_orders (id, po_number, facility_id, supplier_id, order_date, need_by_date, total_amount, status, created_by) VALUES

-- Recent Critical IFR Scenario Orders
('eeeeeeee-eeee-eeee-eeee-eeeeeeeeeeee', 'PO-UNC-CH-2024-035', '22222222-2222-2222-2222-222222222001', '33333333-3333-3333-3333-333333333001', '2024-03-18T09:00:00Z', '2024-03-22T08:00:00Z', 21250.00, 'confirmed', '88888888-8888-8888-8888-888888888001'),
('eeeeeeee-eeee-eeee-eeee-eeeeeeeeeee1', 'PO-UNC-CH-2024-036', '22222222-2222-2222-2222-222222222001', '33333333-3333-3333-3333-333333333002', '2024-03-19T14:30:00Z', '2024-03-25T08:00:00Z', 18950.00, 'submitted', '88888888-8888-8888-8888-888888888001'),
('eeeeeeee-eeee-eeee-eeee-eeeeeeeeeee2', 'PO-UNC-HB-2024-012', '22222222-2222-2222-2222-222222222003', '33333333-3333-3333-3333-333333333003', '2024-03-20T11:15:00Z', '2024-03-26T08:00:00Z', 8500.00, 'submitted', '88888888-8888-8888-8888-888888888002'),

-- Historical orders for trending
('eeeeeeee-eeee-eeee-eeee-eeeeeeeeeee3', 'PO-UNC-CH-2024-030', '22222222-2222-2222-2222-222222222001', '33333333-3333-3333-3333-333333333001', '2024-02-15T10:00:00Z', '2024-02-25T08:00:00Z', 31500.00, 'complete', '88888888-8888-8888-8888-888888888001'),
('eeeeeeee-eeee-eeee-eeee-eeeeeeeeeee4', 'PO-UNC-CH-2024-031', '22222222-2222-2222-2222-222222222001', '33333333-3333-3333-3333-333333333002', '2024-02-28T13:30:00Z', '2024-03-08T08:00:00Z', 24750.00, 'complete', '88888888-8888-8888-8888-888888888001'),
('eeeeeeee-eeee-eeee-eeee-eeeeeeeeeee5', 'PO-UNC-REX-2024-018', '22222222-2222-2222-2222-222222222002', '33333333-3333-3333-3333-333333333004', '2024-03-01T09:45:00Z', '2024-03-12T08:00:00Z', 19850.00, 'complete', '88888888-8888-8888-8888-888888888003');

-- Purchase Order Lines for IFR Calculations
INSERT INTO purchase_order_lines (po_id, item_id, line_number, qty_ordered, unit_price, need_by_date) VALUES

-- Critical IFR Scenario: SKUA demand vs. availability
('eeeeeeee-eeee-eeee-eeee-eeeeeeeeeeee', '55555555-5555-5555-5555-555555555001', 1, 50, 425.00, '2024-03-22T08:00:00Z'), -- This will trigger IFR < 0.4

-- Warning IFR Scenario: SKUB demand
('eeeeeeee-eeee-eeee-eeee-eeeeeeeeeee1', '55555555-5555-5555-5555-555555555004', 1, 15, 850.00, '2024-03-25T08:00:00Z'), -- This will be IFR 0.4-0.7

-- Normal scenario
('eeeeeeee-eeee-eeee-eeee-eeeeeeeeeee2', '55555555-5555-5555-5555-555555555005', 1, 200, 3.75, '2024-03-26T08:00:00Z'), -- Saline - should be normal

-- Historical completed orders
('eeeeeeee-eeee-eeee-eeee-eeeeeeeeeee3', '55555555-5555-5555-5555-555555555001', 1, 40, 425.00, '2024-02-25T08:00:00Z'),
('eeeeeeee-eeee-eeee-eeee-eeeeeeeeeee3', '55555555-5555-5555-5555-555555555006', 2, 500, 45.00, '2024-02-25T08:00:00Z'),
('eeeeeeee-eeee-eeee-eeee-eeeeeeeeeee4', '55555555-5555-5555-5555-555555555002', 1, 25, 450.00, '2024-03-08T08:00:00Z'),
('eeeeeeee-eeee-eeee-eeee-eeeeeeeeeee5', '55555555-5555-5555-5555-555555555004', 1, 20, 850.00, '2024-03-12T08:00:00Z');

-- Order Acknowledgments showing the IFR problem
INSERT INTO order_acknowledgments (po_line_id, qty_confirmed, qty_backordered, promised_eta, status_code, ack_date, notes) VALUES
-- Critical shortage acknowledgment
((SELECT id FROM purchase_order_lines WHERE po_id = 'eeeeeeee-eeee-eeee-eeee-eeeeeeeeeeee' AND line_number = 1), 12, 38, '2024-04-15T08:00:00Z', 'BP', '2024-03-18T16:30:00Z', 'Manufacturing constraint - limited availability'),

-- Warning level acknowledgment
((SELECT id FROM purchase_order_lines WHERE po_id = 'eeeeeeee-eeee-eeee-eeee-eeeeeeeeeee1' AND line_number = 1), 8, 7, '2024-03-30T08:00:00Z', 'BP', '2024-03-19T18:45:00Z', 'Partial availability - balance on 1 week delay'),

-- Normal acknowledgment
((SELECT id FROM purchase_order_lines WHERE po_id = 'eeeeeeee-eeee-eeee-eeee-eeeeeeeeeee2' AND line_number = 1), 200, 0, '2024-03-25T08:00:00Z', 'AC', '2024-03-20T14:20:00Z', 'Full quantity confirmed'),

-- Historical successful acknowledgments
((SELECT id FROM purchase_order_lines WHERE po_id = 'eeeeeeee-eeee-eeee-eeee-eeeeeeeeeee3' AND line_number = 1), 40, 0, '2024-02-24T08:00:00Z', 'AC', '2024-02-15T15:30:00Z', 'Order confirmed'),
((SELECT id FROM purchase_order_lines WHERE po_id = 'eeeeeeee-eeee-eeee-eeee-eeeeeeeeeee4' AND line_number = 1), 25, 0, '2024-03-07T08:00:00Z', 'AC', '2024-02-28T17:15:00Z', 'Order confirmed');

-- 72-Hour Branch Snapshots (Hourly) - Showing IFR Crash and Recovery
-- This is the key data that drives Priya's demo story
INSERT INTO branch_snapshots (snapshot_date, branch_code, item_id, branch_on_hand, committed, inbound, allocation_factor, next_branch_eta) VALUES

-- SKUA Branch Snapshots - 72 hours showing crisis and recovery
-- March 18th - Normal operations (before crisis)
('2024-03-18T08:00:00Z', 'MED-NC-TRI', '55555555-5555-5555-5555-555555555001', 75, 25, 100, 0.8, '2024-03-20T08:00:00Z'),
('2024-03-18T09:00:00Z', 'MED-NC-TRI', '55555555-5555-5555-5555-555555555001', 73, 28, 100, 0.8, '2024-03-20T08:00:00Z'),
('2024-03-18T10:00:00Z', 'MED-NC-TRI', '55555555-5555-5555-5555-555555555001', 71, 32, 100, 0.8, '2024-03-20T08:00:00Z'),
('2024-03-18T11:00:00Z', 'MED-NC-TRI', '55555555-5555-5555-5555-555555555001', 68, 35, 100, 0.8, '2024-03-20T08:00:00Z'),
('2024-03-18T12:00:00Z', 'MED-NC-TRI', '55555555-5555-5555-5555-555555555001', 65, 40, 100, 0.8, '2024-03-20T08:00:00Z'),

-- March 18th afternoon - Crisis begins (large order commitment)
('2024-03-18T13:00:00Z', 'MED-NC-TRI', '55555555-5555-5555-5555-555555555001', 62, 45, 100, 0.8, '2024-03-20T08:00:00Z'),
('2024-03-18T14:00:00Z', 'MED-NC-TRI', '55555555-5555-5555-5555-555555555001', 58, 50, 100, 0.8, '2024-03-20T08:00:00Z'),
('2024-03-18T15:00:00Z', 'MED-NC-TRI', '55555555-5555-5555-5555-555555555001', 54, 55, 100, 0.8, '2024-03-20T08:00:00Z'),
('2024-03-18T16:00:00Z', 'MED-NC-TRI', '55555555-5555-5555-5555-555555555001', 48, 60, 80, 0.6, '2024-03-22T08:00:00Z'), -- ATP drops
('2024-03-18T17:00:00Z', 'MED-NC-TRI', '55555555-5555-5555-5555-555555555001', 42, 65, 80, 0.6, '2024-03-22T08:00:00Z'),
('2024-03-18T18:00:00Z', 'MED-NC-TRI', '55555555-5555-5555-5555-555555555001', 35, 70, 60, 0.4, '2024-03-25T08:00:00Z'), -- Crisis deepens

-- March 19th - Crisis Peak (IFR < 0.4)
('2024-03-19T08:00:00Z', 'MED-NC-TRI', '55555555-5555-5555-5555-555555555001', 28, 75, 60, 0.3, '2024-03-25T08:00:00Z'),
('2024-03-19T09:00:00Z', 'MED-NC-TRI', '55555555-5555-5555-5555-555555555001', 22, 80, 40, 0.2, '2024-03-28T08:00:00Z'), -- CRITICAL
('2024-03-19T10:00:00Z', 'MED-NC-TRI', '55555555-5555-5555-5555-555555555001', 18, 82, 40, 0.2, '2024-03-28T08:00:00Z'), -- CRITICAL
('2024-03-19T11:00:00Z', 'MED-NC-TRI', '55555555-5555-5555-5555-555555555001', 15, 85, 20, 0.1, '2024-03-30T08:00:00Z'), -- WORST POINT
('2024-03-19T12:00:00Z', 'MED-NC-TRI', '55555555-5555-5555-5555-555555555001', 12, 88, 20, 0.1, '2024-03-30T08:00:00Z'), -- CRISIS PEAK

-- March 19th afternoon - Recovery begins (emergency supply located)
('2024-03-19T13:00:00Z', 'MED-NC-TRI', '55555555-5555-5555-5555-555555555001', 12, 85, 150, 0.6, '2024-03-22T08:00:00Z'), -- Inbound increase
('2024-03-19T14:00:00Z', 'MED-NC-TRI', '55555555-5555-5555-5555-555555555001', 12, 82, 150, 0.7, '2024-03-22T08:00:00Z'),
('2024-03-19T15:00:00Z', 'MED-NC-TRI', '55555555-5555-5555-5555-555555555001', 15, 78, 200, 0.8, '2024-03-21T08:00:00Z'), -- Faster ETA
('2024-03-19T16:00:00Z', 'MED-NC-TRI', '55555555-5555-5555-5555-555555555001', 18, 75, 200, 0.8, '2024-03-21T08:00:00Z'),

-- March 20th - Recovery continues
('2024-03-20T08:00:00Z', 'MED-NC-TRI', '55555555-5555-5555-5555-555555555001', 25, 70, 250, 0.9, '2024-03-21T08:00:00Z'), -- Receiving shipment
('2024-03-20T09:00:00Z', 'MED-NC-TRI', '55555555-5555-5555-5555-555555555001', 35, 65, 250, 0.9, '2024-03-21T08:00:00Z'), -- Stock replenishment
('2024-03-20T10:00:00Z', 'MED-NC-TRI', '55555555-5555-5555-5555-555555555001', 45, 60, 300, 0.9, '2024-03-21T08:00:00Z'), -- IFR improving
('2024-03-20T11:00:00Z', 'MED-NC-TRI', '55555555-5555-5555-5555-555555555001', 58, 55, 300, 0.9, '2024-03-21T08:00:00Z'), -- Back above critical
('2024-03-20T12:00:00Z', 'MED-NC-TRI', '55555555-5555-5555-5555-555555555001', 72, 48, 350, 0.9, '2024-03-21T08:00:00Z'); -- Recovery complete

-- SKUB Branch Snapshots - Stable with minor fluctuations
INSERT INTO branch_snapshots (snapshot_date, branch_code, item_id, branch_on_hand, committed, inbound, allocation_factor, next_branch_eta) VALUES
('2024-03-18T08:00:00Z', 'MED-NC-TRI', '55555555-5555-5555-5555-555555555004', 45, 15, 80, 0.8, '2024-03-22T08:00:00Z'),
('2024-03-18T12:00:00Z', 'MED-NC-TRI', '55555555-5555-5555-5555-555555555004', 42, 18, 80, 0.8, '2024-03-22T08:00:00Z'),
('2024-03-18T16:00:00Z', 'MED-NC-TRI', '55555555-5555-5555-5555-555555555004', 38, 22, 60, 0.7, '2024-03-23T08:00:00Z'),
('2024-03-19T08:00:00Z', 'MED-NC-TRI', '55555555-5555-5555-5555-555555555004', 35, 25, 60, 0.7, '2024-03-23T08:00:00Z'),
('2024-03-19T12:00:00Z', 'MED-NC-TRI', '55555555-5555-5555-5555-555555555004', 32, 28, 40, 0.6, '2024-03-25T08:00:00Z'), -- Warning level
('2024-03-19T16:00:00Z', 'MED-NC-TRI', '55555555-5555-5555-5555-555555555004', 30, 30, 40, 0.6, '2024-03-25T08:00:00Z'),
('2024-03-20T08:00:00Z', 'MED-NC-TRI', '55555555-5555-5555-5555-555555555004', 28, 32, 60, 0.7, '2024-03-24T08:00:00Z'),
('2024-03-20T12:00:00Z', 'MED-NC-TRI', '55555555-5555-5555-5555-555555555004', 26, 35, 80, 0.8, '2024-03-23T08:00:00Z'); -- Improving

-- System Metrics for IFR Tracking
INSERT INTO system_metrics (id, metric_name, metric_key, description, unit, category, threshold_critical, threshold_warning, is_active) VALUES
('cccccccc-cccc-cccc-cccc-ccccccccccc7', 'Immediate Fill Ratio', 'immediate_fill_ratio', 'Ratio of available inventory to pending order quantity', 'ratio', 'supply', 0.4, 0.7, true),
('cccccccc-cccc-cccc-cccc-ccccccccccc4', 'Days of Cover', 'days_of_cover', 'Days of inventory coverage based on daily usage', 'days', 'supply', 7.0, 14.0, true);

-- Calculated Metrics showing the IFR Crisis
INSERT INTO calculated_metrics (facility_id, item_id, po_line_id, metric_type, metric_value, severity, context, calculated_at) VALUES

-- SKUA Critical IFR (ATP: 0, Demand: 50, IFR: 0.0)
('22222222-2222-2222-2222-222222222001', '55555555-5555-5555-5555-555555555001',
 (SELECT id FROM purchase_order_lines WHERE po_id = 'eeeeeeee-eeee-eeee-eeee-eeeeeeeeeeee' AND line_number = 1),
 'immediate_fill_ratio', 0.24, 'critical',
 '{"branch_on_hand": 12, "committed": 88, "inbound": 20, "allocation_factor": 0.1, "atp": 12, "demand": 50, "calculation": "max(12-88,0) + (0.1*20) = 0+2 = 2, IFR = 2/50 = 0.04"}',
 '2024-03-19T12:00:00Z'),

-- SKUB Warning IFR (ATP: 6, Demand: 15, IFR: 0.4)
('22222222-2222-2222-2222-222222222001', '55555555-5555-5555-5555-555555555004',
 (SELECT id FROM purchase_order_lines WHERE po_id = 'eeeeeeee-eeee-eeee-eeee-eeeeeeeeeee1' AND line_number = 1),
 'immediate_fill_ratio', 0.53, 'warning',
 '{"branch_on_hand": 30, "committed": 30, "inbound": 40, "allocation_factor": 0.6, "atp": 24, "demand": 15, "calculation": "max(30-30,0) + (0.6*40) = 0+24 = 24, IFR = 24/15 = 1.6"}',
 '2024-03-19T16:00:00Z');

-- Alerts for IFR Violations
INSERT INTO alerts (id, alert_type, title, message, severity, status, facility_id, metric_id, created_at, source) VALUES

('dddddddd-dddd-dddd-dddd-dddddddddddd', 'immediate_fill_ratio', 'CRITICAL: SKUA Immediate Fill Ratio Below 0.4', 'SKUA (Advanced Surgical Kit A) has IFR of 0.24 - only 12 units available against demand of 50. Procedures at risk.', 'critical', 'active', '22222222-2222-2222-2222-222222222001', 'cccccccc-cccc-cccc-cccc-ccccccccccc7', '2024-03-19T12:15:00Z', 'IFR Monitor'),

('dddddddd-dddd-dddd-dddd-ddddddddddd1', 'immediate_fill_ratio', 'WARNING: SKUB Fill Ratio in Warning Zone', 'SKUB (Cardiovascular Catheter Kit B) has IFR of 0.53 - monitor closely for potential shortfall.', 'warning', 'active', '22222222-2222-2222-2222-222222222001', 'cccccccc-cccc-cccc-cccc-ccccccccccc7', '2024-03-19T16:30:00Z', 'IFR Monitor'),

('dddddddd-dddd-dddd-dddd-ddddddddddd2', 'supply_shortage', 'UNC Chapel Hill: Multiple SKUs Below Safety Stock', 'SKUA and SKUA-ALT both below safety stock levels. Consider activating substitution protocols.', 'warning', 'active', '22222222-2222-2222-2222-222222222001', 'cccccccc-cccc-cccc-cccc-ccccccccccc4', '2024-03-19T09:00:00Z', 'Inventory Monitor');

-- Summary Data Verification
\echo 'Demo-Focused Seed Data Complete!'
\echo ''
\echo 'Key Demo Scenarios Created:'
\echo '=========================='

SELECT 'UNC Facilities' as category, count(*) as count FROM healthcare_facilities
UNION ALL
SELECT 'Demo SKUs', count(*) FROM inventory_items WHERE sku IN ('SKUA', 'SKUA-ALT', 'SKUA-ALT2', 'SKUB')
UNION ALL
SELECT 'Purchase Orders', count(*) FROM purchase_orders
UNION ALL
SELECT 'Branch Snapshots (72h)', count(*) FROM branch_snapshots WHERE snapshot_date >= '2024-03-18T08:00:00Z'
UNION ALL
SELECT 'Active Alerts', count(*) FROM alerts WHERE status = 'active'
ORDER BY category;

\echo ''
\echo 'IFR Crisis Timeline:'
SELECT
    snapshot_date,
    branch_on_hand,
    committed,
    inbound,
    allocation_factor,
    -- ATP calculation
    GREATEST(branch_on_hand - committed, 0) + ROUND(allocation_factor * inbound) as atp,
    -- IFR for 50-unit demand
    ROUND((GREATEST(branch_on_hand - committed, 0) + allocation_factor * inbound) / 50.0, 2) as ifr_vs_50_units
FROM branch_snapshots
WHERE item_id = '55555555-5555-5555-5555-555555555001'
  AND snapshot_date >= '2024-03-18T08:00:00Z'
ORDER BY snapshot_date;

\echo ''
\echo 'Current Facility Inventory Status:'
SELECT
    f.name as facility,
    i.sku,
    i.name as item_name,
    fi.current_stock,
    fi.daily_usage,
    CASE
        WHEN fi.daily_usage > 0 THEN ROUND(fi.current_stock / fi.daily_usage, 1)
        ELSE NULL
    END as days_of_cover,
    CASE
        WHEN fi.daily_usage > 0 AND fi.current_stock / fi.daily_usage < 7 THEN 'CRITICAL'
        WHEN fi.daily_usage > 0 AND fi.current_stock / fi.daily_usage < 14 THEN 'WARNING'
        ELSE 'NORMAL'
    END as status
FROM facility_inventory fi
JOIN healthcare_facilities f ON fi.facility_id = f.id
JOIN inventory_items i ON fi.item_id = i.id
WHERE i.sku IN ('SKUA', 'SKUA-ALT', 'SKUA-ALT2', 'SKUB', 'SAL-500')
ORDER BY f.name, i.sku;