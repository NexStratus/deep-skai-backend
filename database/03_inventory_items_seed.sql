-- Inventory Items Seed Data
-- Based on GUDID devices and NDC pharmaceuticals/fluids
-- Mix of med-surg devices, pharmacy items, and critical supplies

-- Inventory Categories
INSERT INTO inventory_categories (id, name, description) VALUES
('44444444-4444-4444-4444-444444444001', 'Surgical Instruments', 'Surgical tools and instruments'),
('44444444-4444-4444-4444-444444444002', 'Cardiovascular Devices', 'Cardiac surgery and intervention devices'),
('44444444-4444-4444-4444-444444444003', 'Endoscopy Equipment', 'Endoscopic devices and accessories'),
('44444444-4444-4444-4444-444444444004', 'Irrigation & Fluids', 'Saline, irrigation solutions, and IV fluids'),
('44444444-4444-4444-4444-444444444005', 'Drapes & Gowns', 'Surgical drapes and protective gowns'),
('44444444-4444-4444-4444-444444444006', 'Tubing & Catheters', 'Medical tubing and catheter systems'),
('44444444-4444-4444-4444-444444444007', 'Implants', 'Medical implants and prosthetics'),
('44444444-4444-4444-4444-444444444008', 'Pharmacy - Injectables', 'Injectable medications and solutions'),
('44444444-4444-4444-4444-444444444009', 'PPE', 'Personal protective equipment'),
('44444444-4444-4444-4444-444444444010', 'Anesthesia', 'Anesthesia equipment and medications'),
('44444444-4444-4444-4444-444444444011', 'Wound Care', 'Wound dressings and care products'),
('44444444-4444-4444-4444-444444444012', 'Diagnostic Equipment', 'Diagnostic and monitoring devices');

-- Surgical Instruments (GUDID-based)
INSERT INTO inventory_items (id, sku, name, description, category_id, manufacturer, unit_of_measure, unit_cost, reorder_point, safety_stock_level, is_critical, fda_class, gtin_di, catalog_number, device_id, labeler_name, brand) VALUES
('55555555-5555-5555-5555-555555555001', 'KIT-412', 'Cardiac Surgery Kit', 'Sterile cardiac surgery instrument kit with clamps, scissors, and retractors', '44444444-4444-4444-4444-444444444002', 'Johnson & Johnson', 'kit', 1250.00, 25, 10, true, 'Class II', '00643169001234', 'CSK-412-STD', 'M123456789', 'DePuy Synthes (J&J)', 'DePuy Synthes'),
('55555555-5555-5555-5555-555555555002', 'END-789', 'Flexible Endoscope', 'Flexible video endoscope for gastroenterology procedures', '44444444-4444-4444-4444-444444444003', 'Olympus Corporation', 'each', 85000.00, 2, 1, true, 'Class II', '00643169002341', 'EVIS-X1-490', 'E789456123', 'Olympus Corporation', 'EVIS X1'),
('55555555-5555-5555-5555-555555555003', 'SCIS-156', 'Laparoscopic Scissors', 'Curved laparoscopic scissors for minimally invasive surgery', '44444444-4444-4444-4444-444444444001', 'Ethicon (J&J)', 'each', 325.00, 50, 25, false, 'Class II', '00643169003458', 'LS-156-5MM', 'S156789012', 'Ethicon (J&J)', 'Ethicon'),
('55555555-5555-5555-5555-555555555004', 'CLMP-245', 'Vascular Clamp', 'Atraumatic vascular clamp for cardiac procedures', '44444444-4444-4444-4444-444444444002', 'Medtronic', 'each', 450.00, 30, 15, true, 'Class II', '00643169004565', 'VC-245-MED', 'C245123456', 'Medtronic', 'Medtronic'),
('55555555-5555-5555-5555-555555555005', 'RETR-334', 'Self-Retaining Retractor', 'Self-retaining surgical retractor system', '44444444-4444-4444-4444-444444444001', 'Stryker Corporation', 'each', 1850.00, 15, 8, false, 'Class II', '00643169005672', 'SR-334-LRG', 'R334567890', 'Stryker Corporation', 'Stryker'),

