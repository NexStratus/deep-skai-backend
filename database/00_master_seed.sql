-- Master Seed Script for NexusAI Backend Database
-- Execute this script to populate the database with comprehensive test data
--
-- Data Sources:
-- - HIFLD Hospital dataset for healthcare facilities
-- - GUDID device database patterns for medical devices
-- - NDC directory patterns for pharmaceuticals
-- - openFDA recall and shortage data patterns
-- - NOAA weather events for supply chain disruption scenarios
-- - Realistic supplier performance metrics and business rules
--
-- Usage: psql -d nexusai_backend -f 00_master_seed.sql

\echo 'Starting NexusAI Backend Database Seeding...'

-- Create the base schema first
\echo 'Creating base schema...'
\i schema.sql

-- Create enhanced schema with additional tables
\echo 'Creating enhanced schema...'
\i enhanced_schema.sql

-- Seed data in dependency order
\echo 'Seeding healthcare facilities...'
\i 01_healthcare_facilities_seed.sql

\echo 'Seeding suppliers...'
\i 02_suppliers_seed.sql

\echo 'Seeding inventory items...'
\i 03_inventory_items_seed.sql

\echo 'Seeding facility inventory...'
\i 04_facility_inventory_seed.sql

\echo 'Seeding incidents, recalls, and shortages...'
\i 05_incidents_recalls_shortages_seed.sql

\echo 'Seeding weather events and supply chain events...'
\i 06_weather_events_seed.sql

\echo 'Seeding metrics and alerts...'
\i 07_metrics_alerts_seed.sql

\echo 'Seeding orders and shipments...'
\i 08_orders_shipments_seed.sql

\echo 'Seeding data integrations...'
\i 09_integrations_seed.sql

-- Verify data counts
\echo 'Verifying data counts...'

SELECT 'Healthcare Systems' as table_name, count(*) as record_count FROM healthcare_systems
UNION ALL
SELECT 'Healthcare Facilities', count(*) FROM healthcare_facilities
UNION ALL
SELECT 'Suppliers', count(*) FROM suppliers
UNION ALL
SELECT 'Inventory Items', count(*) FROM inventory_items
UNION ALL
SELECT 'Facility Inventory', count(*) FROM facility_inventory
UNION ALL
SELECT 'Users', count(*) FROM users
UNION ALL
SELECT 'Incidents', count(*) FROM incidents
UNION ALL
SELECT 'Device Recalls', count(*) FROM device_recalls
UNION ALL
SELECT 'Drug Shortages', count(*) FROM drug_shortages
UNION ALL
SELECT 'Weather Events', count(*) FROM weather_events
UNION ALL
SELECT 'Supply Chain Events', count(*) FROM supply_chain_events
UNION ALL
SELECT 'System Metrics', count(*) FROM system_metrics
UNION ALL
SELECT 'Metric Readings', count(*) FROM metric_readings
UNION ALL
SELECT 'Alerts', count(*) FROM alerts
UNION ALL
SELECT 'Purchase Orders', count(*) FROM purchase_orders
UNION ALL
SELECT 'Purchase Order Lines', count(*) FROM purchase_order_lines
UNION ALL
SELECT 'ASN Records', count(*) FROM advance_shipment_notices
UNION ALL
SELECT 'Branch Snapshots', count(*) FROM branch_snapshots
UNION ALL
SELECT 'Integrations', count(*) FROM integrations
UNION ALL
SELECT 'Integration Sync Logs', count(*) FROM integration_sync_logs
ORDER BY table_name;

-- Display critical scenarios for demo
\echo ''
\echo 'Critical Scenarios Created:'
\echo '========================='

\echo 'Low Stock/Critical Fill Ratios:'
SELECT
    f.name as facility,
    i.name as item,
    fi.current_stock,
    fi.par_level,
    fi.daily_usage,
    CASE
        WHEN fi.daily_usage > 0 THEN ROUND(fi.current_stock / fi.daily_usage, 1)
        ELSE NULL
    END as days_of_cover
FROM facility_inventory fi
JOIN healthcare_facilities f ON fi.facility_id = f.id
JOIN inventory_items i ON fi.item_id = i.id
WHERE fi.current_stock < fi.reorder_point
ORDER BY days_of_cover ASC NULLS LAST;

\echo ''
\echo 'Active Alerts:'
SELECT
    alert_type,
    title,
    severity,
    status,
    created_at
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
\echo 'Current Incidents:'
SELECT
    incident_number,
    title,
    severity,
    status,
    facility_id,
    occurred_at
FROM incidents
WHERE status IN ('active', 'investigating')
ORDER BY
    CASE severity
        WHEN 'critical' THEN 1
        WHEN 'high' THEN 2
        ELSE 3
    END,
    occurred_at DESC;

\echo ''
\echo 'Integration Health:'
SELECT
    name,
    integration_type,
    status,
    data_quality_score,
    last_sync,
    CASE
        WHEN last_error IS NOT NULL THEN 'Has Errors'
        ELSE 'OK'
    END as error_status
FROM integrations
ORDER BY status, data_quality_score DESC;

\echo ''
\echo 'NexusAI Backend Database Seeding Complete!'
\echo 'Database is ready for API development and frontend integration.'
\echo ''
\echo 'Key Demo Scenarios Available:'
\echo '- Critical supply shortages (Cardiac Surgery Kits, Saline Solution)'
\echo '- FDA device recalls affecting inventory'
\echo '- Weather disruption scenarios'
\echo '- Supplier performance issues (Baxter manufacturing delays)'
\echo '- Real-time alerting and business rule violations'
\echo '- Comprehensive order-to-delivery workflows'