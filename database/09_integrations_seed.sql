-- Data Integrations Seed Data
-- Integration configurations for external data sources and sync schedules

-- Data Integrations
INSERT INTO integrations (id, name, integration_type, connection_type, status, vendor, api_version, endpoint_url, sync_frequency, last_sync, next_sync, data_quality_score, record_count, source_url, file_date, source_last_updated, config, is_active) VALUES

-- Core ERP/Clinical Systems
('gggggggg-gggg-gggg-gggg-gggggggggggg', 'Oracle SCM', 'inventory', 'api', 'active', 'Oracle', 'v2.1', 'https://api.oracle.com/scm/v2.1', 'Every 15 minutes', '2024-03-20T10:30:00Z', '2024-03-20T10:45:00Z', 98.5, 156789, 'https://docs.oracle.com/en/cloud/saas/supply-chain-management/', '2024-03-20T10:30:00Z', '2024-03-20T10:29:45Z', '{"auth_type": "oauth2", "endpoints": {"inventory": "/inventory/levels", "transactions": "/inventory/transactions", "forecasts": "/demand/forecasts"}, "retry_config": {"max_retries": 3, "backoff_factor": 2}, "rate_limit": {"requests_per_minute": 100}}', true),

('gggggggg-gggg-gggg-gggg-ggggggggggg1', 'Epic EHR', 'clinical', 'api', 'active', 'Epic Systems', 'R4', 'https://api.epic.com/fhir/R4', 'Real-time', '2024-03-20T10:32:00Z', '2024-03-20T10:32:30Z', 97.2, 892341, 'https://fhir.epic.com/', '2024-03-20T10:32:00Z', '2024-03-20T10:31:45Z', '{"auth_type": "oauth2", "fhir_version": "R4", "endpoints": {"patients": "/Patient", "encounters": "/Encounter", "procedures": "/Procedure", "supply_requests": "/SupplyRequest"}, "webhook_url": "https://our-api.com/webhooks/epic", "real_time_enabled": true}', true),

-- Supplier Portals
('gggggggg-gggg-gggg-gggg-ggggggggggg2', 'Medline Vendor Portal', 'supplier', 'api', 'active', 'Medline', 'v1.5', 'https://api.medline.com/v1.5', 'Hourly', '2024-03-20T10:00:00Z', '2024-03-20T11:00:00Z', 95.7, 23456, 'https://www.medline.com/suppliers/api-documentation', '2024-03-20T10:00:00Z', '2024-03-20T09:58:30Z', '{"auth_type": "api_key", "endpoints": {"catalog": "/products", "inventory": "/inventory", "orders": "/orders", "shipments": "/shipments"}, "polling_interval": 3600, "data_retention_days": 90}', true),

('gggggggg-gggg-gggg-gggg-ggggggggggg3', 'Cardinal Health API', 'supplier', 'api', 'active', 'Cardinal Health', 'v2.0', 'https://api.cardinalhealth.com/v2', 'Hourly', '2024-03-20T09:45:00Z', '2024-03-20T10:45:00Z', 96.8, 34567, 'https://developer.cardinalhealth.com/', '2024-03-20T09:45:00Z', '2024-03-20T09:43:15Z', '{"auth_type": "oauth2", "endpoints": {"products": "/products", "availability": "/availability", "orders": "/orders", "asn": "/asn"}, "branch_codes": ["CAR-NY-001", "CAR-NC-001", "CAR-CA-001"], "real_time_availability": true}', true),

('gggggggg-gggg-gggg-gggg-ggggggggggg4', 'Owens & Minor Portal', 'supplier', 'api', 'warning', 'Owens & Minor', 'v1.8', 'https://api.owensminor.com/v1.8', 'Every 2 hours', '2024-03-20T08:30:00Z', '2024-03-20T10:30:00Z', 89.3, 18234, 'https://www.owensminor.com/api-docs', '2024-03-20T08:30:00Z', '2024-03-20T08:28:45Z', '{"auth_type": "basic", "endpoints": {"catalog": "/catalog", "inventory": "/stock-levels", "orders": "/purchase-orders"}, "error_rate": 0.08, "last_error": "Timeout on availability endpoint", "retry_schedule": "exponential_backoff"}', true),

