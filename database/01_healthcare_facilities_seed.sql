-- Healthcare Facilities Seed Data
-- Based on HIFLD Hospital dataset for UNC Health (NC), Mount Sinai (NYC), and Cedars-Sinai (LA) regions

-- Healthcare Systems
INSERT INTO healthcare_systems (id, name, description) VALUES
('11111111-1111-1111-1111-111111111001', 'UNC Health', 'Academic medical center and integrated health system serving North Carolina'),
('11111111-1111-1111-1111-111111111002', 'Mount Sinai Health System', 'Large integrated health system serving New York metropolitan area'),
('11111111-1111-1111-1111-111111111003', 'Cedars-Sinai Health System', 'Leading healthcare system serving Los Angeles and Southern California');

-- Healthcare Facilities - UNC Health Region (North Carolina)
INSERT INTO healthcare_facilities (id, system_id, name, type, address, city, state, zip_code, location, capacity) VALUES
('22222222-2222-2222-2222-222222222001', '11111111-1111-1111-1111-111111111001', 'UNC Medical Center', 'hospital', '101 Manning Dr', 'Chapel Hill', 'NC', '27514', POINT(-79.0193, 35.9049), 804),
('22222222-2222-2222-2222-222222222002', '11111111-1111-1111-1111-111111111001', 'UNC REX Hospital', 'hospital', '4420 Lake Boone Trail', 'Raleigh', 'NC', '27607', POINT(-78.7047, 35.8279), 665),
('22222222-2222-2222-2222-222222222003', '11111111-1111-1111-1111-111111111001', 'UNC Hospitals Hillsborough Campus', 'hospital', '420 Waterstone Dr', 'Hillsborough', 'NC', '27278', POINT(-79.1031, 36.0754), 74),
('22222222-2222-2222-2222-222222222004', '11111111-1111-1111-1111-111111111001', 'UNC Nash Health Care', 'hospital', '2460 Curtis Ellis Dr', 'Rocky Mount', 'NC', '27804', POINT(-77.8136, 35.9382), 353),
('22222222-2222-2222-2222-222222222005', '11111111-1111-1111-1111-111111111001', 'UNC Johnston Health Clayton', 'hospital', '46 Hospital Dr', 'Clayton', 'NC', '27520', POINT(-78.4608, 35.6504), 146),
('22222222-2222-2222-2222-222222222006', '11111111-1111-1111-1111-111111111001', 'UNC Lenoir Health Care', 'hospital', '200 Hospital Dr', 'Kinston', 'NC', '28501', POINT(-77.5825, 35.2601), 261),
('22222222-2222-2222-2222-222222222007', '11111111-1111-1111-1111-111111111001', 'UNC Rockingham Health Care', 'hospital', '117 E Kings Hwy', 'Eden', 'NC', '27288', POINT(-79.7642, 36.4990), 108),
('22222222-2222-2222-2222-222222222008', '11111111-1111-1111-1111-111111111001', 'UNC Pardee Hospital', 'hospital', '800 N Justice St', 'Hendersonville', 'NC', '28791', POINT(-82.4618, 35.3187), 222),
('22222222-2222-2222-2222-222222222009', '11111111-1111-1111-1111-111111111001', 'UNC Wayne Health Care', 'hospital', '2700 Wayne Memorial Dr', 'Goldsboro', 'NC', '27534', POINT(-77.9747, 35.4018), 316),
('22222222-2222-2222-2222-222222222010', '11111111-1111-1111-1111-111111111001', 'UNC Chatham Hospital', 'hospital', '475 Progress Blvd', 'Siler City', 'NC', '27344', POINT(-79.4619, 35.7293), 25),
('22222222-2222-2222-2222-222222222011', '11111111-1111-1111-1111-111111111001', 'UNC Health Blue Ridge', 'hospital', '2201 S Sterling St', 'Morganton', 'NC', '28655', POINT(-81.7123, 35.7321), 229),
('22222222-2222-2222-2222-222222222012', '11111111-1111-1111-1111-111111111001', 'UNC Caldwell Memorial Hospital', 'hospital', '321 Mulberry St SW', 'Lenoir', 'NC', '28645', POINT(-81.5390, 35.9140), 110),
('22222222-2222-2222-2222-222222222013', '11111111-1111-1111-1111-111111111001', 'UNC Person County Memorial Hospital', 'hospital', '615 Ridge Rd', 'Roxboro', 'NC', '27573', POINT(-78.9828, 36.3932), 110),
('22222222-2222-2222-2222-222222222014', '11111111-1111-1111-1111-111111111001', 'UNC High Point Medical Center', 'hospital', '601 N Elm St', 'High Point', 'NC', '27262', POINT(-80.0053, 35.9737), 373),
('22222222-2222-2222-2222-222222222015', '11111111-1111-1111-1111-111111111001', 'UNC Specialty Hospital', 'specialty', '100 Eastowne Dr', 'Chapel Hill', 'NC', '27514', POINT(-79.0028, 35.9132), 50),

