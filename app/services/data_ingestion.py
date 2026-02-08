"""
Data Ingestion Pipeline for Distributor Feeds
Handles EDI transaction files and branch snapshot data
"""

import csv
import json
from decimal import Decimal
from typing import Dict, List, Optional, Tuple
from datetime import datetime, timedelta
import logging
from pathlib import Path
from app.database import database
from app.services.ifr_engine import IFREngine
from app.services.action_engine import ActionEngine

logger = logging.getLogger(__name__)

class DataIngestionPipeline:
    """Service for ingesting distributor feed data and triggering business logic"""

    def __init__(self):
        self.ifr_engine = IFREngine()
        self.action_engine = ActionEngine()

    async def process_branch_snapshot_file(self, file_path: str, distributor_code: str) -> Dict:
        """
        Process a branch snapshot CSV file from a distributor
        Updates IFR calculations and triggers alerts as needed
        """
        try:
            file_name = Path(file_path).name
            processing_start = datetime.utcnow()

            # Create ingestion log entry
            ingestion_id = await self._create_ingestion_log(
                feed_type="branch_snapshot",
                distributor_code=distributor_code,
                file_name=file_name,
                status="processing"
            )

            records_processed = 0
            records_successful = 0
            records_failed = 0
            alerts_generated = []
            errors = []

            # Process CSV file
            with open(file_path, 'r') as csvfile:
                reader = csv.DictReader(csvfile)

                for row in reader:
                    records_processed += 1
                    try:
                        # Process individual snapshot record
                        result = await self._process_snapshot_record(row, distributor_code)
                        if result['success']:
                            records_successful += 1
                            if result.get('alert_id'):
                                alerts_generated.append(result['alert_id'])
                        else:
                            records_failed += 1
                            errors.append(result.get('error', 'Unknown error'))

                    except Exception as e:
                        records_failed += 1
                        errors.append(f"Row {records_processed}: {str(e)}")
                        logger.error(f"Error processing snapshot record: {e}")

            # Update ingestion log
            processing_end = datetime.utcnow()
            summary_stats = {
                "records_processed": records_processed,
                "records_successful": records_successful,
                "records_failed": records_failed,
                "alerts_generated": len(alerts_generated),
                "processing_duration_seconds": (processing_end - processing_start).total_seconds()
            }

            await self._update_ingestion_log(
                ingestion_id=ingestion_id,
                records_processed=records_processed,
                records_successful=records_successful,
                records_failed=records_failed,
                processing_completed_at=processing_end,
                status="completed" if records_failed == 0 else "partial",
                error_details={"errors": errors[:10]} if errors else None,  # Limit errors stored
                summary_stats=summary_stats
            )

            logger.info(f"Processed branch snapshot file {file_name}: {records_successful}/{records_processed} successful")

            return {
                "ingestion_id": ingestion_id,
                "file_name": file_name,
                "distributor_code": distributor_code,
                "processing_summary": summary_stats,
                "alerts_generated": alerts_generated,
                "status": "completed" if records_failed == 0 else "partial"
            }

        except Exception as e:
            logger.error(f"Error processing branch snapshot file {file_path}: {e}")
            # Update ingestion log with failure
            if 'ingestion_id' in locals():
                await self._update_ingestion_log(
                    ingestion_id=ingestion_id,
                    status="failed",
                    error_details={"error": str(e)},
                    processing_completed_at=datetime.utcnow()
                )
            raise

    async def _process_snapshot_record(self, row: Dict, distributor_code: str) -> Dict:
        """
        Process a single branch snapshot record
        """
        try:
            # Parse snapshot data
            snapshot_date = datetime.fromisoformat(row['snapshot_date'].replace('Z', '+00:00'))
            branch_code = row['branch_code']
            item_sku = row['item_sku']
            branch_on_hand = int(row['branch_on_hand'])
            committed = int(row['committed'])
            inbound = int(row['inbound'])
            allocation_factor = Decimal(row['allocation_factor'])
            demand_quantity = int(row.get('demand_quantity', 50))  # Default demand

            # Get item ID from SKU
            item_query = "SELECT id FROM inventory_items WHERE sku = :sku"
            item_result = await database.fetch_one(item_query, values={"sku": item_sku})

            if not item_result:
                return {"success": False, "error": f"Item {item_sku} not found"}

            item_id = item_result['id']

            # Insert branch snapshot record
            insert_snapshot_query = """
            INSERT INTO branch_snapshots (
                snapshot_date, branch_code, item_id, branch_on_hand, committed,
                inbound, allocation_factor, demand_quantity, next_branch_eta
            ) VALUES (
                :snapshot_date, :branch_code, :item_id, :branch_on_hand, :committed,
                :inbound, :allocation_factor, :demand_quantity, :next_branch_eta
            )
            ON CONFLICT (snapshot_date, branch_code, item_id) DO UPDATE SET
                branch_on_hand = EXCLUDED.branch_on_hand,
                committed = EXCLUDED.committed,
                inbound = EXCLUDED.inbound,
                allocation_factor = EXCLUDED.allocation_factor,
                demand_quantity = EXCLUDED.demand_quantity,
                next_branch_eta = EXCLUDED.next_branch_eta
            """

            next_eta = snapshot_date + timedelta(hours=24)  # Default next delivery

            await database.execute(insert_snapshot_query, values={
                "snapshot_date": snapshot_date,
                "branch_code": branch_code,
                "item_id": item_id,
                "branch_on_hand": branch_on_hand,
                "committed": committed,
                "inbound": inbound,
                "allocation_factor": allocation_factor,
                "demand_quantity": demand_quantity,
                "next_branch_eta": next_eta
            })

            # Calculate IFR and determine if alert needed
            atp = self.ifr_engine.calculate_atp(branch_on_hand, committed, inbound, allocation_factor)
            ifr = self.ifr_engine.calculate_ifr(atp, demand_quantity)
            risk_level = self.ifr_engine.determine_risk_level(ifr)

            # Store IFR calculation
            await self._store_ifr_calculation(
                item_id=item_id,
                branch_code=branch_code,
                branch_on_hand=branch_on_hand,
                committed=committed,
                inbound=inbound,
                allocation_factor=allocation_factor,
                demand_quantity=demand_quantity,
                snapshot_source=f"branch_snapshot_{snapshot_date.strftime('%Y%m%d_%H%M')}"
            )

            # Check if alert needed for facilities using this item
            alert_id = None
            if risk_level.value in ['CRITICAL', 'WARNING']:
                alert_id = await self._check_and_create_facility_alerts(item_id, risk_level, ifr, atp)

            return {
                "success": True,
                "item_sku": item_sku,
                "ifr": float(ifr) if ifr else None,
                "risk_level": risk_level.value,
                "alert_id": alert_id
            }

        except Exception as e:
            logger.error(f"Error processing snapshot record: {e}")
            return {"success": False, "error": str(e)}

    async def _store_ifr_calculation(self, **kwargs) -> str:
        """Store IFR calculation in database"""
        # Find a representative facility for this item (using first facility that has it)
        facility_query = """
        SELECT facility_id FROM facility_inventory
        WHERE item_id = :item_id
        LIMIT 1
        """
        facility_result = await database.fetch_one(facility_query, values={"item_id": kwargs['item_id']})

        if not facility_result:
            logger.warning(f"No facility found for item {kwargs['item_id']}")
            return None

        facility_id = facility_result['facility_id']

        insert_query = """
        INSERT INTO ifr_calculations (
            facility_id, item_id, branch_code, branch_on_hand, committed,
            inbound, allocation_factor, demand_quantity, snapshot_source, calculated_at
        ) VALUES (
            :facility_id, :item_id, :branch_code, :branch_on_hand, :committed,
            :inbound, :allocation_factor, :demand_quantity, :snapshot_source, NOW()
        )
        """

        await database.execute(insert_query, values={
            "facility_id": facility_id,
            **kwargs
        })

    async def _check_and_create_facility_alerts(self, item_id: str, risk_level, ifr: Decimal, atp: int) -> Optional[str]:
        """
        Check if any facilities need alerts for this item and create them
        """
        # Get facilities that have this item
        facilities_query = """
        SELECT DISTINCT fi.facility_id, f.name as facility_name
        FROM facility_inventory fi
        JOIN healthcare_facilities f ON fi.facility_id = f.id
        WHERE fi.item_id = :item_id
        """

        facilities = await database.fetch_all(facilities_query, values={"item_id": item_id})

        alert_id = None
        for facility in facilities:
            facility_id = facility['facility_id']

            # Check if alert already exists
            existing_alert_query = """
            SELECT id FROM alerts
            WHERE facility_id = :facility_id
              AND alert_type = 'immediate_fill_ratio'
              AND status = 'active'
              AND message LIKE '%' || (SELECT sku FROM inventory_items WHERE id = :item_id) || '%'
            """

            existing = await database.fetch_one(
                existing_alert_query,
                values={"facility_id": facility_id, "item_id": item_id}
            )

            if not existing:
                # Create new alert
                ifr_data = {
                    'ifr': float(ifr) if ifr else None,
                    'atp': atp,
                    'risk_level': risk_level.value
                }
                alert_id = await self.ifr_engine.trigger_ifr_alert(facility_id, item_id, ifr_data)

        return alert_id

    async def process_order_status_file(self, file_path: str, distributor_code: str) -> Dict:
        """
        Process order status (855 EDI) file from distributor
        Updates purchase order statuses
        """
        try:
            file_name = Path(file_path).name
            processing_start = datetime.utcnow()

            ingestion_id = await self._create_ingestion_log(
                feed_type="order_status",
                distributor_code=distributor_code,
                file_name=file_name,
                status="processing"
            )

            records_processed = 0
            records_successful = 0
            records_failed = 0
            errors = []

            with open(file_path, 'r') as csvfile:
                reader = csv.DictReader(csvfile)

                for row in reader:
                    records_processed += 1
                    try:
                        # Update purchase order status
                        po_number = row['po_number']
                        line_number = int(row['line_number'])
                        status = row['status']
                        quantity_accepted = int(row.get('quantity_accepted', 0))
                        quantity_backordered = int(row.get('quantity_backordered', 0))
                        expected_ship_date = row.get('expected_ship_date')

                        update_query = """
                        UPDATE purchase_order_lines
                        SET
                            status = :status,
                            quantity_accepted = :quantity_accepted,
                            quantity_backordered = :quantity_backordered,
                            expected_ship_date = :expected_ship_date,
                            updated_at = NOW()
                        WHERE order_id = (
                            SELECT id FROM purchase_orders WHERE po_number = :po_number
                        ) AND line_number = :line_number
                        """

                        result = await database.execute(update_query, values={
                            "po_number": po_number,
                            "line_number": line_number,
                            "status": status,
                            "quantity_accepted": quantity_accepted,
                            "quantity_backordered": quantity_backordered,
                            "expected_ship_date": datetime.fromisoformat(expected_ship_date) if expected_ship_date else None
                        })

                        if result > 0:
                            records_successful += 1
                        else:
                            records_failed += 1
                            errors.append(f"PO {po_number} line {line_number} not found")

                    except Exception as e:
                        records_failed += 1
                        errors.append(f"Row {records_processed}: {str(e)}")

            # Update ingestion log
            processing_end = datetime.utcnow()
            summary_stats = {
                "records_processed": records_processed,
                "records_successful": records_successful,
                "records_failed": records_failed,
                "pos_updated": records_successful
            }

            await self._update_ingestion_log(
                ingestion_id=ingestion_id,
                records_processed=records_processed,
                records_successful=records_successful,
                records_failed=records_failed,
                processing_completed_at=processing_end,
                status="completed" if records_failed == 0 else "partial",
                error_details={"errors": errors[:10]} if errors else None,
                summary_stats=summary_stats
            )

            return {
                "ingestion_id": ingestion_id,
                "file_name": file_name,
                "processing_summary": summary_stats,
                "status": "completed" if records_failed == 0 else "partial"
            }

        except Exception as e:
            logger.error(f"Error processing order status file: {e}")
            raise

    async def _create_ingestion_log(self, feed_type: str, distributor_code: str, file_name: str, status: str) -> str:
        """Create a new ingestion log entry"""
        ingestion_id = f"ing-{datetime.utcnow().strftime('%Y%m%d-%H%M%S')}-{distributor_code}"

        insert_query = """
        INSERT INTO distributor_feed_ingestion (
            id, feed_type, distributor_code, file_name, processing_started_at, status
        ) VALUES (
            :id, :feed_type, :distributor_code, :file_name, NOW(), :status
        )
        """

        await database.execute(insert_query, values={
            "id": ingestion_id,
            "feed_type": feed_type,
            "distributor_code": distributor_code,
            "file_name": file_name,
            "status": status
        })

        return ingestion_id

    async def _update_ingestion_log(self, ingestion_id: str, **kwargs):
        """Update ingestion log with results"""
        update_fields = []
        values = {"ingestion_id": ingestion_id}

        for field, value in kwargs.items():
            if value is not None:
                if field in ['error_details', 'summary_stats']:
                    update_fields.append(f"{field} = :_{field}::jsonb")
                    values[f"_{field}"] = json.dumps(value)
                else:
                    update_fields.append(f"{field} = :{field}")
                    values[field] = value

        if update_fields:
            update_query = f"""
            UPDATE distributor_feed_ingestion
            SET {', '.join(update_fields)}
            WHERE id = :ingestion_id
            """

            await database.execute(update_query, values=values)

    async def get_ingestion_status(self, ingestion_id: str) -> Optional[Dict]:
        """Get status of a specific ingestion job"""
        query = """
        SELECT * FROM distributor_feed_ingestion
        WHERE id = :ingestion_id
        """

        result = await database.fetch_one(query, values={"ingestion_id": ingestion_id})

        if result:
            return {
                "id": result['id'],
                "feed_type": result['feed_type'],
                "distributor_code": result['distributor_code'],
                "file_name": result['file_name'],
                "records_processed": result['records_processed'],
                "records_successful": result['records_successful'],
                "records_failed": result['records_failed'],
                "processing_started_at": result['processing_started_at'].isoformat() if result['processing_started_at'] else None,
                "processing_completed_at": result['processing_completed_at'].isoformat() if result['processing_completed_at'] else None,
                "status": result['status'],
                "error_details": result['error_details'],
                "summary_stats": result['summary_stats']
            }

        return None

    async def get_recent_ingestions(self, hours: int = 24, distributor_code: Optional[str] = None) -> List[Dict]:
        """Get recent ingestion jobs"""
        base_query = """
        SELECT
            id, feed_type, distributor_code, file_name, records_processed,
            records_successful, records_failed, processing_started_at,
            processing_completed_at, status, summary_stats
        FROM distributor_feed_ingestion
        WHERE processing_started_at >= :start_time
        """

        values = {"start_time": datetime.utcnow() - timedelta(hours=hours)}

        if distributor_code:
            base_query += " AND distributor_code = :distributor_code"
            values["distributor_code"] = distributor_code

        base_query += " ORDER BY processing_started_at DESC"

        results = await database.fetch_all(base_query, values=values)

        return [
            {
                "id": row['id'],
                "feed_type": row['feed_type'],
                "distributor_code": row['distributor_code'],
                "file_name": row['file_name'],
                "records_processed": row['records_processed'],
                "records_successful": row['records_successful'],
                "records_failed": row['records_failed'],
                "processing_started_at": row['processing_started_at'].isoformat() if row['processing_started_at'] else None,
                "processing_completed_at": row['processing_completed_at'].isoformat() if row['processing_completed_at'] else None,
                "status": row['status'],
                "summary_stats": row['summary_stats']
            }
            for row in results
        ]