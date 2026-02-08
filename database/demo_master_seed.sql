-- Demo Master Seed Script - Focused on Priya's UNC Health Distributor Feed Story
-- Execute this for the streamlined demo database
--
-- Key Focus Areas:
-- 1. UNC Health facilities (Chapel Hill, Hillsborough + others)
-- 2. 4 key distributors with realistic performance metrics
-- 3. Demo SKUs (SKUA, SKUA-ALT, SKUA-ALT2, SKUB) with IFR crisis scenarios
-- 4. 72-hour branch snapshots showing IFR crash and recovery
-- 5. Minimal FDA recall/shortage data for realism
--
-- Usage: psql -d nexusai_demo -f demo_master_seed.sql

\echo 'Creating Demo-Focused NexusAI Database for UNC Health Distributor Feed...'

-- Create the base schema first
\echo 'Creating base schema...'
\i schema.sql

-- Create enhanced schema for EDI and analytics
\echo 'Creating enhanced schema...'
\i enhanced_schema.sql

-- Load demo-focused seed data
\echo 'Loading demo-focused data...'
\i demo_focused_seed.sql

-- Add minimal FDA data for realism
\echo 'Adding minimal FDA recall/shortage data...'
\i minimal_fda_seed.sql

-- Verify demo data
\echo 'Verifying demo data...'

SELECT 'Demo Data Summary' as section, '' as details
UNION ALL
SELECT '==================', '========================================='
UNION ALL
SELECT 'UNC Facilities', count(*)::text FROM healthcare_facilities
UNION ALL
SELECT 'Key Distributors', count(*)::text FROM suppliers WHERE name LIKE '%Triangle%' OR name LIKE '%Cardinal%' OR name LIKE '%Owens%' OR name LIKE '%McKesson%'
UNION ALL
SELECT 'Demo SKUs', count(*)::text FROM inventory_items WHERE sku IN ('SKUA', 'SKUA-ALT', 'SKUA-ALT2', 'SKUB')
UNION ALL
SELECT 'Facility Inventory', count(*)::text FROM facility_inventory WHERE item_id IN (SELECT id FROM inventory_items WHERE sku IN ('SKUA', 'SKUA-ALT', 'SKUA-ALT2', 'SKUB'))
UNION ALL
SELECT 'Purchase Orders', count(*)::text FROM purchase_orders
UNION ALL
SELECT 'Branch Snapshots (72h)', count(*)::text FROM branch_snapshots WHERE snapshot_date >= '2024-03-18T08:00:00Z'
UNION ALL
SELECT 'Active Alerts', count(*)::text FROM alerts WHERE status = 'active'
UNION ALL
SELECT 'FDA Recalls', count(*)::text FROM device_recalls
UNION ALL
SELECT 'Drug Shortages', count(*)::text FROM drug_shortages
UNION ALL
SELECT 'Demo Users', count(*)::text FROM users
ORDER BY section;

\echo ''
\echo 'Critical IFR Crisis Timeline (SKUA):'
\echo '===================================='

SELECT
    TO_CHAR(snapshot_date, 'MM-DD HH24:MI') as time,
    branch_on_hand as on_hand,
    committed,
    inbound,
    allocation_factor as alloc,
    -- ATP calculation: max(on_hand - committed, 0) + (allocation_factor * inbound)
    GREATEST(branch_on_hand - committed, 0) + ROUND(allocation_factor * inbound) as atp,
    -- IFR for 50-unit demand
    ROUND((GREATEST(branch_on_hand - committed, 0) + allocation_factor * inbound) / 50.0, 2) as ifr_50_units,
    CASE
        WHEN (GREATEST(branch_on_hand - committed, 0) + allocation_factor * inbound) / 50.0 < 0.4 THEN 'CRITICAL'
        WHEN (GREATEST(branch_on_hand - committed, 0) + allocation_factor * inbound) / 50.0 < 0.7 THEN 'WARNING'
        ELSE 'NORMAL'
    END as status
FROM branch_snapshots
WHERE item_id = '55555555-5555-5555-5555-555555555001'
  AND snapshot_date BETWEEN '2024-03-18T08:00:00Z' AND '2024-03-20T12:00:00Z'
  AND EXTRACT(HOUR FROM snapshot_date) IN (8, 12, 16, 20, 0, 4)  -- Every 4 hours for readability
ORDER BY snapshot_date;

\echo ''
\echo 'UNC Facilities Days of Cover Status:'
\echo '===================================='

SELECT
    f.name as facility,
    i.sku,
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
WHERE i.sku IN ('SKUA', 'SKUA-ALT', 'SKUA-ALT2', 'SKUB')
ORDER BY
    CASE f.name
        WHEN 'UNC Medical Center' THEN 1
        WHEN 'UNC Hospitals Hillsborough Campus' THEN 2
        WHEN 'UNC REX Hospital' THEN 3
        ELSE 4
    END,
    i.sku;

\echo ''
\echo 'Active Demo Alerts:'
\echo '=================='

SELECT
    alert_type,
    LEFT(title, 50) as title,
    severity,
    created_at::date as date
FROM alerts
WHERE status = 'active'
ORDER BY
    CASE severity
        WHEN 'critical' THEN 1
        WHEN 'warning' THEN 2
        ELSE 3
    END,
    created_at DESC;

\echo ''
\echo 'Distributor Performance Summary:'
\echo '==============================='

SELECT
    LEFT(name, 30) as distributor,
    performance_score as score,
    on_time_delivery_rate as otdr,
    order_accuracy_rate as accuracy,
    lead_time_variance as variance,
    (performance_metrics->>'branch_code') as branch_code
FROM suppliers
WHERE type = 'distributor'
ORDER BY performance_score DESC;

\echo ''
\echo 'Demo Database Ready!'
\echo '==================='
\echo ''
\echo 'Key Demo Scenarios Available:'
\echo '- SKUA IFR Crisis: March 18-20 with complete 72-hour timeline'
\echo '- UNC Chapel Hill: Primary facility with low days of cover on critical SKUs'
\echo '- Hillsborough: Smaller facility showing different inventory patterns'
\echo '- FDA Recalls: SKUA-ALT and SKUB recalls with incident response workflows'
\echo '- Drug Shortage: Saline supply constraint affecting multiple facilities'
\echo '- Distributor Performance: Medline Triangle branch vs. Cardinal vs. O&M vs. McKesson'
\echo ''
\echo 'Ready for API Development:'
\echo '- /risk endpoints for IFR monitoring'
\echo '- /items/:id for inventory status'
\echo '- /alerts for real-time notifications'
\echo '- /facilities for UNC Health network'
\echo '- /suppliers for distributor performance'
\echo '- /incidents for recall response tracking'
\echo ''
\echo 'CSV Generation Available:'
\echo 'Run: python3 generate_demo_csvs.py'
\echo 'Creates: orders_850.csv, order_status_855.csv, asn_856.csv, branch_snapshot.csv, facility_inventory.csv'