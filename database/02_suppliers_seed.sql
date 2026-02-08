-- Suppliers Seed Data
-- Major distributors + GUDID manufacturers/labelers for comprehensive supply chain

-- Major Distributors (4 primary)
INSERT INTO suppliers (id, name, type, contact_email, contact_phone, website, performance_score, on_time_delivery_rate, order_accuracy_rate, lead_time_variance, performance_metrics, is_active) VALUES
('33333333-3333-3333-3333-333333333001', 'Medline Industries', 'distributor', 'orders@medline.com', '1-800-633-5463', 'https://www.medline.com', 94.5, 96.2, 98.1, 3, '{"avg_lead_time_days": 5, "fill_rate_pct": 96.2, "contract_compliance": 94.5, "quality_score": 97.8}', true),
('33333333-3333-3333-3333-333333333002', 'Cardinal Health', 'distributor', 'customer.service@cardinalhealth.com', '1-614-757-5000', 'https://www.cardinalhealth.com', 96.1, 97.8, 97.3, 2, '{"avg_lead_time_days": 4, "fill_rate_pct": 97.8, "contract_compliance": 96.1, "quality_score": 98.5}', true),
('33333333-3333-3333-3333-333333333003', 'Owens & Minor', 'distributor', 'info@owens-minor.com', '1-804-723-7000', 'https://www.owens-minor.com', 91.7, 94.3, 96.8, 4, '{"avg_lead_time_days": 6, "fill_rate_pct": 94.3, "contract_compliance": 91.7, "quality_score": 95.2}', true),
('33333333-3333-3333-3333-333333333004', 'McKesson Corporation', 'distributor', 'customer.support@mckesson.com', '1-214-952-5000', 'https://www.mckesson.com', 93.8, 95.7, 97.9, 3, '{"avg_lead_time_days": 5, "fill_rate_pct": 95.7, "contract_compliance": 93.8, "quality_score": 96.9}', true),

