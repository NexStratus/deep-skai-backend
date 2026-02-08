-- Metrics, KPIs, and Alerts Seed Data
-- Business rules for immediate fill ratios, supply thresholds, and automated alerting

-- System Metrics (KPI definitions)
INSERT INTO system_metrics (id, metric_name, metric_key, description, unit, category, threshold_critical, threshold_warning, is_active) VALUES
('cccccccc-cccc-cccc-cccc-cccccccccccc', 'Supply Availability', 'supply_availability', 'Percentage of critical medical supplies currently available and ready for use', '%', 'supply', 85.0, 90.0, true),
('cccccccc-cccc-cccc-cccc-ccccccccccc1', 'Transport Status', 'transport_status', 'Percentage of delivery routes and transport capacity currently operational', '%', 'transport', 40.0, 60.0, true),
('cccccccc-cccc-cccc-cccc-ccccccccccc2', 'Weather Alerts', 'weather_alerts', 'Number of active weather alerts affecting supply chain operations', 'alerts', 'weather', 5.0, 3.0, true),
('cccccccc-cccc-cccc-cccc-ccccccccccc3', 'Response Time', 'response_time', 'Average time to respond to critical supply chain disruptions', 'hours', 'response', 4.0, 2.5, true),
('cccccccc-cccc-cccc-cccc-ccccccccccc4', 'Days of Cover', 'days_of_cover', 'Average days of inventory coverage for critical items', 'days', 'supply', 7.0, 14.0, true),
('cccccccc-cccc-cccc-cccc-ccccccccccc5', 'Fill Rate', 'fill_rate', 'Percentage of orders completely filled from available stock', '%', 'supply', 90.0, 95.0, true),
('cccccccc-cccc-cccc-cccc-ccccccccccc6', 'On-Time Delivery', 'on_time_delivery', 'Percentage of deliveries arriving within promised timeframe', '%', 'logistics', 90.0, 95.0, true),
('cccccccc-cccc-cccc-cccc-ccccccccccc7', 'Immediate Fill Ratio', 'immediate_fill_ratio', 'Ratio of available inventory to pending order quantity', 'ratio', 'supply', 0.4, 0.7, true),
('cccccccc-cccc-cccc-cccc-ccccccccccc8', 'Expiring Inventory', 'expiring_inventory', 'Count of inventory items expiring within 60 days', 'units', 'supply', 200.0, 100.0, true),
('cccccccc-cccc-cccc-cccc-ccccccccccc9', 'Critical Item Stockout Risk', 'critical_stockout_risk', 'Number of critical items below safety stock threshold', 'items', 'supply', 10.0, 5.0, true);

-- Current Metric Readings (latest values)
INSERT INTO metric_readings (metric_id, facility_id, value, status, recorded_at, source) VALUES
-- UNC Medical Center KPIs
('cccccccc-cccc-cccc-cccc-cccccccccccc', '22222222-2222-2222-2222-222222222001', 85.0, 'critical', '2024-03-20T10:30:00Z', 'Oracle SCM'),
('cccccccc-cccc-cccc-cccc-ccccccccccc1', '22222222-2222-2222-2222-222222222001', 32.0, 'critical', '2024-03-20T10:30:00Z', 'Transportation API'),
('cccccccc-cccc-cccc-cccc-ccccccccccc2', '22222222-2222-2222-2222-222222222001', 3.0, 'warning', '2024-03-20T10:30:00Z', 'Weather Service API'),
('cccccccc-cccc-cccc-cccc-ccccccccccc3', '22222222-2222-2222-2222-222222222001', 2.3, 'normal', '2024-03-20T10:30:00Z', 'Internal Monitoring'),
('cccccccc-cccc-cccc-cccc-ccccccccccc4', '22222222-2222-2222-2222-222222222001', 5.2, 'critical', '2024-03-20T10:30:00Z', 'Calculated Metrics'),
('cccccccc-cccc-cccc-cccc-ccccccccccc5', '22222222-2222-2222-2222-222222222001', 88.5, 'warning', '2024-03-20T10:30:00Z', 'Order Management'),
('cccccccc-cccc-cccc-cccc-ccccccccccc8', '22222222-2222-2222-2222-222222222001', 127.0, 'warning', '2024-03-20T10:30:00Z', 'Inventory System'),
('cccccccc-cccc-cccc-cccc-ccccccccccc9', '22222222-2222-2222-2222-222222222001', 8.0, 'warning', '2024-03-20T10:30:00Z', 'Calculated Metrics'),

