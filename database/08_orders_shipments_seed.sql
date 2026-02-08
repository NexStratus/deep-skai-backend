-- Orders and Shipments Seed Data
-- 90 days of purchase orders, acknowledgments, and shipment data

-- Purchase Orders (EDI 850 patterns)
INSERT INTO purchase_orders (id, po_number, facility_id, supplier_id, order_date, need_by_date, total_amount, status, created_by) VALUES
-- UNC Medical Center Orders
('eeeeeeee-eeee-eeee-eeee-eeeeeeeeeeee', 'PO-UNC-2024-001', '22222222-2222-2222-2222-222222222001', '33333333-3333-3333-3333-333333333001', '2024-01-15T09:00:00Z', '2024-01-25T08:00:00Z', 45780.00, 'complete', '88888888-8888-8888-8888-888888888001'),
('eeeeeeee-eeee-eeee-eeee-eeeeeeeeeee1', 'PO-UNC-2024-002', '22222222-2222-2222-2222-222222222001', '33333333-3333-3333-3333-333333333002', '2024-01-20T10:30:00Z', '2024-01-30T08:00:00Z', 28950.50, 'complete', '88888888-8888-8888-8888-888888888001'),
('eeeeeeee-eeee-eeee-eeee-eeeeeeeeeee2', 'PO-UNC-2024-003', '22222222-2222-2222-2222-222222222001', '33333333-3333-3333-3333-333333333108', '2024-02-01T14:15:00Z', '2024-02-15T08:00:00Z', 18750.00, 'complete', '88888888-8888-8888-8888-888888888002'),
('eeeeeeee-eeee-eeee-eeee-eeeeeeeeeee3', 'PO-UNC-2024-004', '22222222-2222-2222-2222-222222222001', '33333333-3333-3333-3333-333333333001', '2024-02-10T11:00:00Z', '2024-02-20T08:00:00Z', 52300.75, 'complete', '88888888-8888-8888-8888-888888888001'),
('eeeeeeee-eeee-eeee-eeee-eeeeeeeeeee4', 'PO-UNC-2024-005', '22222222-2222-2222-2222-222222222001', '33333333-3333-3333-3333-333333333002', '2024-02-15T08:45:00Z', '2024-02-25T08:00:00Z', 67890.25, 'complete', '88888888-8888-8888-8888-888888888001'),
('eeeeeeee-eeee-eeee-eeee-eeeeeeeeeee5', 'PO-UNC-2024-006', '22222222-2222-2222-2222-222222222001', '33333333-3333-3333-3333-333333333003', '2024-03-01T09:30:00Z', '2024-03-15T08:00:00Z', 34500.00, 'partial', '88888888-8888-8888-8888-888888888002'),
('eeeeeeee-eeee-eeee-eeee-eeeeeeeeeee6', 'PO-UNC-2024-007', '22222222-2222-2222-2222-222222222001', '33333333-3333-3333-3333-333333333108', '2024-03-10T13:20:00Z', '2024-03-25T08:00:00Z', 15600.00, 'confirmed', '88888888-8888-8888-8888-888888888001'),
('eeeeeeee-eeee-eeee-eeee-eeeeeeeeeee7', 'PO-UNC-2024-008', '22222222-2222-2222-2222-222222222001', '33333333-3333-3333-3333-333333333102', '2024-03-15T10:15:00Z', '2024-03-30T08:00:00Z', 31250.00, 'submitted', '88888888-8888-8888-8888-888888888002'),

-- Mount Sinai West Orders
('eeeeeeee-eeee-eeee-eeee-eeeeeeeeeee8', 'PO-MSW-2024-001', '22222222-2222-2222-2222-222222222017', '33333333-3333-3333-3333-333333333001', '2024-01-18T11:45:00Z', '2024-01-28T08:00:00Z', 38750.50, 'complete', '88888888-8888-8888-8888-888888888003'),
('eeeeeeee-eeee-eeee-eeee-eeeeeeeeeee9', 'PO-MSW-2024-002', '22222222-2222-2222-2222-222222222017', '33333333-3333-3333-3333-333333333002', '2024-02-05T14:30:00Z', '2024-02-15T08:00:00Z', 42180.75, 'complete', '88888888-8888-8888-8888-888888888003'),
('eeeeeeee-eeee-eeee-eeee-eeeeeeeeee10', 'PO-MSW-2024-003', '22222222-2222-2222-2222-222222222017', '33333333-3333-3333-3333-333333333001', '2024-02-20T09:15:00Z', '2024-03-05T08:00:00Z', 29680.00, 'complete', '88888888-8888-8888-8888-888888888003'),
('eeeeeeee-eeee-eeee-eeee-eeeeeeeeee11', 'PO-MSW-2024-004', '22222222-2222-2222-2222-222222222017', '33333333-3333-3333-3333-333333333003', '2024-03-05T12:00:00Z', '2024-03-20T08:00:00Z', 18950.25, 'partial', '88888888-8888-8888-8888-888888888003'),
('eeeeeeee-eeee-eeee-eeee-eeeeeeeeee12', 'PO-MSW-2024-005', '22222222-2222-2222-2222-222222222017', '33333333-3333-3333-3333-333333333102', '2024-03-18T15:45:00Z', '2024-04-02T08:00:00Z', 62450.00, 'submitted', '88888888-8888-8888-8888-888888888003'),