('gggggggg-gggg-gggg-gggg-ggggggggggg5', 'Baxter Supplier Portal', 'supplier', 'api', 'error', 'Baxter International', 'v1.2', 'https://api.baxter.com/v1.2', 'Daily', '2024-03-18T10:30:00Z', '2024-03-21T10:30:00Z', 72.4, 8945, 'https://www.baxter.com/suppliers/api', '2024-03-18T10:30:00Z', '2024-03-18T10:25:00Z', '{"auth_type": "oauth2", "endpoints": {"products": "/products", "availability": "/stock", "orders": "/orders"}, "last_error": "Manufacturing facility upgrade - API temporarily unavailable", "maintenance_window": "2024-03-15 to 2024-04-30", "backup_data_source": "manual_updates"}', false),

-- Regulatory and Public Data Sources
('gggggggg-gggg-gggg-gggg-ggggggggggg6', 'FDA openFDA Device Recalls', 'analytics', 'api', 'active', 'FDA', 'v1', 'https://api.fda.gov/device/recall.json', 'Daily', '2024-03-20T06:00:00Z', '2024-03-21T06:00:00Z', 99.1, 1245, 'https://open.fda.gov/apis/device/recall/', '2024-03-20T06:00:00Z', '2024-03-20T05:58:30Z', '{"auth_type": "none", "rate_limit": {"requests_per_minute": 240, "requests_per_day": 1000}, "query_filters": {"date_range": "last_365_days", "classification": ["Class I", "Class II", "Class III"]}, "data_mapping": {"recall_number": "recall_number", "product_description": "product_description", "firm_fei_number": "firm_fei_number"}}', true),

('gggggggg-gggg-gggg-gggg-ggggggggggg7', 'FDA Drug Shortages Database', 'analytics', 'api', 'active', 'FDA', 'v1', 'https://api.fda.gov/drug/shortage.json', 'Daily', '2024-03-20T06:15:00Z', '2024-03-21T06:15:00Z', 97.8, 456, 'https://www.accessdata.fda.gov/scripts/drugshortages/default.cfm', '2024-03-20T06:15:00Z', '2024-03-20T06:12:45Z', '{"auth_type": "none", "rate_limit": {"requests_per_minute": 240}, "query_filters": {"status": ["Currently in Shortage", "Resolved"], "date_range": "last_180_days"}, "alert_thresholds": {"new_shortage": true, "status_change": true}}', true),

('gggggggg-gggg-gggg-gggg-ggggggggggg8', 'AccessGUDID Device Database', 'analytics', 'file', 'active', 'FDA', 'v1', 'https://accessgudid.nlm.nih.gov/download', 'Weekly', '2024-03-18T02:00:00Z', '2024-03-25T02:00:00Z', 94.2, 2156000, 'https://accessgudid.nlm.nih.gov/download', '2024-03-18T02:00:00Z', '2024-03-18T01:45:00Z', '{"file_type": "csv", "download_url": "https://accessgudid.nlm.nih.gov/download/delimited/current/device.txt", "file_size_mb": 145.8, "processing_schedule": "Monday 2AM EST", "data_filters": {"device_class": ["Class I", "Class II", "Class III"], "product_codes": ["surgical", "cardiovascular", "anesthesiology"]}}', true),

('gggggggg-gggg-gggg-gggg-ggggggggggg9', 'NDC Directory', 'analytics', 'api', 'active', 'FDA', 'v1', 'https://api.fda.gov/drug/ndc.json', 'Weekly', '2024-03-18T03:00:00Z', '2024-03-25T03:00:00Z', 96.5, 178934, 'https://open.fda.gov/apis/drug/ndc/', '2024-03-18T03:00:00Z', '2024-03-18T02:55:30Z', '{"auth_type": "none", "rate_limit": {"requests_per_minute": 240}, "query_filters": {"product_type": ["HUMAN PRESCRIPTION DRUG", "HUMAN OTC DRUG"], "route": ["INTRAVENOUS", "INTRAMUSCULAR", "ORAL"]}, "batch_size": 1000}', true),