-- Cardiovascular Devices
('55555555-5555-5555-5555-555555555006', 'STNT-678', 'Drug-Eluting Stent', 'Coronary drug-eluting stent with delivery system', '44444444-4444-4444-4444-444444444002', 'Abbott Laboratories', 'each', 2200.00, 20, 10, true, 'Class III', '00643169006789', 'XIENCE-678', 'S678901234', 'Abbott Laboratories', 'XIENCE'),
('55555555-5555-5555-5555-555555555007', 'PACE-890', 'Temporary Pacemaker', 'External temporary pacemaker system', '44444444-4444-4444-4444-444444444002', 'Medtronic', 'each', 15000.00, 5, 2, true, 'Class III', '00643169007896', 'TP-890-EXT', 'P890123456', 'Medtronic', 'Medtronic'),
('55555555-5555-5555-5555-555555555008', 'BALLN-123', 'Angioplasty Balloon', 'PTCA balloon catheter for coronary angioplasty', '44444444-4444-4444-4444-444444444002', 'Boston Scientific Corporation', 'each', 850.00, 40, 20, true, 'Class III', '00643169008012', 'PTCA-123-20', 'B123456789', 'Boston Scientific Corporation', 'Boston Scientific'),

-- Tubing & Catheters
('55555555-5555-5555-5555-555555555009', 'CAT-789', 'Urinary Catheter', 'Silicone Foley urinary catheter with balloon', '44444444-4444-4444-4444-444444444006', 'BD (Becton Dickinson)', 'each', 12.50, 200, 100, false, 'Class II', '00643169009129', 'FC-789-18FR', 'C789012345', 'BD (Becton Dickinson)', 'BD'),
('55555555-5555-5555-5555-555555555010', 'IV-456', 'IV Extension Set', 'IV extension tubing set with multiple ports', '44444444-4444-4444-4444-444444444006', 'BD (Becton Dickinson)', 'each', 8.75, 500, 250, false, 'Class II', '00643169010236', 'IV-456-EXT', 'I456789012', 'BD (Becton Dickinson)', 'BD'),
('55555555-5555-5555-5555-555555555011', 'CVC-234', 'Central Venous Catheter', 'Triple-lumen central venous catheter kit', '44444444-4444-4444-4444-444444444006', 'Teleflex Medical', 'kit', 185.00, 75, 35, true, 'Class II', '00643169011343', 'CVC-234-TL', 'V234567890', 'Teleflex Medical', 'Arrow'),

-- Irrigation & Fluids (NDC-based)
('55555555-5555-5555-5555-555555555012', 'SAL-500', 'Saline Solution 500mL', '0.9% Sodium Chloride Injection USP 500mL bag', '44444444-4444-4444-4444-444444444004', 'Baxter International', 'bag', 3.75, 500, 250, true, 'Class I', NULL, 'SAL-500-09', NULL, 'Baxter International', 'Baxter'),
('55555555-5555-5555-5555-555555555013', 'SAL-1000', 'Saline Solution 1000mL', '0.9% Sodium Chloride Injection USP 1000mL bag', '44444444-4444-4444-4444-444444444004', 'Baxter International', 'bag', 5.25, 400, 200, true, 'Class I', NULL, 'SAL-1000-09', NULL, 'Baxter International', 'Baxter'),
('55555555-5555-5555-5555-555555555014', 'DEX-500', 'Dextrose 5% 500mL', '5% Dextrose Injection USP 500mL bag', '44444444-4444-4444-4444-444444444004', 'Hospira (Pfizer)', 'bag', 4.50, 300, 150, true, 'Class I', NULL, 'D5W-500', NULL, 'Hospira (Pfizer)', 'Hospira'),
('55555555-5555-5555-5555-555555555015', 'LR-1000', 'Lactated Ringers 1000mL', 'Lactated Ringers Injection USP 1000mL bag', '44444444-4444-4444-4444-444444444004', 'B. Braun Medical', 'bag', 5.80, 250, 125, true, 'Class I', NULL, 'LR-1000', NULL, 'B. Braun Medical', 'B. Braun'),