-- Cedars-Sinai Orders
('eeeeeeee-eeee-eeee-eeee-eeeeeeeeee13', 'PO-CS-2024-001', '22222222-2222-2222-2222-222222222028', '33333333-3333-3333-3333-333333333001', '2024-01-22T10:20:00Z', '2024-02-01T08:00:00Z', 48920.80, 'complete', '88888888-8888-8888-8888-888888888004'),
('eeeeeeee-eeee-eeee-eeee-eeeeeeeeee14', 'PO-CS-2024-002', '22222222-2222-2222-2222-222222222028', '33333333-3333-3333-3333-333333333002', '2024-02-08T13:10:00Z', '2024-02-18T08:00:00Z', 35670.45, 'complete', '88888888-8888-8888-8888-888888888004'),
('eeeeeeee-eeee-eeee-eeee-eeeeeeeeee15', 'PO-CS-2024-003', '22222222-2222-2222-2222-222222222028', '33333333-3333-3333-3333-333333333116', '2024-02-25T16:30:00Z', '2024-03-10T08:00:00Z', 85000.00, 'complete', '88888888-8888-8888-8888-888888888004'),
('eeeeeeee-eeee-eeee-eeee-eeeeeeeeee16', 'PO-CS-2024-004', '22222222-2222-2222-2222-222222222028', '33333333-3333-3333-3333-333333333001', '2024-03-12T11:50:00Z', '2024-03-25T08:00:00Z', 41250.60, 'confirmed', '88888888-8888-8888-8888-888888888004'),
('eeeeeeee-eeee-eeee-eeee-eeeeeeeeee17', 'PO-CS-2024-005', '22222222-2222-2222-2222-222222222028', '33333333-3333-3333-3333-333333333108', '2024-03-20T14:25:00Z', '2024-04-05T08:00:00Z', 22800.00, 'submitted', '88888888-8888-8888-8888-888888888004');

-- Purchase Order Line Items
INSERT INTO purchase_order_lines (po_id, item_id, line_number, qty_ordered, unit_price, need_by_date) VALUES
-- PO-UNC-2024-001 (Medline) - PPE and Basic Supplies
('eeeeeeee-eeee-eeee-eeee-eeeeeeeeeeee', '55555555-5555-5555-5555-555555555016', 1, 1000, 45.00, '2024-01-25T08:00:00Z'), -- N95 Masks
('eeeeeeee-eeee-eeee-eeee-eeeeeeeeeeee', '55555555-5555-5555-5555-555555555018', 2, 200, 15.75, '2024-01-25T08:00:00Z'), -- Surgical Gowns
('eeeeeeee-eeee-eeee-eeee-eeeeeeeeeeee', '55555555-5555-5555-5555-555555555030', 3, 150, 8.25, '2024-01-25T08:00:00Z'), -- Adhesive Bandages

-- PO-UNC-2024-002 (Cardinal Health) - IV Supplies
('eeeeeeee-eeee-eeee-eeee-eeeeeeeeeee1', '55555555-5555-5555-5555-555555555010', 1, 1000, 8.75, '2024-01-30T08:00:00Z'), -- IV Extension Sets
('eeeeeeee-eeee-eeee-eeee-eeeeeeeeeee1', '55555555-5555-5555-5555-555555555017', 2, 500, 28.50, '2024-01-30T08:00:00Z'), -- Surgical Gloves
('eeeeeeee-eeee-eeee-eeee-eeeeeeeeeee1', '55555555-5555-5555-5555-555555555020', 3, 2000, 0.85, '2024-01-30T08:00:00Z'), -- Syringes 10mL