-- Weather and Environmental Data
('gggggggg-gggg-gggg-gggg-gggggggggg10', 'NOAA Weather Service API', 'analytics', 'api', 'active', 'NOAA', 'v1', 'https://api.weather.gov/alerts', 'Every 30 minutes', '2024-03-20T10:00:00Z', '2024-03-20T10:30:00Z', 99.1, 1245, 'https://www.weather.gov/documentation/services-web-api', '2024-03-20T10:00:00Z', '2024-03-20T09:58:15Z', '{"auth_type": "none", "endpoints": {"alerts": "/alerts", "forecasts": "/forecasts", "observations": "/observations"}, "geographic_filters": {"states": ["NC", "NY", "CA"], "counties": ["037135", "036061", "006037"]}, "alert_types": ["Winter Storm", "Blizzard", "Ice Storm", "Flash Flood"]}', true),

('gggggggg-gggg-gggg-gggg-gggggggggg11', 'NOAA Storm Events Database', 'analytics', 'file', 'active', 'NOAA NCEI', 'v1', 'https://www.ncdc.noaa.gov/stormevents/ftp.jsp', 'Daily', '2024-03-20T04:00:00Z', '2024-03-21T04:00:00Z', 98.7, 2348, 'https://www.ncdc.noaa.gov/stormevents/', '2024-03-19T23:45:00Z', '2024-03-19T23:30:00Z', '{"file_type": "csv", "ftp_server": "ftp.ncdc.noaa.gov", "data_path": "/pub/data/swdi/stormevents/csvfiles/", "geographic_scope": ["NC", "NY", "CA"], "event_types": ["Winter Storm", "Blizzard", "Ice Storm", "High Wind", "Flash Flood", "Tornado"]}', true),

-- Transportation and Logistics
('gggggggg-gggg-gggg-gggg-gggggggggg12', 'UPS Healthcare Logistics', 'logistics', 'api', 'active', 'UPS', 'v2', 'https://api.ups.com/track/v2', 'Real-time', '2024-03-20T10:35:00Z', '2024-03-20T10:36:00Z', 97.5, 5678, 'https://developer.ups.com/api/reference', '2024-03-20T10:35:00Z', '2024-03-20T10:34:45Z', '{"auth_type": "oauth2", "endpoints": {"tracking": "/track", "delivery_estimates": "/delivery", "service_alerts": "/alerts"}, "webhook_enabled": true, "temperature_monitoring": true, "healthcare_certified": true}', true),

('gggggggg-gggg-gggg-gggg-gggggggggg13', 'FedEx Medical Express', 'logistics', 'api', 'active', 'FedEx', 'v1', 'https://api.fedex.com/track/v1', 'Real-time', '2024-03-20T10:33:00Z', '2024-03-20T10:34:00Z', 96.8, 4523, 'https://developer.fedex.com/api/en-us/catalog/track/v1/docs.html', '2024-03-20T10:33:00Z', '2024-03-20T10:32:30Z', '{"auth_type": "oauth2", "endpoints": {"tracking": "/track", "delivery_notifications": "/notifications"}, "cold_chain_monitoring": true, "medical_priority": true, "real_time_updates": true}', true),

-- Financial Systems
('gggggggg-gggg-gggg-gggg-gggggggggg14', 'Oracle Financial Cloud', 'financial', 'api', 'active', 'Oracle', 'v3.0', 'https://api.oracle.com/financials/v3', 'Every 6 hours', '2024-03-20T06:00:00Z', '2024-03-20T12:00:00Z', 98.9, 67890, 'https://docs.oracle.com/en/cloud/saas/financial-management-cloud/', '2024-03-20T06:00:00Z', '2024-03-20T05:58:15Z', '{"auth_type": "oauth2", "endpoints": {"purchase_orders": "/purchaseOrders", "invoices": "/invoices", "payments": "/payments", "budget": "/budgets"}, "cost_centers": ["SUPPLY_CHAIN", "CLINICAL_OPS"], "encryption": "AES-256"}', true),