-- Mount Sinai West KPIs
('cccccccc-cccc-cccc-cccc-cccccccccccc', '22222222-2222-2222-2222-222222222017', 92.5, 'normal', '2024-03-20T10:30:00Z', 'Oracle SCM'),
('cccccccc-cccc-cccc-cccc-ccccccccccc1', '22222222-2222-2222-2222-222222222017', 45.0, 'critical', '2024-03-20T10:30:00Z', 'Transportation API'),
('cccccccc-cccc-cccc-cccc-ccccccccccc2', '22222222-2222-2222-2222-222222222017', 4.0, 'warning', '2024-03-20T10:30:00Z', 'Weather Service API'),
('cccccccc-cccc-cccc-cccc-ccccccccccc4', '22222222-2222-2222-2222-222222222017', 8.3, 'critical', '2024-03-20T10:30:00Z', 'Calculated Metrics'),
('cccccccc-cccc-cccc-cccc-ccccccccccc5', '22222222-2222-2222-2222-222222222017', 91.2, 'warning', '2024-03-20T10:30:00Z', 'Order Management'),

-- Cedars-Sinai Medical Center KPIs
('cccccccc-cccc-cccc-cccc-cccccccccccc', '22222222-2222-2222-2222-222222222028', 96.8, 'normal', '2024-03-20T10:30:00Z', 'Oracle SCM'),
('cccccccc-cccc-cccc-cccc-ccccccccccc1', '22222222-2222-2222-2222-222222222028', 87.5, 'normal', '2024-03-20T10:30:00Z', 'Transportation API'),
('cccccccc-cccc-cccc-cccc-ccccccccccc2', '22222222-2222-2222-2222-222222222028', 1.0, 'normal', '2024-03-20T10:30:00Z', 'Weather Service API'),
('cccccccc-cccc-cccc-cccc-ccccccccccc4', '22222222-2222-2222-2222-222222222028', 12.5, 'normal', '2024-03-20T10:30:00Z', 'Calculated Metrics'),
('cccccccc-cccc-cccc-cccc-ccccccccccc5', '22222222-2222-2222-2222-222222222028', 97.1, 'normal', '2024-03-20T10:30:00Z', 'Order Management');

-- Calculated Metrics for Immediate Fill Ratios and Business Rules
INSERT INTO calculated_metrics (facility_id, item_id, metric_type, metric_value, severity, context, calculated_at) VALUES
-- Critical scenarios requiring immediate attention
('22222222-2222-2222-2222-222222222001', '55555555-5555-5555-5555-555555555001', 'immediate_fill_ratio', 0.16, 'critical', '{"demand": 25, "available": 4, "calculation": "4/25 = 0.16", "rule": "IFR < 0.4"}', '2024-03-20T10:30:00Z'), -- Cardiac Surgery Kit
('22222222-2222-2222-2222-222222222017', '55555555-5555-5555-5555-555555555017', 'immediate_fill_ratio', 0.30, 'critical', '{"demand": 150, "available": 45, "calculation": "45/150 = 0.30", "rule": "IFR < 0.4"}', '2024-03-20T10:30:00Z'), -- Surgical Gloves
('22222222-2222-2222-2222-222222222028', '55555555-5555-5555-5555-555555555002', 'immediate_fill_ratio', 0.50, 'critical', '{"demand": 2, "available": 1, "calculation": "1/2 = 0.50", "rule": "Critical item below minimum"}', '2024-03-20T10:30:00Z'), -- Endoscope

-- Warning scenarios
('22222222-2222-2222-2222-222222222001', '55555555-5555-5555-5555-555555555012', 'immediate_fill_ratio', 0.36, 'critical', '{"demand": 500, "available": 180, "calculation": "180/500 = 0.36", "rule": "IFR < 0.4"}', '2024-03-20T10:30:00Z'), -- Saline shortage
('22222222-2222-2222-2222-222222222002', '55555555-5555-5555-5555-555555555016', 'immediate_fill_ratio', 0.76, 'normal', '{"demand": 5000, "available": 3800, "calculation": "3800/5000 = 0.76", "rule": "IFR > 0.7"}', '2024-03-20T10:30:00Z'), -- N95 masks

-- Days of cover calculations
('22222222-2222-2222-2222-222222222001', '55555555-5555-5555-5555-555555555001', 'days_of_cover', 5.0, 'critical', '{"current_stock": 4, "daily_usage": 0.8, "calculation": "4/0.8 = 5 days", "rule": "DOC < 7 days"}', '2024-03-20T10:30:00Z'),
('22222222-2222-2222-2222-222222222001', '55555555-5555-5555-5555-555555555012', 'days_of_cover', 4.0, 'critical', '{"current_stock": 180, "daily_usage": 45.0, "calculation": "180/45 = 4 days", "rule": "DOC < 7 days"}', '2024-03-20T10:30:00Z'),
('22222222-2222-2222-2222-222222222017', '55555555-5555-5555-5555-555555555017', 'days_of_cover', 2.0, 'critical', '{"current_stock": 45, "daily_usage": 22.5, "calculation": "45/22.5 = 2 days", "rule": "DOC < 7 days"}', '2024-03-20T10:30:00Z');