-- Healthcare Facilities - Mount Sinai Health System (New York)
('22222222-2222-2222-2222-222222222016', '11111111-1111-1111-1111-111111111002', 'The Mount Sinai Hospital', 'hospital', '1 Gustave L Levy Pl', 'New York', 'NY', '10029', POINT(-73.9536, 40.7894), 1171),
('22222222-2222-2222-2222-222222222017', '11111111-1111-1111-1111-111111111002', 'Mount Sinai West', 'hospital', '1000 Tenth Ave', 'New York', 'NY', '10019', POINT(-73.9872, 40.7691), 514),
('22222222-2222-2222-2222-222222222018', '11111111-1111-1111-1111-111111111002', 'Mount Sinai Morningside', 'hospital', '1111 Amsterdam Ave', 'New York', 'NY', '10025', POINT(-73.9636, 40.8051), 495),
('22222222-2222-2222-2222-222222222019', '11111111-1111-1111-1111-111111111002', 'Mount Sinai Beth Israel', 'hospital', '281 1st Ave', 'New York', 'NY', '10003', POINT(-73.9857, 40.7364), 825),
('22222222-2222-2222-2222-222222222020', '11111111-1111-1111-1111-111111111002', 'Mount Sinai Brooklyn', 'hospital', '3201 Kings Hwy', 'Brooklyn', 'NY', '11234', POINT(-73.9442, 40.6892), 312),
('22222222-2222-2222-2222-222222222021', '11111111-1111-1111-1111-111111111002', 'Mount Sinai Queens', 'hospital', '25-10 30th Ave', 'Astoria', 'NY', '11102', POINT(-73.9144, 40.7682), 235),
('22222222-2222-2222-2222-222222222022', '11111111-1111-1111-1111-111111111002', 'Mount Sinai Union Square', 'surgery_center', '10 Union Sq E', 'New York', 'NY', '10003', POINT(-73.9903, 40.7360), 12),
('22222222-2222-2222-2222-222222222023', '11111111-1111-1111-1111-111111111002', 'BronxCare Health System', 'hospital', '1650 Grand Concourse', 'Bronx', 'NY', '10457', POINT(-73.9137, 40.8448), 972),
('22222222-2222-2222-2222-222222222024', '11111111-1111-1111-1111-111111111002', 'NYC Health + Hospitals/Bellevue', 'hospital', '462 1st Ave', 'New York', 'NY', '10016', POINT(-73.9751, 40.7391), 844),
('22222222-2222-2222-2222-222222222025', '11111111-1111-1111-1111-111111111002', 'NewYork-Presbyterian/Weill Cornell', 'hospital', '525 E 68th St', 'New York', 'NY', '10065', POINT(-73.9558, 40.7649), 862),
('22222222-2222-2222-2222-222222222026', '11111111-1111-1111-1111-111111111002', 'Hospital for Special Surgery', 'specialty', '535 E 70th St', 'New York', 'NY', '10021', POINT(-73.9548, 40.7674), 205),
('22222222-2222-2222-2222-222222222027', '11111111-1111-1111-1111-111111111002', 'Memorial Sloan Kettering Cancer Center', 'specialty', '1275 York Ave', 'New York', 'NY', '10065', POINT(-73.9528, 40.7648), 470),