-- Internal Data Sources (simulated)
('gggggggg-gggg-gggg-gggg-gggggggggg15', 'Email Parser - Distributor Updates', 'supplier', 'file', 'active', 'Internal', 'v1.0', 'imap://supply-chain@unchhealth.org', 'Hourly', '2024-03-20T10:15:00Z', '2024-03-20T11:15:00Z', 87.5, 145, 'Internal Email System', '2024-03-20T10:15:00Z', '2024-03-20T10:12:30Z', '{"email_server": "imap.unchhealth.org", "folder": "supplier-updates", "parser_rules": {"medline": {"subject_pattern": "Daily Availability Report", "attachment_type": "csv"}, "cardinal": {"subject_pattern": "Branch Inventory Update", "body_pattern": "ATP Report"}}, "auto_classification": true}', true);

-- Integration Sync Logs
INSERT INTO integration_sync_logs (integration_id, status, records_processed, duration_ms, message, details, started_at, completed_at) VALUES

-- Successful syncs
('gggggggg-gggg-gggg-gggg-gggggggggggg', 'success', 1247, 2340, 'Inventory levels updated successfully', '{"new_records": 45, "updated_records": 1202, "api_response_time": 850, "data_quality_checks": "passed"}', '2024-03-20T10:28:00Z', '2024-03-20T10:30:20Z'),

('gggggggg-gggg-gggg-gggg-ggggggggggg1', 'success', 892, 1850, 'FHIR resources synchronized', '{"patients": 234, "encounters": 445, "supply_requests": 213, "webhook_events": 15}', '2024-03-20T10:30:00Z', '2024-03-20T10:32:05Z'),

('gggggggg-gggg-gggg-gggg-ggggggggggg6', 'success', 12, 980, 'FDA recall data updated', '{"new_recalls": 2, "updated_recalls": 10, "matched_inventory_items": 3, "alerts_generated": 1}', '2024-03-20T06:00:00Z', '2024-03-20T06:01:30Z'),

('gggggggg-gggg-gggg-gggg-gggggggggg10', 'success', 8, 450, 'Weather alerts processed', '{"active_alerts": 3, "new_alerts": 1, "resolved_alerts": 4, "geographic_matches": 2}', '2024-03-20T10:00:00Z', '2024-03-20T10:00:45Z'),

-- Warning syncs (partial success)
('gggggggg-gggg-gggg-gggg-ggggggggggg4', 'warning', 156, 5600, 'Partial data retrieval due to timeout', '{"successful_endpoints": ["catalog", "inventory"], "failed_endpoints": ["orders"], "timeout_errors": 1, "retry_scheduled": "2024-03-20T11:00:00Z"}', '2024-03-20T08:30:00Z', '2024-03-20T08:35:35Z'),

('gggggggg-gggg-gggg-gggg-ggggggggggg2', 'warning', 890, 3200, 'Rate limit exceeded, partial sync', '{"rate_limit_hit": true, "records_pending": 45, "backoff_time": 900, "next_attempt": "2024-03-20T11:15:00Z"}', '2024-03-20T10:00:00Z', '2024-03-20T10:03:20Z'),

-- Error syncs
('gggggggg-gggg-gggg-gggg-ggggggggggg5', 'error', 0, 30000, 'Connection timeout - API unavailable', '{"error_code": "ECONNREFUSED", "endpoint": "https://api.baxter.com/v1.2/products", "retry_count": 3, "escalated": true, "manual_intervention_required": true}', '2024-03-18T10:30:00Z', '2024-03-18T11:00:00Z'),

