"""
Deep SKAI Backend API - Healthcare Supply Chain Risk Management
Main FastAPI application for UNC Health Distributor Feed Demo
"""

from fastapi import FastAPI, HTTPException, Depends
from fastapi.middleware.cors import CORSMiddleware
from contextlib import asynccontextmanager
import logging
from app.database import database, init_db
from app.routers import scenarios, items, alerts, metrics, facilities, incidents, health, actions, demo

# Configure logging
logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

@asynccontextmanager
async def lifespan(app: FastAPI):
    """Database connection lifecycle management"""
    logger.info("Starting Deep SKAI Backend...")
    await database.connect()
    await init_db()
    logger.info("Database connected successfully")
    yield
    logger.info("Shutting down Deep SKAI Backend...")
    await database.disconnect()

# Create FastAPI application
app = FastAPI(
    title="Deep SKAI Backend API",
    description="Healthcare Supply Chain Risk Management API for UNC Health Demo",
    version="1.0.0",
    lifespan=lifespan
)

# Configure CORS for frontend integration
app.add_middleware(
    CORSMiddleware,
    allow_origins=["http://localhost:3000", "http://localhost:5173"],  # React dev servers
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Include API routers
app.include_router(scenarios.router, prefix="/api/scenarios", tags=["Scenarios"])
app.include_router(items.router, prefix="/api/items", tags=["Items"])
app.include_router(alerts.router, prefix="/api/alerts", tags=["Alerts"])
app.include_router(metrics.router, prefix="/api/metrics", tags=["Metrics"])
app.include_router(facilities.router, prefix="/api/facilities", tags=["Facilities"])
app.include_router(incidents.router, prefix="/api/incidents", tags=["Incidents"])
app.include_router(health.router, tags=["Health & Monitoring"])
app.include_router(actions.router, prefix="/api/actions", tags=["Action Management"])
app.include_router(demo.router, prefix="/api/demo", tags=["Demo Management"])

@app.get("/")
async def root():
    """Health check endpoint"""
    return {
        "message": "Deep SKAI Backend API",
        "version": "1.0.0",
        "status": "running",
        "demo": "UNC Health Distributor Feed"
    }

# Health check endpoints are now in health.router

if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8000)