-- PO-UNC-2024-003 (Baxter) - Fluids - THIS IS THE PROBLEMATIC ORDER
('eeeeeeee-eeee-eeee-eeee-eeeeeeeeeee2', '55555555-5555-5555-5555-555555555012', 1, 5000, 3.75, '2024-02-15T08:00:00Z'), -- Saline 500mL - SHORTAGE ITEM
('eeeeeeee-eeee-eeee-eeee-eeeeeeeeeee2', '55555555-5555-5555-5555-555555555013', 2, 3000, 5.25, '2024-02-15T08:00:00Z'), -- Saline 1000mL

-- PO-UNC-2024-004 (Medline) - Surgical Supplies
('eeeeeeee-eeee-eeee-eeee-eeeeeeeeeee3', '55555555-5555-5555-5555-555555555001', 1, 30, 1250.00, '2024-02-20T08:00:00Z'), -- Cardiac Surgery Kits
('eeeeeeee-eeee-eeee-eeee-eeeeeeeeeee3', '55555555-5555-5555-5555-555555555009', 2, 300, 12.50, '2024-02-20T08:00:00Z'), -- Urinary Catheters
('eeeeeeee-eeee-eeee-eeee-eeeeeeeeeee3', '55555555-5555-5555-5555-555555555019', 3, 200, 22.00, '2024-02-20T08:00:00Z'), -- Surgical Drapes

-- PO-UNC-2024-005 (Cardinal Health) - Large Mixed Order
('eeeeeeee-eeee-eeee-eeee-eeeeeeeeeee4', '55555555-5555-5555-5555-555555555017', 1, 1000, 28.50, '2024-02-25T08:00:00Z'), -- Surgical Gloves
('eeeeeeee-eeee-eeee-eeee-eeeeeeeeeee4', '55555555-5555-5555-5555-555555555020', 2, 3000, 0.85, '2024-02-25T08:00:00Z'), -- Syringes 10mL
('eeeeeeee-eeee-eeee-eeee-eeeeeeeeeee4', '55555555-5555-5555-5555-555555555021', 3, 2000, 1.25, '2024-02-25T08:00:00Z'), -- Syringes 20mL
('eeeeeeee-eeee-eeee-eeee-eeeeeeeeeee4', '55555555-5555-5555-5555-555555555029', 4, 5000, 0.45, '2024-02-25T08:00:00Z'), -- Gauze Pads

-- Mount Sinai Orders
('eeeeeeee-eeee-eeee-eeee-eeeeeeeeeee8', '55555555-5555-5555-5555-555555555001', 1, 25, 1250.00, '2024-01-28T08:00:00Z'), -- Cardiac Surgery Kits
('eeeeeeee-eeee-eeee-eeee-eeeeeeeeeee8', '55555555-5555-5555-5555-555555555016', 2, 500, 45.00, '2024-01-28T08:00:00Z'), -- N95 Masks
('eeeeeeee-eeee-eeee-eeee-eeeeeeeeeee8', '55555555-5555-5555-5555-555555555012', 3, 1000, 3.75, '2024-01-28T08:00:00Z'), -- Saline 500mL

-- Cedars-Sinai Orders
('eeeeeeee-eeee-eeee-eeee-eeeeeeeeee15', '55555555-5555-5555-5555-555555555002', 1, 1, 85000.00, '2024-03-10T08:00:00Z'), -- Endoscope - HIGH VALUE ITEM
('eeeeeeee-eeee-eeee-eeee-eeeeeeeeee13', '55555555-5555-5555-5555-555555555012', 1, 2000, 3.75, '2024-02-01T08:00:00Z'), -- Saline 500mL
('eeeeeeee-eeee-eeee-eeee-eeeeeeeeee13', '55555555-5555-5555-5555-555555555016', 2, 2000, 45.00, '2024-02-01T08:00:00Z'), -- N95 Masks

-- Current problematic orders (March 2024)
('eeeeeeee-eeee-eeee-eeee-eeeeeeeeeee6', '55555555-5555-5555-5555-555555555017', 1, 500, 28.50, '2024-03-25T08:00:00Z'), -- Surgical Gloves - RECALLED ITEM
('eeeeeeee-eeee-eeee-eeee-eeeeeeeeeee6', '55555555-5555-5555-5555-555555555012', 2, 2000, 3.75, '2024-03-25T08:00:00Z'), -- Saline - SHORTAGE ITEM