-- Large batch syncs
('gggggggg-gggg-gggg-gggg-ggggggggggg8', 'success', 125000, 1250000, 'Weekly GUDID device database refresh', '{"file_size_mb": 145.8, "download_time_ms": 450000, "parsing_time_ms": 680000, "validation_time_ms": 120000, "new_devices": 2456, "updated_devices": 122544}', '2024-03-18T02:00:00Z', '2024-03-18T02:20:50Z'),

('gggggggg-gggg-gggg-gggg-ggggggggggg9', 'success', 8934, 180000, 'NDC directory weekly update', '{"batch_count": 9, "failed_batches": 0, "new_ndc_codes": 234, "updated_ndc_codes": 8700, "data_quality_score": 96.5}', '2024-03-18T03:00:00Z', '2024-03-18T03:03:00Z');

-- Recent historical sync logs for trending
INSERT INTO integration_sync_logs (integration_id, status, records_processed, duration_ms, message, details, started_at, completed_at) VALUES
-- Oracle SCM daily pattern
('gggggggg-gggg-gggg-gggg-gggggggggggg', 'success', 1189, 2180, 'Inventory levels updated', '{"api_response_time": 780}', '2024-03-20T10:13:00Z', '2024-03-20T10:15:10Z'),
('gggggggg-gggg-gggg-gggg-gggggggggggg', 'success', 1234, 2450, 'Inventory levels updated', '{"api_response_time": 920}', '2024-03-20T09:58:00Z', '2024-03-20T10:00:25Z'),
('gggggggg-gggg-gggg-gggg-gggggggggggg', 'success', 1156, 2090, 'Inventory levels updated', '{"api_response_time": 650}', '2024-03-20T09:43:00Z', '2024-03-20T09:45:05Z'),

-- Baxter API degradation pattern
('gggggggg-gggg-gggg-gggg-ggggggggggg5', 'warning', 45, 8900, 'Slow response times detected', '{"api_response_time": 8500}', '2024-03-17T10:30:00Z', '2024-03-17T10:39:00Z'),
('gggggggg-gggg-gggg-gggg-ggggggggggg5', 'error', 0, 15000, 'API timeout', '{"timeout_after": 15000}', '2024-03-16T10:30:00Z', '2024-03-16T10:45:00Z'),
('gggggggg-gggg-gggg-gggg-ggggggggggg5', 'success', 234, 3400, 'Normal operation', '{"api_response_time": 1200}', '2024-03-15T10:30:00Z', '2024-03-15T10:33:40Z');

-- Update last error field for problematic integrations
UPDATE integrations
SET last_error = 'Timeout on availability endpoint - 3 consecutive failures in past 24 hours',
    data_quality_score = 89.3
WHERE id = 'gggggggg-gggg-gggg-gggg-ggggggggggg4';

UPDATE integrations
SET last_error = 'Manufacturing facility upgrade - API temporarily unavailable since March 15th',
    data_quality_score = 72.4,
    is_active = false
WHERE id = 'gggggggg-gggg-gggg-gggg-ggggggggggg5';

-- Summary:
-- 15 Data Integrations covering all major categories:
--   - 2 Core ERP/Clinical systems (Oracle SCM, Epic EHR)
--   - 5 Supplier portals (Medline, Cardinal, O&M, Baxter, McKesson)
--   - 4 Regulatory/Public sources (FDA recalls, drug shortages, GUDID, NDC)
--   - 2 Weather/Environmental (NOAA APIs)
--   - 2 Transportation/Logistics (UPS, FedEx)
--   - 1 Financial system (Oracle Financial)
--   - 1 Internal system (Email parser)
-- Sync frequencies: Real-time to Weekly based on data source characteristics
-- Data quality scores: 72.4% (Baxter - problematic) to 99.1% (NOAA - excellent)
-- Comprehensive sync logs showing success/warning/error patterns
-- Realistic configuration parameters for API auth, rate limits, endpoints
-- Source URLs and compliance metadata for audit trail