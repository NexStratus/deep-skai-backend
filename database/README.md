# NexusAI Backend Database Schema & Seed Data

This directory contains the complete PostgreSQL database schema and seed data for the NexusAI healthcare supply chain management system backend.

## Overview

The database supports comprehensive healthcare supply chain operations including:
- Multi-facility inventory management
- Supplier relationship management
- Incident response and recall tracking
- Weather/external event monitoring
- Real-time alerting and business rules
- EDI transaction processing (850/855/856)
- FDA regulatory compliance tracking

## Database Schema

### Core Tables

**Healthcare Organization Structure:**
- `healthcare_systems` - Health system organizations (UNC Health, Mount Sinai, Cedars-Sinai)
- `healthcare_facilities` - Individual hospital locations with geographic coordinates
- `users` - Staff with role-based access (Supply Chain Directors, Managers, etc.)

**Supply Chain Management:**
- `suppliers` - Vendor/manufacturer information with performance metrics
- `inventory_categories` - Product categorization hierarchy
- `inventory_items` - Medical devices, pharmaceuticals, and supplies catalog
- `facility_inventory` - Real-time stock levels with PAR levels and usage tracking

**Procurement & Logistics:**
- `purchase_orders` - EDI 850 purchase order transactions
- `purchase_order_lines` - Line-item details with pricing and delivery dates
- `order_acknowledgments` - EDI 855 supplier confirmations and backorder status
- `advance_shipment_notices` - EDI 856 shipping notifications
- `asn_line_items` - Shipment details with lot numbers and tracking
- `branch_snapshots` - Distributor availability and Available-to-Promise (ATP) data

**Incident & Risk Management:**
- `incidents` - Supply chain disruptions with clinical/financial impact analysis
- `device_recalls` - FDA device recall tracking linked to inventory
- `drug_shortages` - FDA drug shortage monitoring
- `weather_events` - NOAA weather data affecting transportation
- `supply_chain_events` - External events impacting supply availability

**Monitoring & Analytics:**
- `system_metrics` - KPI definitions with thresholds
- `metric_readings` - Time-series performance data
- `calculated_metrics` - Business rule calculations (Immediate Fill Ratio, Days of Cover)
- `alerts` - Real-time notifications based on business rules

**Data Integration:**
- `integrations` - External system connections (Oracle SCM, Epic EHR, FDA APIs)
- `integration_sync_logs` - Data sync history and error tracking

## Data Sources

The seed data is based on realistic patterns from:

### Public Data Sources
- **HIFLD Geoplatform** - Hospital facility locations and capacity data
- **AccessGUDID** - FDA device identifier database for medical devices
- **openFDA** - Device recalls and drug shortage information
- **NDC Directory** - National Drug Code database for pharmaceuticals
- **NOAA NCEI** - Weather events and storm impact data

### Industry Standards
- **EDI Standards** - 850/855/856 transaction formats for healthcare procurement
- **FHIR R4** - Clinical data integration patterns
- **FDA Classifications** - Device classes and regulatory requirements

## Business Rules Implementation

### Immediate Fill Ratio (IFR)
```sql
-- ATP = max(branch_on_hand - committed, 0) + (allocation_factor * inbound)
-- IFR = ATP / qty_ordered
-- Critical: IFR < 0.4
-- Warning: IFR 0.4 - 0.7
-- Normal: IFR > 0.7
```

### Days of Cover Calculation
```sql
-- DOC = current_stock / daily_usage
-- Critical: DOC < 7 days
-- Warning: DOC 7-14 days
-- Normal: DOC > 14 days
```

### Alert Triggers
- **Fill Ratio Alert**: IFR < 0.4 threshold
- **Missing ETA Alert**: No promised delivery date within 72 hours of need
- **Recall Match Alert**: FDA recall matches stocked inventory items
- **Weather Proximity Alert**: Severe weather within 25 miles of facility
- **Expiry Alert**: Inventory expiring within 30 days

## Demo Scenarios

### Critical Supply Shortage
- **Item**: Cardiac Surgery Kits (SKU: KIT-412)
- **Facility**: UNC Medical Center
- **Current Stock**: 4 units (15% of normal)
- **Impact**: 12 procedures at risk, $250K financial exposure

### FDA Device Recall
- **Item**: Cardinal Health Surgical Gloves
- **Recall Number**: Z-1236-2024 (Class II)
- **Affected Inventory**: 450 units across 3 facilities
- **Action**: Immediate quarantine required

### Weather Disruption
- **Event**: Winter Storm NC-WINTER-2024-001
- **Impact**: Transportation capacity down to 32%
- **Affected Facilities**: UNC Health system
- **Supply Risk**: Multiple shipment delays

### Supplier Performance Issue
- **Supplier**: Baxter International
- **Issue**: Manufacturing facility upgrade
- **Impact**: Saline solution shortage across all facilities
- **Performance Score**: Degraded from 95% to 71%

## Installation

1. **Create Database:**
```bash
createdb nexusai_backend
```

2. **Install Extensions:**
```sql
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "postgis";
```

3. **Run Master Seed Script:**
```bash
cd database/
psql -d nexusai_backend -f 00_master_seed.sql
```

## File Structure

```
database/
├── 00_master_seed.sql           # Main execution script
├── schema.sql                   # Base database schema
├── enhanced_schema.sql          # Additional tables for EDI/analytics
├── 01_healthcare_facilities_seed.sql  # Health systems and facilities
├── 02_suppliers_seed.sql        # Supplier/vendor data
├── 03_inventory_items_seed.sql  # Product catalog
├── 04_facility_inventory_seed.sql     # Stock levels and usage
├── 05_incidents_recalls_shortages_seed.sql  # Incident scenarios
├── 06_weather_events_seed.sql   # NOAA weather data
├── 07_metrics_alerts_seed.sql   # KPIs and business rules
├── 08_orders_shipments_seed.sql # EDI transactions
├── 09_integrations_seed.sql     # Data source configurations
└── README.md                    # This documentation
```

## Data Volumes

- **Healthcare Systems**: 3 (UNC Health, Mount Sinai, Cedars-Sinai)
- **Healthcare Facilities**: 40 hospitals across NC, NY, CA regions
- **Suppliers**: 29 (4 distributors + 25 manufacturers)
- **Inventory Items**: 33 medical devices and pharmaceuticals
- **Facility Inventory**: ~85 stock records with realistic levels
- **Purchase Orders**: 17 orders over 90-day period
- **Incidents**: 6 active supply chain disruptions
- **Weather Events**: 13 NOAA events affecting operations
- **Alerts**: 11 active notifications requiring attention
- **Integrations**: 15 external data sources

## Performance Considerations

- Spatial indexes on geographic data (PostGIS)
- Time-series indexes on metric readings
- Foreign key indexes for join performance
- Calculated columns for derived metrics (Days of Cover, ATP)
- Partitioning recommended for large-scale deployment

## Compliance & Audit

- Complete audit trail via `audit_logs` table
- Data source provenance tracking in integrations
- FDA regulatory context preservation
- User action tracking with IP and timestamp
- Integration sync logging with error details

## API Integration Points

The database schema supports REST API endpoints for:
- Real-time inventory queries
- Alert subscription and notification
- Incident workflow management
- Supplier performance dashboards
- Weather impact analysis
- Recall response automation
- Order status tracking
- KPI monitoring and reporting

This comprehensive seed data provides a realistic foundation for developing and testing the NexusAI backend APIs that will power the healthcare supply chain management frontend.