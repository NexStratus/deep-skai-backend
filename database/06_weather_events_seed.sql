-- Weather Events and Supply Chain Events Seed Data
-- Based on NOAA Storm Events affecting NC, NY, and CA regions

-- NOAA Weather Events (patterns from NCEI Storm Events database)
INSERT INTO weather_events (id, event_id, event_type, state, county_fips, county_name, begin_date_time, end_date_time, magnitude, magnitude_type, event_narrative, damage_property, damage_crops, location_geom, source) VALUES

-- North Carolina Events (affecting UNC Health)
('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 'NC-WINTER-2024-001', 'Winter Storm', 'NC', '37135', 'Orange County', '2024-03-19T06:00:00Z', '2024-03-20T18:00:00Z', 14.5, 'Inches', 'Heavy snow and ice accumulation caused widespread power outages and transportation disruptions. Interstate highways I-40 and I-85 experienced significant delays. Multiple vehicle accidents reported.', 2500000.00, 150000.00, POINT(-79.0193, 35.9049), 'NOAA NCEI'),

('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaab', 'NC-ICE-2024-002', 'Ice Storm', 'NC', '37183', 'Wake County', '2024-03-18T22:00:00Z', '2024-03-19T14:00:00Z', 1.2, 'Inches', 'Significant ice accumulation on roads and power lines. Multiple hospitals reported backup generator usage due to power grid instability. Medical supply deliveries delayed.', 1800000.00, 75000.00, POINT(-78.7047, 35.8279), 'NOAA NCEI'),

('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaac', 'NC-WIND-2024-003', 'High Wind', 'NC', '37051', 'Cumberland County', '2024-03-17T14:00:00Z', '2024-03-17T20:00:00Z', 68.0, 'MPH', 'Damaging winds caused tree damage and scattered power outages. Several roads blocked by fallen trees affecting emergency vehicle access.', 450000.00, 25000.00, POINT(-78.9382, 35.0527), 'NOAA NCEI'),

('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaad', 'NC-FLOOD-2024-004', 'Flash Flood', 'NC', '37119', 'Mecklenburg County', '2024-02-15T16:30:00Z', '2024-02-15T22:00:00Z', 4.5, 'Inches', 'Heavy rainfall caused flash flooding in urban areas. Several medical facilities reported basement flooding affecting supply storage areas.', 750000.00, 0.00, POINT(-80.8414, 35.2271), 'NOAA NCEI'),

-- New York Events (affecting Mount Sinai Health System)
('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaae', 'NY-BLIZZARD-2024-001', 'Blizzard', 'NY', '36061', 'New York County', '2024-03-20T02:00:00Z', '2024-03-21T12:00:00Z', 18.2, 'Inches', 'Major blizzard with heavy snow and high winds. All non-essential vehicle travel banned. Subway system experiencing delays. Hospital supply deliveries severely impacted.', 5200000.00, 0.00, POINT(-73.9536, 40.7894), 'NOAA NCEI'),

('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaf', 'NY-WINTER-2024-002', 'Heavy Snow', 'NY', '36005', 'Bronx County', '2024-03-19T18:00:00Z', '2024-03-20T08:00:00Z', 12.8, 'Inches', 'Heavy snow accumulation caused significant transportation delays. Multiple accidents on major highways. Medical helicopter services suspended.', 1800000.00, 0.00, POINT(-73.8648, 40.8448), 'NOAA NCEI'),

('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaag', 'NY-ICE-2024-003', 'Ice Storm', 'NY', '36081', 'Queens County', '2024-02-28T04:00:00Z', '2024-02-28T16:00:00Z', 0.8, 'Inches', 'Ice storm caused widespread power outages affecting over 200,000 customers. LaGuardia Airport operations suspended affecting cargo flights.', 3100000.00, 0.00, POINT(-73.8144, 40.7282), 'NOAA NCEI'),

('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaah', 'NY-WIND-2024-004', 'High Wind', 'NY', '36047', 'Kings County', '2024-01-25T10:00:00Z', '2024-01-25T18:00:00Z', 72.0, 'MPH', 'Damaging winds caused widespread tree damage and power outages. Brooklyn Bridge temporarily closed affecting emergency response times.', 950000.00, 0.00, POINT(-73.9442, 40.6892), 'NOAA NCEI'),

-- California Events (affecting Cedars-Sinai Health System)
('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaai', 'CA-WIND-2024-001', 'High Wind', 'CA', '06037', 'Los Angeles County', '2024-03-12T08:00:00Z', '2024-03-12T20:00:00Z', 85.0, 'MPH', 'Santa Ana winds caused widespread power outages and tree damage. Multiple freeways blocked by debris. LAX cargo operations delayed affecting medical supply shipments.', 1200000.00, 150000.00, POINT(-118.3751, 34.0754), 'NOAA NCEI'),

('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaj', 'CA-FIRE-2024-002', 'Wildfire', 'CA', '06037', 'Los Angeles County', '2024-02-20T14:00:00Z', '2024-02-22T20:00:00Z', 2500.0, 'Acres', 'Brush fire in Santa Monica Mountains forced evacuation of several communities. Air quality alerts issued. Some medical facilities activated emergency protocols.', 8500000.00, 250000.00, POINT(-118.4540, 34.0699), 'NOAA NCEI'),

('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaak', 'CA-FLOOD-2024-003', 'Flash Flood', 'CA', '06037', 'Los Angeles County', '2024-01-15T12:00:00Z', '2024-01-15T18:00:00Z', 3.2, 'Inches', 'Heavy rainfall caused flash flooding in low-lying areas. Several hospital parking structures flooded. Emergency vehicle access impacted.', 450000.00, 0.00, POINT(-118.2437, 34.0522), 'NOAA NCEI'),

-- Additional Regional Events
('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaal', 'NC-TORNADO-2024-005', 'Tornado', 'NC', '37067', 'Forsyth County', '2024-01-08T16:30:00Z', '2024-01-08T17:15:00Z', 110.0, 'MPH', 'EF2 tornado caused significant damage to industrial area. Power grid damaged affecting medical supply distribution centers.', 2200000.00, 100000.00, POINT(-80.2442, 36.0999), 'NOAA NCEI'),

('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaam', 'NY-HEAT-2024-005', 'Excessive Heat', 'NY', '36061', 'New York County', '2024-07-15T12:00:00Z', '2024-07-17T20:00:00Z', 102.0, 'Degrees F', 'Dangerous heat wave with temperatures exceeding 100°F. Increased emergency room visits. Cold chain medication storage systems stressed.', 0.00, 0.00, POINT(-73.9857, 40.7589), 'NOAA NCEI');

-- Supply Chain Events (matching original frontend data)
INSERT INTO supply_chain_events (id, name, description, event_type, severity, start_date, end_date, location, affected_region, source, external_id) VALUES
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb', 'Baxter Plant Closure (2017) - Historical Reference', 'Major IV fluid manufacturing plant closure due to Hurricane Maria impact in Puerto Rico. Referenced for historical impact analysis.', 'supplier_disruption', 90, '2017-09-20T00:00:00Z', '2018-04-30T00:00:00Z', POINT(-66.5916, 18.2181), 'Puerto Rico - affecting nationwide supply', 'FDA Alert Archive', 'FDA-2017-BAXTER-001'),

('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbc', 'Winter Storm Supply Chain Disruption 2024', 'Multi-state winter storm causing widespread transportation delays and supply chain disruptions across Northeast and Mid-Atlantic regions.', 'weather', 85, '2024-03-19T00:00:00Z', '2024-03-22T00:00:00Z', POINT(-77.6413, 43.1566), 'Northeast US - NY, NC affected', 'NOAA Weather Service', 'NOAA-2024-WINTER-001'),

('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbd', 'California Wildfire Supply Impact 2024', 'Wildfire affecting transportation corridors and air quality in Southern California region impacting medical supply deliveries.', 'weather', 70, '2024-02-20T00:00:00Z', '2024-02-25T00:00:00Z', POINT(-118.4540, 34.0699), 'Southern California - LA County', 'CAL FIRE', 'CALFIRE-2024-SM-001'),

('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbe', 'Manufacturing Delay - Saline Shortage', 'Baxter International manufacturing facility upgrade causing delays in 0.9% saline production affecting national supply.', 'supplier_disruption', 75, '2024-03-15T00:00:00Z', '2024-05-01T00:00:00Z', POINT(-87.6298, 41.8781), 'National - Chicago manufacturing hub', 'Baxter Communications', 'BAXTER-2024-MFG-001'),

('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbf', 'Port Congestion - West Coast', 'Port of Los Angeles congestion affecting medical device imports from Asia-Pacific region causing delivery delays.', 'logistics', 60, '2024-02-01T00:00:00Z', '2024-03-15T00:00:00Z', POINT(-118.2437, 33.7373), 'West Coast - Port of LA/Long Beach', 'Port Authority LA', 'POLA-2024-CONG-001');

-- Create spatial indexes for efficient geographic queries
CREATE INDEX IF NOT EXISTS idx_weather_events_location_spatial ON weather_events USING GIST(location_geom);
CREATE INDEX IF NOT EXISTS idx_supply_chain_events_location_spatial ON supply_chain_events USING GIST(location);

-- Summary:
-- 13 Weather Events covering NC (5), NY (4), CA (3), with additional regional (1)
-- Event types: Winter Storm, Ice Storm, Blizzard, High Wind, Flash Flood, Wildfire, Tornado, Excessive Heat
-- 5 Supply Chain Events including historical reference (Baxter 2017), current weather impacts, manufacturing delays
-- Geographic coverage: All three health system regions with realistic NOAA event patterns
-- Severity levels: 60-90 reflecting realistic supply chain impact levels
-- Linked to real counties (FIPS codes) and precise geographic coordinates