-- System Alerts (based on business rules)
INSERT INTO alerts (id, alert_type, title, message, severity, status, facility_id, incident_id, metric_id, created_at, source) VALUES
-- Critical supply alerts
('dddddddd-dddd-dddd-dddd-dddddddddddd', 'immediate_fill_ratio', 'Critical Fill Ratio - Cardiac Surgery Kits', 'Immediate Fill Ratio for Cardiac Surgery Kits is 0.16 (below 0.4 threshold). Only 4 units available against demand of 25 units.', 'critical', 'active', '22222222-2222-2222-2222-222222222001', '99999999-9999-9999-9999-999999999001', 'cccccccc-cccc-cccc-cccc-ccccccccccc7', '2024-03-20T10:35:00Z', 'Automated Rule Engine'),

('dddddddd-dddd-dddd-dddd-ddddddddddd1', 'immediate_fill_ratio', 'Critical Fill Ratio - Surgical Gloves', 'Immediate Fill Ratio for Surgical Gloves is 0.30 (below 0.4 threshold). Only 45 units available against demand of 150 units.', 'critical', 'active', '22222222-2222-2222-2222-222222222017', '99999999-9999-9999-9999-999999999002', 'cccccccc-cccc-cccc-cccc-ccccccccccc7', '2024-03-20T10:35:00Z', 'Automated Rule Engine'),

('dddddddd-dddd-dddd-dddd-ddddddddddd2', 'missing_eta', 'Missing Promised ETA - Saline Solution', 'Expected shipment of Saline Solution has no promised ETA and is needed within 72 hours. Critical shortage scenario.', 'critical', 'active', '22222222-2222-2222-2222-222222222001', '99999999-9999-9999-9999-999999999003', NULL, '2024-03-20T10:35:00Z', 'Order Management System'),

-- Recall-related alerts
('dddddddd-dddd-dddd-dddd-ddddddddddd3', 'recall_match', 'FDA Recall Match - Surgical Gloves in Stock', 'Cardinal Health Surgical Gloves (Recall Z-1236-2024) found in inventory. 180 units across 2 facilities require immediate quarantine.', 'critical', 'active', '22222222-2222-2222-2222-222222222017', '99999999-9999-9999-9999-999999999002', NULL, '2024-03-10T15:45:00Z', 'FDA Recall Monitor'),

('dddddddd-dddd-dddd-dddd-ddddddddddd4', 'recall_match', 'FDA Recall Match - Endoscope Equipment', 'Olympus EVIS X1 Endoscope (Recall Z-1234-2024) found in inventory. 1 unit requires software update before use.', 'warning', 'resolved', '22222222-2222-2222-2222-222222222028', '99999999-9999-9999-9999-999999999004', NULL, '2024-03-15T11:15:00Z', 'FDA Recall Monitor'),

-- Weather-related alerts
('dddddddd-dddd-dddd-dddd-ddddddddddd5', 'weather_proximity', 'Weather Event Within 25 Miles', 'Winter Storm (NC-WINTER-2024-001) active within 25 miles of UNC Medical Center. Transportation delays expected.', 'warning', 'active', '22222222-2222-2222-2222-222222222001', NULL, 'cccccccc-cccc-cccc-cccc-ccccccccccc2', '2024-03-19T06:30:00Z', 'Weather Monitoring'),

('dddddddd-dddd-dddd-dddd-ddddddddddd6', 'weather_proximity', 'Blizzard Affecting NYC Region', 'Major blizzard (NY-BLIZZARD-2024-001) impacting all Mount Sinai facilities. Supply deliveries suspended.', 'critical', 'active', '22222222-2222-2222-2222-222222222017', '99999999-9999-9999-9999-999999999005', 'cccccccc-cccc-cccc-cccc-ccccccccccc2', '2024-03-20T02:30:00Z', 'Weather Monitoring'),

-- Expiry alerts
('dddddddd-dddd-dddd-dddd-ddddddddddd7', 'expiring_inventory', 'Inventory Expiring Within 30 Days', 'Surgical Gloves lot CAR24030050 expires in 15 days (2024-04-05). 25 units require expedited usage or disposal.', 'warning', 'active', '22222222-2222-2222-2222-222222222001', NULL, 'cccccccc-cccc-cccc-cccc-ccccccccccc8', '2024-03-21T08:00:00Z', 'Inventory Management'),