('eeeeeeee-eeee-eeee-eeee-eeeeeeeeeee7', '55555555-5555-5555-5555-555555555012', 1, 4000, 3.75, '2024-03-30T08:00:00Z'), -- More Saline - CRITICAL NEED
('eeeeeeee-eeee-eeee-eeee-eeeeeeeeeee7', '55555555-5555-5555-5555-555555555022', 2, 200, 8.50, '2024-03-30T08:00:00Z'); -- Morphine - SHORTAGE ITEM

-- Order Acknowledgments (EDI 855)
INSERT INTO order_acknowledgments (po_line_id, qty_confirmed, qty_backordered, promised_eta, status_code, ack_date, notes) VALUES
-- Successful acknowledgments
((SELECT id FROM purchase_order_lines WHERE po_id = 'eeeeeeee-eeee-eeee-eeee-eeeeeeeeeeee' AND line_number = 1), 1000, 0, '2024-01-24T08:00:00Z', 'AC', '2024-01-15T14:30:00Z', 'Order accepted, on schedule'),
((SELECT id FROM purchase_order_lines WHERE po_id = 'eeeeeeee-eeee-eeee-eeee-eeeeeeeeeeee' AND line_number = 2), 200, 0, '2024-01-24T08:00:00Z', 'AC', '2024-01-15T14:30:00Z', 'Order accepted, on schedule'),

-- Partial acknowledgments with backorders
((SELECT id FROM purchase_order_lines WHERE po_id = 'eeeeeeee-eeee-eeee-eeee-eeeeeeeeeee2' AND line_number = 1), 2000, 3000, '2024-04-15T08:00:00Z', 'BP', '2024-02-01T16:45:00Z', 'Partial shipment due to manufacturing delays'),
((SELECT id FROM purchase_order_lines WHERE po_id = 'eeeeeeee-eeee-eeee-eeee-eeeeeeeeeee2' AND line_number = 2), 1500, 1500, '2024-04-15T08:00:00Z', 'BP', '2024-02-01T16:45:00Z', 'Partial shipment due to manufacturing delays'),

-- Recent problematic acknowledgments
((SELECT id FROM purchase_order_lines WHERE po_id = 'eeeeeeee-eeee-eeee-eeee-eeeeeeeeeee6' AND line_number = 1), 0, 500, NULL, 'R', '2024-03-10T18:00:00Z', 'Order rejected due to FDA recall Z-1236-2024'),
((SELECT id FROM purchase_order_lines WHERE po_id = 'eeeeeeee-eeee-eeee-eeee-eeeeeeeeeee6' AND line_number = 2), 500, 1500, NULL, 'BP', '2024-03-12T10:30:00Z', 'Partial shipment, balance on indefinite backorder'),

-- No ETA scenarios (triggering alerts)
((SELECT id FROM purchase_order_lines WHERE po_id = 'eeeeeeee-eeee-eeee-eeee-eeeeeeeeeee7' AND line_number = 1), 1000, 3000, NULL, 'BP', '2024-03-15T12:00:00Z', 'Manufacturing facility upgrade, ETA unknown'),
((SELECT id FROM purchase_order_lines WHERE po_id = 'eeeeeeee-eeee-eeee-eeee-eeeeeeeeeee7' AND line_number = 2), 0, 200, NULL, 'BP', '2024-03-15T12:00:00Z', 'Raw material shortage, ETA unknown');

-- Advance Shipment Notices (EDI 856)
INSERT INTO advance_shipment_notices (id, asn_number, po_id, supplier_id, facility_id, carrier, tracking_number, ship_date, estimated_arrival, notes) VALUES
-- Delivered shipments
('ffffffff-ffff-ffff-ffff-ffffffffffff', 'ASN-MED-240115-001', 'eeeeeeee-eeee-eeee-eeee-eeeeeeeeeeee', '33333333-3333-3333-3333-333333333001', '22222222-2222-2222-2222-222222222001', 'UPS Healthcare', '1Z999AA1234567890', '2024-01-23T14:30:00Z', '2024-01-24T10:00:00Z', 'Standard delivery, temperature controlled'),
('ffffffff-ffff-ffff-ffff-fffffffffff1', 'ASN-CAR-240120-001', 'eeeeeeee-eeee-eeee-eeee-eeeeeeeeeee1', '33333333-3333-3333-3333-333333333002', '22222222-2222-2222-2222-222222222001', 'FedEx Medical', '7761234567890', '2024-01-29T09:15:00Z', '2024-01-30T08:00:00Z', 'Medical supplies, ambient temperature'),
('ffffffff-ffff-ffff-ffff-fffffffffff2', 'ASN-BAX-240201-001', 'eeeeeeee-eeee-eeee-eeee-eeeeeeeeeee2', '33333333-3333-3333-3333-333333333108', '22222222-2222-2222-2222-222222222001', 'Baxter Logistics', 'BAX123456789', '2024-02-14T11:00:00Z', '2024-02-15T07:30:00Z', 'Partial shipment - facility delays'),