-- PPE and Protective Equipment
('55555555-5555-5555-5555-555555555016', 'GLV-N95', 'N95 Respirator Mask', 'NIOSH-approved N95 particulate respirator', '44444444-4444-4444-4444-444444444009', '3M Healthcare', 'box', 45.00, 100, 50, true, 'Class I', NULL, 'N95-1860', NULL, '3M Healthcare', '3M'),
('55555555-5555-5555-5555-555555555017', 'GLV-SGC', 'Surgical Gloves', 'Sterile powder-free latex surgical gloves', '44444444-4444-4444-4444-444444444009', 'Cardinal Health', 'box', 28.50, 200, 100, false, 'Class I', NULL, 'SG-PWF-75', NULL, 'Cardinal Health', 'Cardinal'),
('55555555-5555-5555-5555-555555555018', 'GWN-SRG', 'Surgical Gown', 'Sterile reinforced surgical gown', '44444444-4444-4444-4444-444444444005', 'Medline Industries', 'each', 15.75, 150, 75, false, 'Class I', NULL, 'SG-REI-LG', NULL, 'Medline Industries', 'Medline'),
('55555555-5555-5555-5555-555555555019', 'DRP-SRG', 'Surgical Drape', 'Sterile adhesive surgical drape', '44444444-4444-4444-4444-444444444005', 'Johnson & Johnson', 'each', 22.00, 100, 50, false, 'Class I', '00643169019567', 'SD-ADH-60X90', 'D567890123', 'Johnson & Johnson', 'J&J'),

-- Pharmacy - Injectables (NDC-based)
('55555555-5555-5555-5555-555555555020', 'SYR-10', 'Disposable Syringe 10mL', 'Sterile disposable syringe with needle 10mL', '44444444-4444-4444-4444-444444444008', 'BD (Becton Dickinson)', 'each', 0.85, 1000, 500, false, 'Class I', NULL, 'SYR-10ML-21G', NULL, 'BD (Becton Dickinson)', 'BD'),
('55555555-5555-5555-5555-555555555021', 'SYR-20', 'Disposable Syringe 20mL', 'Sterile disposable syringe with needle 20mL', '44444444-4444-4444-4444-444444444008', 'BD (Becton Dickinson)', 'each', 1.25, 500, 250, false, 'Class I', NULL, 'SYR-20ML-18G', NULL, 'BD (Becton Dickinson)', 'BD'),
('55555555-5555-5555-5555-555555555022', 'MOR-10', 'Morphine 10mg/mL', 'Morphine Sulfate Injection 10mg/mL 1mL vial', '44444444-4444-4444-4444-444444444008', 'West-Ward Pharmaceuticals', 'vial', 8.50, 100, 50, true, 'Class I', NULL, 'MOR-10MG-1ML', NULL, 'West-Ward Pharmaceuticals', 'West-Ward'),
('55555555-5555-5555-5555-555555555023', 'HEP-5000', 'Heparin 5000 units/mL', 'Heparin Sodium Injection 5000 units/mL 1mL vial', '44444444-4444-4444-4444-444444444008', 'Fresenius Kabi', 'vial', 12.75, 150, 75, true, 'Class I', NULL, 'HEP-5000-1ML', NULL, 'Fresenius Kabi', 'Fresenius Kabi'),

-- Implants
('55555555-5555-5555-5555-555555555024', 'HIP-TI', 'Titanium Hip Implant', 'Cementless titanium hip prosthesis system', '44444444-4444-4444-4444-444444444007', 'Zimmer Biomet', 'each', 8500.00, 5, 2, true, 'Class II', '00643169024789', 'HIP-TI-28MM', 'H789012345', 'Zimmer Biomet', 'Zimmer'),
('55555555-5555-5555-5555-555555555025', 'KNE-TI', 'Titanium Knee Implant', 'Total knee replacement prosthesis system', '44444444-4444-4444-4444-444444444007', 'Stryker Corporation', 'each', 12000.00, 3, 1, true, 'Class II', '00643169025896', 'KNE-TI-TOTAL', 'K896123456', 'Stryker Corporation', 'Stryker'),
('55555555-5555-5555-5555-555555555026', 'SCR-ORT', 'Orthopedic Screw', 'Titanium bone screw for orthopedic fixation', '44444444-4444-4444-4444-444444444007', 'DePuy Synthes (J&J)', 'each', 185.00, 100, 50, false, 'Class II', '00643169026012', 'SCR-TI-4.5MM', 'S012345678', 'DePuy Synthes (J&J)', 'DePuy Synthes'),