('dddddddd-dddd-dddd-dddd-ddddddddddd8', 'expired_inventory', 'Expired Inventory Detected', 'Morphine 10mg lot WW024030051 expired on 2024-04-01. 8 units require immediate quarantine and disposal.', 'critical', 'active', '22222222-2222-2222-2222-222222222017', NULL, 'cccccccc-cccc-cccc-cccc-ccccccccccc8', '2024-04-02T09:00:00Z', 'Inventory Management'),

-- System performance alerts
('dddddddd-dddd-dddd-dddd-ddddddddddd9', 'system_performance', 'Low Supply Availability', 'Overall supply availability at UNC Medical Center is 85% (below 90% warning threshold).', 'warning', 'active', '22222222-2222-2222-2222-222222222001', NULL, 'cccccccc-cccc-cccc-cccc-cccccccccccc', '2024-03-20T10:30:00Z', 'KPI Monitoring'),

('dddddddd-dddd-dddd-dddd-dddddddddd10', 'transport_disruption', 'Critical Transport Status', 'Transport capacity at UNC Medical Center is 32% (below 40% critical threshold) due to weather conditions.', 'critical', 'active', '22222222-2222-2222-2222-222222222001', NULL, 'cccccccc-cccc-cccc-cccc-ccccccccccc1', '2024-03-20T10:30:00Z', 'Transportation Monitor');

-- Historical metric readings for trending (past 7 days)
INSERT INTO metric_readings (metric_id, facility_id, value, status, recorded_at, source) VALUES
-- Supply availability trend (declining due to winter storm)
('cccccccc-cccc-cccc-cccc-cccccccccccc', '22222222-2222-2222-2222-222222222001', 95.2, 'normal', '2024-03-14T10:30:00Z', 'Oracle SCM'),
('cccccccc-cccc-cccc-cccc-cccccccccccc', '22222222-2222-2222-2222-222222222001', 94.8, 'normal', '2024-03-15T10:30:00Z', 'Oracle SCM'),
('cccccccc-cccc-cccc-cccc-cccccccccccc', '22222222-2222-2222-2222-222222222001', 92.1, 'normal', '2024-03-16T10:30:00Z', 'Oracle SCM'),
('cccccccc-cccc-cccc-cccc-cccccccccccc', '22222222-2222-2222-2222-222222222001', 90.5, 'warning', '2024-03-17T10:30:00Z', 'Oracle SCM'),
('cccccccc-cccc-cccc-cccc-cccccccccccc', '22222222-2222-2222-2222-222222222001', 88.7, 'warning', '2024-03-18T10:30:00Z', 'Oracle SCM'),
('cccccccc-cccc-cccc-cccc-cccccccccccc', '22222222-2222-2222-2222-222222222001', 86.3, 'critical', '2024-03-19T10:30:00Z', 'Oracle SCM'),

-- Transport status trend (declining due to winter weather)
('cccccccc-cccc-cccc-cccc-ccccccccccc1', '22222222-2222-2222-2222-222222222001', 92.0, 'normal', '2024-03-14T10:30:00Z', 'Transportation API'),
('cccccccc-cccc-cccc-cccc-ccccccccccc1', '22222222-2222-2222-2222-222222222001', 85.5, 'normal', '2024-03-15T10:30:00Z', 'Transportation API'),
('cccccccc-cccc-cccc-cccc-ccccccccccc1', '22222222-2222-2222-2222-222222222001', 78.2, 'normal', '2024-03-16T10:30:00Z', 'Transportation API'),
('cccccccc-cccc-cccc-cccc-ccccccccccc1', '22222222-2222-2222-2222-222222222001', 65.1, 'warning', '2024-03-17T10:30:00Z', 'Transportation API'),
('cccccccc-cccc-cccc-cccc-ccccccccccc1', '22222222-2222-2222-2222-222222222001', 52.8, 'warning', '2024-03-18T10:30:00Z', 'Transportation API'),
('cccccccc-cccc-cccc-cccc-ccccccccccc1', '22222222-2222-2222-2222-222222222001', 38.4, 'critical', '2024-03-19T10:30:00Z', 'Transportation API');

-- Summary:
-- 10 System Metrics covering supply, transport, weather, response time, inventory management
-- Current readings for 3 major facilities showing varied performance levels
-- Calculated metrics implementing business rules (IFR < 0.4, DOC < 7 days)
-- 11 Active alerts covering critical scenarios: fill ratios, recalls, weather, expiry
-- Historical trending data showing declining performance due to weather events
-- Comprehensive alerting covering all rule scenarios mentioned in specifications