-- In-transit shipments
('ffffffff-ffff-ffff-ffff-fffffffffff3', 'ASN-MED-240310-001', 'eeeeeeee-eeee-eeee-eeee-eeeeeeeeeee3', '33333333-3333-3333-3333-333333333001', '22222222-2222-2222-2222-222222222001', 'UPS Healthcare', '1Z999BB2345678901', '2024-02-19T13:45:00Z', '2024-02-20T09:00:00Z', 'Cardiac surgery supplies, priority delivery'),

-- Delayed shipments (weather impact)
('ffffffff-ffff-ffff-ffff-fffffffffff4', 'ASN-CAR-240315-001', 'eeeeeeee-eeee-eeee-eeee-eeeeeeeeeee4', '33333333-3333-3333-3333-333333333002', '22222222-2222-2222-2222-222222222001', 'FedEx Medical', '7762345678901', '2024-02-24T16:20:00Z', '2024-03-22T08:00:00Z', 'Delayed due to winter storm, rerouted'),

-- Mount Sinai shipments
('ffffffff-ffff-ffff-ffff-fffffffffff5', 'ASN-MED-240118-001', 'eeeeeeee-eeee-eeee-eeee-eeeeeeeeeee8', '33333333-3333-3333-3333-333333333001', '22222222-2222-2222-2222-222222222017', 'UPS Healthcare', '1Z999CC3456789012', '2024-01-27T12:30:00Z', '2024-01-28T08:00:00Z', 'NYC delivery, standard routing');

-- ASN Line Items
INSERT INTO asn_line_items (asn_id, po_line_id, item_id, tote_id, qty_shipped, lot_number, expiry_date) VALUES
-- Successful deliveries
('ffffffff-ffff-ffff-ffff-ffffffffffff', (SELECT id FROM purchase_order_lines WHERE po_id = 'eeeeeeee-eeee-eeee-eeee-eeeeeeeeeeee' AND line_number = 1), '55555555-5555-5555-5555-555555555016', 'TOTE-001', 1000, '3M024030009', '2025-01-15'),
('ffffffff-ffff-ffff-ffff-ffffffffffff', (SELECT id FROM purchase_order_lines WHERE po_id = 'eeeeeeee-eeee-eeee-eeee-eeeeeeeeeeee' AND line_number = 2), '55555555-5555-5555-5555-555555555018', 'TOTE-002', 200, 'MED24030011', '2025-06-30'),

('ffffffff-ffff-ffff-ffff-fffffffffff1', (SELECT id FROM purchase_order_lines WHERE po_id = 'eeeeeeee-eeee-eeee-eeee-eeeeeeeeeee1' AND line_number = 1), '55555555-5555-5555-5555-555555555010', 'TOTE-003', 1000, 'BD024030013', '2024-11-30'),
('ffffffff-ffff-ffff-ffff-fffffffffff1', (SELECT id FROM purchase_order_lines WHERE po_id = 'eeeeeeee-eeee-eeee-eeee-eeeeeeeeeee1' AND line_number = 2), '55555555-5555-5555-5555-555555555017', 'TOTE-004', 500, 'CAR24030010', '2024-12-31'),

-- Partial shipment (Baxter saline shortage)
('ffffffff-ffff-ffff-ffff-fffffffffff2', (SELECT id FROM purchase_order_lines WHERE po_id = 'eeeeeeee-eeee-eeee-eeee-eeeeeeeeeee2' AND line_number = 1), '55555555-5555-5555-5555-555555555012', 'TOTE-005', 2000, 'BAX24030005', '2024-08-15'),
('ffffffff-ffff-ffff-ffff-fffffffffff2', (SELECT id FROM purchase_order_lines WHERE po_id = 'eeeeeeee-eeee-eeee-eeee-eeeeeeeeeee2' AND line_number = 2), '55555555-5555-5555-5555-555555555013', 'TOTE-006', 1500, 'BAX24030006', '2024-08-15'),

