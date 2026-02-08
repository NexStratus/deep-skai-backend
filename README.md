# Deep SKAI Backend

Healthcare Supply Chain Risk Management API for UNC Health Demo

## Overview

The Deep SKAI Backend provides a comprehensive API for healthcare supply chain risk management, specifically designed to support the UNC Health Distributor Feed demo scenario. It implements Immediate Fill Ratio (IFR) monitoring, revenue impact tracking, and role-specific action recommendations.

## Key Features

- **IFR Calculation Engine**: Real-time monitoring of supply availability with risk thresholds
- **Revenue Impact Tracking**: Financial impact assessment for supply chain disruptions
- **Alert Management**: Real-time notifications for critical supply situations
- **Action Recommendations**: Role-specific tasks for supply chain teams
- **Comprehensive Metrics**: Days of cover, KPIs, and performance dashboards

## API Endpoints

### Core Demo Endpoints

- `GET /api/scenarios/distributor-feed/risk` - Main demo scenario data
- `GET /api/items/SKUA` - SKUA item status and crisis timeline
- `GET /api/alerts` - Active alerts and notifications
- `GET /api/metrics/cover` - Days of cover metrics

### Detailed APIs

- `GET /api/facilities` - Healthcare facility information
- `GET /api/incidents` - Supply chain incident management
- `GET /api/metrics/ifr` - IFR calculations and risk levels
- `GET /api/metrics/revenue` - Revenue impact and recovery

## Quick Start

1. **Prerequisites**
   ```bash
   # Python 3.8+
   # PostgreSQL 13+
   # Database with demo data loaded
   ```

2. **Installation**
   ```bash
   pip install -r requirements.txt
   ```

3. **Database Setup**
   ```bash
   # Run the demo database setup
   psql -d nexusai_demo -f database/demo_master_seed.sql
   ```

4. **Environment Configuration**
   ```bash
   cp .env.example .env
   # Edit .env with your database connection details
   ```

5. **Start the API**
   ```bash
   python main.py
   # or
   uvicorn main:app --reload --host 0.0.0.0 --port 8000
   ```

6. **Verify Installation**
   ```bash
   curl http://localhost:8000/health
   curl http://localhost:8000/api/scenarios/distributor-feed/risk
   ```

## Demo Scenario

The API supports Priya Shah's UNC Health Distributor Feed demonstration:

- **SKUA Crisis**: 3L Sterile Irrigation NaCl shortage at UNC Chapel Hill
- **IFR Monitoring**: Real-time availability tracking (crisis at IFR 0.37)
- **Revenue Impact**: $68K in procedures at risk from 8 urology cases
- **Action Plan**: 4 role-specific recommendations with SLA tracking
- **Recovery Timeline**: 72-hour crisis and resolution tracking

## Architecture

```
├── main.py                 # FastAPI application entry point
├── app/
│   ├── database.py         # Database connection and configuration
│   ├── models/             # Pydantic schemas
│   ├── routers/            # API endpoint implementations
│   │   ├── scenarios.py    # Demo scenario endpoints
│   │   ├── items.py        # Inventory item APIs
│   │   ├── alerts.py       # Alert management
│   │   ├── metrics.py      # KPI and metrics APIs
│   │   ├── facilities.py   # Healthcare facility APIs
│   │   └── incidents.py    # Incident management
│   └── services/
│       └── ifr_engine.py   # IFR calculation business logic
└── database/               # SQL schema and seed data
```

## Business Logic

### IFR Calculation
```
ATP = max(on_hand - committed, 0) + (allocation_factor × inbound)
IFR = ATP / demand_quantity

Risk Levels:
- CRITICAL: IFR < 0.4
- WARNING: 0.4 ≤ IFR < 0.7
- NORMAL: IFR ≥ 0.7
```

### Days of Cover
```
Days of Cover = current_stock / daily_usage

Risk Levels:
- CRITICAL: < 7 days
- WARNING: 7-14 days
- NORMAL: > 14 days
```

## Testing

```bash
# Install test dependencies
pip install pytest pytest-asyncio httpx

# Run tests
pytest tests/ -v

# Test specific endpoints
pytest tests/test_scenarios.py::test_distributor_feed_risk -v
```

## Development

The API is built with:
- **FastAPI**: Modern, fast web framework
- **PostgreSQL**: Reliable RDBMS with JSONB support
- **SQLAlchemy**: Database ORM
- **Pydantic**: Data validation and serialization
- **uvicorn**: ASGI server

## Production Deployment

1. **Environment Variables**
   ```bash
   DATABASE_URL=postgresql://user:pass@host:5432/db
   API_HOST=0.0.0.0
   API_PORT=8000
   LOG_LEVEL=INFO
   ```

2. **Docker Deployment**
   ```dockerfile
   FROM python:3.9-slim
   COPY requirements.txt .
   RUN pip install -r requirements.txt
   COPY . .
   CMD ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8000"]
   ```

3. **Health Checks**
   - `/health` - Database connectivity and service status
   - `/` - Basic API information

## Support

For issues and development questions, refer to the project documentation or contact the development team.