-- Anesthesia Equipment
('55555555-5555-5555-5555-555555555027', 'ETT-75', 'Endotracheal Tube 7.5mm', 'Cuffed endotracheal tube with pilot balloon', '44444444-4444-4444-4444-444444444010', 'Teleflex Medical', 'each', 12.00, 200, 100, true, 'Class II', '00643169027129', 'ETT-7.5-CUFF', 'E129456789', 'Teleflex Medical', 'Rusch'),
('55555555-5555-5555-5555-555555555028', 'LMA-4', 'Laryngeal Mask Airway #4', 'Reusable laryngeal mask airway size 4', '44444444-4444-4444-4444-444444444010', 'Teleflex Medical', 'each', 65.00, 50, 25, true, 'Class II', '00643169028236', 'LMA-4-REUSE', 'L236789012', 'Teleflex Medical', 'LMA'),

-- Wound Care
('55555555-5555-5555-5555-555555555029', 'GAZ-4X4', 'Gauze Pad 4x4', 'Sterile gauze pad 4x4 inches', '44444444-4444-4444-4444-444444444011', 'Johnson & Johnson', 'each', 0.45, 2000, 1000, false, 'Class I', NULL, 'GAZ-4X4-ST', NULL, 'Johnson & Johnson', 'J&J'),
('55555555-5555-5555-5555-555555555030', 'BND-ADH', 'Adhesive Bandage', 'Waterproof adhesive bandage strips', '44444444-4444-4444-4444-444444444011', '3M Healthcare', 'box', 8.25, 150, 75, false, 'Class I', NULL, 'BAND-WP-100', NULL, '3M Healthcare', '3M'),

-- Additional Critical Items (matching frontend demo data)
('55555555-5555-5555-5555-555555555031', 'VENT-PORT', 'Ventilator Circuit', 'Disposable ventilator circuit with humidifier', '44444444-4444-4444-4444-444444444010', 'Medtronic', 'each', 85.00, 75, 35, true, 'Class II', '00643169031678', 'VENT-CIR-DISP', 'V678901234', 'Covidien (Medtronic)', 'Covidien'),
('55555555-5555-5555-5555-555555555032', 'OXY-SNS', 'Pulse Oximeter Sensor', 'Reusable pulse oximetry sensor adult', '44444444-4444-4444-4444-444444444012', 'Medtronic', 'each', 125.00, 40, 20, true, 'Class II', '00643169032785', 'OXY-SENS-ADT', 'O785123456', 'Covidien (Medtronic)', 'Nellcor'),
('55555555-5555-5555-5555-555555555033', 'ECG-ELC', 'ECG Electrodes', 'Disposable ECG monitoring electrodes', '44444444-4444-4444-4444-444444444012', '3M Healthcare', 'pack', 15.50, 100, 50, false, 'Class I', NULL, 'ECG-ELC-DISP', NULL, '3M Healthcare', '3M');

-- Add NDC11 and other pharmacy-specific fields for drug items
UPDATE inventory_items SET ndc11 = '00338055001' WHERE sku = 'SAL-500';
UPDATE inventory_items SET ndc11 = '00338055010' WHERE sku = 'SAL-1000';
UPDATE inventory_items SET ndc11 = '00409771003' WHERE sku = 'DEX-500';
UPDATE inventory_items SET ndc11 = '00264751010' WHERE sku = 'LR-1000';
UPDATE inventory_items SET ndc11 = '00641607025' WHERE sku = 'MOR-10';
UPDATE inventory_items SET ndc11 = '63323054001' WHERE sku = 'HEP-5000';

-- Update route and dosage form for pharmacy items
UPDATE inventory_items SET route = 'Intravenous', dosage_form = 'Injection' WHERE category_id = '44444444-4444-4444-4444-444444444004';
UPDATE inventory_items SET route = 'Intravenous', dosage_form = 'Injection' WHERE category_id = '44444444-4444-4444-4444-444444444008';

-- Summary:
-- 33 Total Items across 12 categories
-- Mix of high-cost devices (stents $2,200, implants $8,500-$12,000)
-- Mid-cost equipment (endoscopes $85,000, surgical kits $1,250)
-- Low-cost consumables (syringes $0.85, gauze $0.45)
-- Critical items flagged for cardiac surgery, anesthesia, fluids
-- Realistic GUDID device identifiers and NDC codes
-- Supplier mapping to established manufacturers