-- High-value shipment
('ffffffff-ffff-ffff-ffff-fffffffffff3', (SELECT id FROM purchase_order_lines WHERE po_id = 'eeeeeeee-eeee-eeee-eeee-eeeeeeeeeee3' AND line_number = 1), '55555555-5555-5555-5555-555555555001', 'TOTE-007', 30, 'CSK24030001', '2024-04-15');

-- Branch Snapshots (Distributor availability data)
INSERT INTO branch_snapshots (snapshot_date, branch_code, item_id, branch_on_hand, committed, inbound, allocation_factor, next_branch_eta) VALUES
-- Current snapshot (2024-03-20) showing critical shortages
('2024-03-20T12:00:00Z', 'MED-NC-001', '55555555-5555-5555-5555-555555555001', 5, 20, 0, 0.0, NULL), -- Cardiac Kits - CRITICAL
('2024-03-20T12:00:00Z', 'MED-NC-001', '55555555-5555-5555-5555-555555555012', 850, 2000, 5000, 0.3, '2024-04-15T08:00:00Z'), -- Saline - LIMITED
('2024-03-20T12:00:00Z', 'MED-NC-001', '55555555-5555-5555-5555-555555555016', 15000, 5000, 25000, 0.8, '2024-03-22T08:00:00Z'), -- N95 - GOOD
('2024-03-20T12:00:00Z', 'MED-NC-001', '55555555-5555-5555-5555-555555555017', 200, 500, 0, 0.0, NULL), -- Gloves - RECALLED

('2024-03-20T12:00:00Z', 'CAR-NY-001', '55555555-5555-5555-5555-555555555001', 12, 8, 25, 0.6, '2024-03-25T08:00:00Z'), -- Cardiac Kits
('2024-03-20T12:00:00Z', 'CAR-NY-001', '55555555-5555-5555-5555-555555555012', 1200, 3000, 8000, 0.4, '2024-04-10T08:00:00Z'), -- Saline
('2024-03-20T12:00:00Z', 'CAR-NY-001', '55555555-5555-5555-5555-555555555016', 22000, 8000, 35000, 0.9, '2024-03-21T08:00:00Z'), -- N95

('2024-03-20T12:00:00Z', 'OWM-CA-001', '55555555-5555-5555-5555-555555555002', 0, 1, 2, 0.5, '2024-06-30T08:00:00Z'), -- Endoscope - LONG LEAD
('2024-03-20T12:00:00Z', 'OWM-CA-001', '55555555-5555-5555-5555-555555555012', 2800, 1500, 6000, 0.7, '2024-04-05T08:00:00Z'), -- Saline
('2024-03-20T12:00:00Z', 'OWM-CA-001', '55555555-5555-5555-5555-555555555016', 18500, 6000, 28000, 0.85, '2024-03-23T08:00:00Z'); -- N95

-- Historical snapshots showing declining availability
INSERT INTO branch_snapshots (snapshot_date, branch_code, item_id, branch_on_hand, committed, inbound, allocation_factor, next_branch_eta) VALUES
('2024-03-15T12:00:00Z', 'MED-NC-001', '55555555-5555-5555-5555-555555555001', 18, 15, 0, 0.0, NULL),
('2024-03-15T12:00:00Z', 'MED-NC-001', '55555555-5555-5555-5555-555555555012', 2500, 1800, 8000, 0.6, '2024-03-30T08:00:00Z'),
('2024-03-10T12:00:00Z', 'MED-NC-001', '55555555-5555-5555-5555-555555555001', 25, 10, 0, 0.0, NULL),
('2024-03-10T12:00:00Z', 'MED-NC-001', '55555555-5555-5555-5555-555555555012', 4200, 1500, 10000, 0.8, '2024-03-25T08:00:00Z');

-- Summary:
-- 17 Purchase Orders across 3 facilities over 90-day period
-- Mix of completed, partial, confirmed, and submitted orders
-- Line items covering critical shortage scenarios (saline, cardiac kits, recalled gloves)
-- Order acknowledgments showing backorders, rejections, and missing ETAs
-- ASN tracking with realistic carrier information and delivery dates
-- Branch snapshots implementing business rules for ATP calculation
-- Immediate Fill Ratio scenarios: 0.16 (critical), 0.30 (critical), 0.36 (critical)
-- Realistic order values from $15K to $85K reflecting actual healthcare procurement patterns