-- Healthcare Facilities - Cedars-Sinai Health System (Los Angeles)
('22222222-2222-2222-2222-222222222028', '11111111-1111-1111-1111-111111111003', 'Cedars-Sinai Medical Center', 'hospital', '8700 Beverly Blvd', 'Los Angeles', 'CA', '90048', POINT(-118.3751, 34.0754), 886),
('22222222-2222-2222-2222-222222222029', '11111111-1111-1111-1111-111111111003', 'Cedars-Sinai Marina del Rey Hospital', 'hospital', '4650 Lincoln Blvd', 'Marina del Rey', 'CA', '90292', POINT(-118.4540, 33.9806), 145),
('22222222-2222-2222-2222-222222222030', '11111111-1111-1111-1111-111111111003', 'Cedars-Sinai Beverly Hills Outpatient', 'outpatient', '414 N Camden Dr', 'Beverly Hills', 'CA', '90210', POINT(-118.4003, 34.0703), 0),
('22222222-2222-2222-2222-222222222031', '11111111-1111-1111-1111-111111111003', 'Cedars-Sinai Playa Vista', 'outpatient', '12746 W Jefferson Blvd', 'Playa Vista', 'CA', '90094', POINT(-118.4184, 33.9778), 0),
('22222222-2222-2222-2222-222222222032', '11111111-1111-1111-1111-111111111003', 'Cedars-Sinai Tarzana Medical Center', 'hospital', '18321 Clark St', 'Tarzana', 'CA', '91356', POINT(-118.5437, 34.1681), 229),
('22222222-2222-2222-2222-222222222033', '11111111-1111-1111-1111-111111111003', 'Cedars-Sinai Valley Care Oncology', 'specialty', '5901 De Soto Ave', 'Woodland Hills', 'CA', '91367', POINT(-118.5954, 34.1681), 0),
('22222222-2222-2222-2222-222222222034', '11111111-1111-1111-1111-111111111003', 'Cedars-Sinai West Hollywood', 'outpatient', '8631 W 3rd St', 'West Hollywood', 'CA', '90048', POINT(-118.3751, 34.0754), 0),
('22222222-2222-2222-2222-222222222035', '11111111-1111-1111-1111-111111111003', 'UCLA Medical Center', 'hospital', '757 Westwood Plaza', 'Los Angeles', 'CA', '90095', POINT(-118.4484, 34.0669), 570),
('22222222-2222-2222-2222-222222222036', '11111111-1111-1111-1111-111111111003', 'USC Verdugo Hills Hospital', 'hospital', '1815 Verdugo Blvd', 'Glendale', 'CA', '91208', POINT(-118.2321, 34.2001), 158),
('22222222-2222-2222-2222-222222222037', '11111111-1111-1111-1111-111111111003', 'Children''s Hospital Los Angeles', 'hospital', '4650 Sunset Blvd', 'Los Angeles', 'CA', '90027', POINT(-118.2908, 34.0977), 317),
('22222222-2222-2222-2222-222222222038', '11111111-1111-1111-1111-111111111003', 'Keck Hospital of USC', 'hospital', '1500 San Pablo St', 'Los Angeles', 'CA', '90033', POINT(-118.2089, 34.0584), 401),
('22222222-2222-2222-2222-222222222039', '11111111-1111-1111-1111-111111111003', 'Good Samaritan Hospital', 'hospital', '1225 Wilshire Blvd', 'Los Angeles', 'CA', '90017', POINT(-118.2637, 34.0522), 408),
('22222222-2222-2222-2222-222222222040', '11111111-1111-1111-1111-111111111003', 'Kaiser Permanente Los Angeles', 'hospital', '4867 Sunset Blvd', 'Los Angeles', 'CA', '90027', POINT(-118.2915, 34.0978), 528);

-- Create indexes on location for spatial queries
CREATE INDEX IF NOT EXISTS idx_facilities_location_spatial ON healthcare_facilities USING GIST(location);

-- Update facility count summary
-- Total facilities: 40 (15 UNC, 12 Mount Sinai region, 13 Cedars-Sinai region)
-- Bed capacity ranges from 0 (outpatient) to 1171 (Mount Sinai Hospital)
-- Geographic spread: NC (UNC), NYC metro (Mount Sinai), LA metro (Cedars-Sinai)