-- Major Device Manufacturers/Labelers (from GUDID data patterns)
('33333333-3333-3333-3333-333333333101', 'Abbott Laboratories', 'manufacturer', 'info@abbott.com', '1-224-667-6100', 'https://www.abbott.com', 89.2, 91.5, 95.4, 7, '{"avg_lead_time_days": 14, "fill_rate_pct": 91.5, "contract_compliance": 89.2, "quality_score": 94.8}', true),
('33333333-3333-3333-3333-333333333102', 'Johnson & Johnson', 'manufacturer', 'info@jnj.com', '1-732-524-0400', 'https://www.jnj.com', 92.1, 93.2, 96.7, 6, '{"avg_lead_time_days": 12, "fill_rate_pct": 93.2, "contract_compliance": 92.1, "quality_score": 96.1}', true),
('33333333-3333-3333-3333-333333333103', 'Medtronic', 'manufacturer', 'rs.minimvasinfo@medtronic.com', '1-763-514-4000', 'https://www.medtronic.com', 94.3, 95.1, 97.8, 5, '{"avg_lead_time_days": 10, "fill_rate_pct": 95.1, "contract_compliance": 94.3, "quality_score": 97.2}', true),
('33333333-3333-3333-3333-333333333104', 'BD (Becton Dickinson)', 'manufacturer', 'info@bd.com', '1-201-847-6800', 'https://www.bd.com', 91.8, 92.9, 96.3, 6, '{"avg_lead_time_days": 11, "fill_rate_pct": 92.9, "contract_compliance": 91.8, "quality_score": 95.7}', true),
('33333333-3333-3333-3333-333333333105', 'Boston Scientific Corporation', 'manufacturer', 'info@bsci.com', '1-508-650-8000', 'https://www.bostonscientific.com', 90.5, 91.8, 95.9, 7, '{"avg_lead_time_days": 13, "fill_rate_pct": 91.8, "contract_compliance": 90.5, "quality_score": 94.3}', true),
('33333333-3333-3333-3333-333333333106', 'Stryker Corporation', 'manufacturer', 'info@stryker.com', '1-269-385-2600', 'https://www.stryker.com', 93.7, 94.5, 97.1, 5, '{"avg_lead_time_days": 9, "fill_rate_pct": 94.5, "contract_compliance": 93.7, "quality_score": 96.8}', true),
('33333333-3333-3333-3333-333333333107', 'Zimmer Biomet', 'manufacturer', 'info@zimmerbiomet.com', '1-574-267-6131', 'https://www.zimmerbiomet.com', 88.9, 90.2, 94.8, 8, '{"avg_lead_time_days": 16, "fill_rate_pct": 90.2, "contract_compliance": 88.9, "quality_score": 93.5}', true),
('33333333-3333-3333-3333-333333333108', 'Baxter International', 'manufacturer', 'info@baxter.com', '1-224-948-2000', 'https://www.baxter.com', 85.3, 87.1, 93.2, 12, '{"avg_lead_time_days": 21, "fill_rate_pct": 87.1, "contract_compliance": 85.3, "quality_score": 91.8}', true),
('33333333-3333-3333-3333-333333333109', 'DePuy Synthes (J&J)', 'manufacturer', 'info@depuysynthes.com', '1-508-828-2500', 'https://www.depuysynthes.com', 91.4, 92.7, 96.1, 6, '{"avg_lead_time_days": 12, "fill_rate_pct": 92.7, "contract_compliance": 91.4, "quality_score": 95.3}', true),
('33333333-3333-3333-3333-333333333110', 'Ethicon (J&J)', 'manufacturer', 'info@ethicon.com', '1-908-218-0707', 'https://www.ethicon.com', 92.8, 93.6, 96.9, 5, '{"avg_lead_time_days": 10, "fill_rate_pct": 93.6, "contract_compliance": 92.8, "quality_score": 96.4}', true),
('33333333-3333-3333-3333-333333333111', '3M Healthcare', 'manufacturer', 'info@3m.com', '1-888-364-3577', 'https://www.3m.com/healthcare', 90.1, 91.3, 95.7, 7, '{"avg_lead_time_days": 14, "fill_rate_pct": 91.3, "contract_compliance": 90.1, "quality_score": 94.9}', true),
('33333333-3333-3333-3333-333333333112', 'Covidien (Medtronic)', 'manufacturer', 'info@covidien.com', '1-508-261-8000', 'https://www.covidien.com', 89.7, 90.8, 95.1, 8, '{"avg_lead_time_days": 15, "fill_rate_pct": 90.8, "contract_compliance": 89.7, "quality_score": 94.2}', true),
('33333333-3333-3333-3333-333333333113', 'Teleflex Medical', 'manufacturer', 'info@teleflex.com', '1-610-948-5100', 'https://www.teleflex.com', 87.9, 89.2, 94.3, 9, '{"avg_lead_time_days": 17, "fill_rate_pct": 89.2, "contract_compliance": 87.9, "quality_score": 93.1}', true),
('33333333-3333-3333-3333-333333333114', 'ConMed Corporation', 'manufacturer', 'info@conmed.com', '1-315-797-8375', 'https://www.conmed.com', 86.5, 88.1, 93.8, 10, '{"avg_lead_time_days": 18, "fill_rate_pct": 88.1, "contract_compliance": 86.5, "quality_score": 92.7}', true),
('33333333-3333-3333-3333-333333333115', 'Smith & Nephew', 'manufacturer', 'info@smith-nephew.com', '1-978-749-1000', 'https://www.smith-nephew.com', 88.3, 89.7, 94.6, 9, '{"avg_lead_time_days": 16, "fill_rate_pct": 89.7, "contract_compliance": 88.3, "quality_score": 93.8}', true),
('33333333-3333-3333-3333-333333333116', 'Olympus Corporation', 'manufacturer', 'info@olympusamerica.com', '1-484-896-5000', 'https://www.olympusamerica.com', 91.1, 92.4, 96.0, 6, '{"avg_lead_time_days": 13, "fill_rate_pct": 92.4, "contract_compliance": 91.1, "quality_score": 95.6}', true),
('33333333-3333-3333-3333-333333333117', 'Hologic Inc.', 'manufacturer', 'info@hologic.com', '1-508-263-2900', 'https://www.hologic.com', 89.8, 91.0, 95.4, 7, '{"avg_lead_time_days": 14, "fill_rate_pct": 91.0, "contract_compliance": 89.8, "quality_score": 94.6}', true),
('33333333-3333-3333-3333-333333333118', 'Intuitive Surgical', 'manufacturer', 'info@intusurg.com', '1-408-523-2100', 'https://www.intuitive.com', 93.2, 94.1, 97.3, 4, '{"avg_lead_time_days": 8, "fill_rate_pct": 94.1, "contract_compliance": 93.2, "quality_score": 97.0}', true),
('33333333-3333-3333-3333-333333333119', 'Edwards Lifesciences', 'manufacturer', 'info@edwards.com', '1-949-250-2500', 'https://www.edwards.com', 92.6, 93.4, 96.7, 5, '{"avg_lead_time_days": 9, "fill_rate_pct": 93.4, "contract_compliance": 92.6, "quality_score": 96.2}', true),
('33333333-3333-3333-3333-333333333120', 'Varian Medical Systems', 'manufacturer', 'info@varian.com', '1-650-493-4000', 'https://www.varian.com', 90.7, 91.9, 95.8, 7, '{"avg_lead_time_days": 15, "fill_rate_pct": 91.9, "contract_compliance": 90.7, "quality_score": 94.8}', true),

-- Pharmaceutical Labelers (NDC data patterns)
('33333333-3333-3333-3333-333333333201', 'Pfizer Inc.', 'manufacturer', 'info@pfizer.com', '1-212-733-2323', 'https://www.pfizer.com', 94.8, 95.9, 97.6, 3, '{"avg_lead_time_days": 7, "fill_rate_pct": 95.9, "contract_compliance": 94.8, "quality_score": 97.1}', true),
('33333333-3333-3333-3333-333333333202', 'Hospira (Pfizer)', 'manufacturer', 'info@hospira.com', '1-224-270-2000', 'https://www.hospira.com', 92.3, 93.5, 96.4, 5, '{"avg_lead_time_days": 9, "fill_rate_pct": 93.5, "contract_compliance": 92.3, "quality_score": 95.8}', true),
('33333333-3333-3333-3333-333333333203', 'B. Braun Medical', 'manufacturer', 'info@bbraun.com', '1-610-596-2300', 'https://www.bbraunusa.com', 91.7, 92.8, 96.1, 6, '{"avg_lead_time_days": 10, "fill_rate_pct": 92.8, "contract_compliance": 91.7, "quality_score": 95.4}', true),
('33333333-3333-3333-3333-333333333204', 'Fresenius Kabi', 'manufacturer', 'info@fresenius-kabi.com', '1-847-317-1000', 'https://www.fresenius-kabi.com', 90.4, 91.6, 95.7, 7, '{"avg_lead_time_days": 12, "fill_rate_pct": 91.6, "contract_compliance": 90.4, "quality_score": 94.9}', true),
('33333333-3333-3333-3333-333333333205', 'West-Ward Pharmaceuticals', 'manufacturer', 'info@west-ward.com', '1-877-845-0689', 'https://www.west-ward.com', 88.9, 90.1, 94.8, 8, '{"avg_lead_time_days": 14, "fill_rate_pct": 90.1, "contract_compliance": 88.9, "quality_score": 93.6}', true);

-- Add realistic performance variance for problematic supplier (matching frontend demo)
UPDATE suppliers
SET performance_score = 71.0,
    on_time_delivery_rate = 85.0,
    order_accuracy_rate = 96.0,
    lead_time_variance = 12,
    performance_metrics = '{"avg_lead_time_days": 18, "fill_rate_pct": 85.0, "contract_compliance": 71.0, "quality_score": 89.2, "recent_issues": ["delivery_delays", "quality_complaints"], "risk_level": "high"}'
WHERE name = 'Baxter International'; -- This matches the frontend demo's "MedSource Inc." problematic supplier

-- Summary:
-- 4 Major Distributors with high performance (91-96%)
-- 20 Device Manufacturers with varied performance (85-94%)
-- 5 Pharmaceutical Labelers with good performance (88-95%)
-- Total: 29 suppliers
-- Performance scores range from 71% (Baxter - problematic) to 96.1% (Cardinal Health - top performer)