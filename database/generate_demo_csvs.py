#!/usr/bin/env python3
"""
Generate CSV files for EDI transactions and branch snapshots
Supports the Distributor Feed demo with realistic data patterns
"""

import csv
import json
from datetime import datetime, timedelta
from decimal import Decimal
import random
import uuid

# Demo SKU definitions
DEMO_SKUS = {
    'SKUA': {
        'id': '55555555-5555-5555-5555-555555555001',
        'name': 'Advanced Surgical Kit A',
        'unit_cost': 425.00,
        'catalog_number': 'ASK-A-2024'
    },
    'SKUA-ALT': {
        'id': '55555555-5555-5555-5555-555555555002',
        'name': 'Advanced Surgical Kit A (Alternative)',
        'unit_cost': 450.00,
        'catalog_number': 'ASK-A-ALT-24'
    },
    'SKUA-ALT2': {
        'id': '55555555-5555-5555-5555-555555555003',
        'name': 'Advanced Surgical Kit A (Alternative 2)',
        'unit_cost': 475.00,
        'catalog_number': 'ASK-A-ENH-24'
    },
    'SKUB': {
        'id': '55555555-5555-5555-5555-555555555004',
        'name': 'Cardiovascular Catheter Kit B',
        'unit_cost': 850.00,
        'catalog_number': 'CCK-B-2024'
    }
}

# UNC Facilities
UNC_FACILITIES = {
    'UNC-CH': {
        'id': '22222222-2222-2222-2222-222222222001',
        'name': 'UNC Medical Center',
        'code': 'CH'
    },
    'UNC-HB': {
        'id': '22222222-2222-2222-2222-222222222003',
        'name': 'UNC Hospitals Hillsborough Campus',
        'code': 'HB'
    },
    'UNC-REX': {
        'id': '22222222-2222-2222-2222-222222222002',
        'name': 'UNC REX Hospital',
        'code': 'REX'
    }
}

# Distributors
DISTRIBUTORS = {
    'MED': {
        'id': '33333333-3333-3333-3333-333333333001',
        'name': 'Medline Industries (Triangle Branch)',
        'branch_code': 'MED-NC-TRI'
    },
    'CAR': {
        'id': '33333333-3333-3333-3333-333333333002',
        'name': 'Cardinal Health',
        'branch_code': 'CAR-NC-001'
    },
    'OWM': {
        'id': '33333333-3333-3333-3333-333333333003',
        'name': 'Owens & Minor',
        'branch_code': 'OWM-NC-001'
    },
    'MCK': {
        'id': '33333333-3333-3333-3333-333333333004',
        'name': 'McKesson Corporation',
        'branch_code': 'MCK-NC-001'
    }
}

def generate_orders_850():
    """Generate orders_850.csv - Purchase Orders"""
    orders = []

    # Generate 90 days of orders
    start_date = datetime(2024, 1, 1)
    end_date = datetime(2024, 3, 20)

    po_counter = 1
    current_date = start_date

    while current_date <= end_date:
        # Generate 1-3 orders per week
        if random.random() < 0.4:  # 40% chance of order on any given day
            for facility_code, facility in UNC_FACILITIES.items():
                if random.random() < 0.3:  # 30% chance this facility orders today
                    supplier_code = random.choice(list(DISTRIBUTORS.keys()))
                    supplier = DISTRIBUTORS[supplier_code]

                    po_number = f"PO-{facility['code']}-2024-{po_counter:03d}"
                    need_by_date = current_date + timedelta(days=random.randint(7, 14))

                    # Select SKUs for this order
                    num_skus = random.randint(1, 3)
                    selected_skus = random.sample(list(DEMO_SKUS.keys()), num_skus)

                    total_amount = 0
                    for sku in selected_skus:
                        sku_data = DEMO_SKUS[sku]
                        qty = random.randint(10, 50)
                        total_amount += qty * sku_data['unit_cost']

                    orders.append({
                        'po_number': po_number,
                        'facility_id': facility['id'],
                        'facility_name': facility['name'],
                        'supplier_id': supplier['id'],
                        'supplier_name': supplier['name'],
                        'order_date': current_date.strftime('%Y-%m-%d'),
                        'need_by_date': need_by_date.strftime('%Y-%m-%d'),
                        'total_amount': f"{total_amount:.2f}",
                        'skus': ','.join(selected_skus),
                        'status': 'complete' if current_date < datetime(2024, 3, 15) else random.choice(['confirmed', 'submitted'])
                    })

                    po_counter += 1

        current_date += timedelta(days=1)

    # Write CSV
    with open('orders_850.csv', 'w', newline='') as f:
        writer = csv.DictWriter(f, fieldnames=[
            'po_number', 'facility_id', 'facility_name', 'supplier_id', 'supplier_name',
            'order_date', 'need_by_date', 'total_amount', 'skus', 'status'
        ])
        writer.writeheader()
        writer.writerows(orders)

    print(f"Generated {len(orders)} purchase orders in orders_850.csv")
    return orders

def generate_order_status_855(orders):
    """Generate order_status_855.csv - Order Acknowledgments"""
    acknowledgments = []

    for order in orders:
        if order['status'] in ['complete', 'confirmed']:
            # Create acknowledgment for each SKU
            skus = order['skus'].split(',')

            for sku in skus:
                sku_data = DEMO_SKUS[sku]
                qty_ordered = random.randint(10, 50)

                # Determine acknowledgment scenario
                if sku == 'SKUA' and order['order_date'] >= '2024-03-15':
                    # Critical shortage scenario
                    qty_confirmed = random.randint(5, 15)
                    qty_backordered = qty_ordered - qty_confirmed
                    status_code = 'BP'  # Backordered/Partial
                    promised_eta = '2024-04-15' if qty_backordered > 0 else ''
                    notes = 'Manufacturing constraint - limited availability'
                elif sku == 'SKUB' and order['order_date'] >= '2024-03-10':
                    # Warning scenario
                    qty_confirmed = int(qty_ordered * 0.6)
                    qty_backordered = qty_ordered - qty_confirmed
                    status_code = 'BP'
                    promised_eta = '2024-03-30' if qty_backordered > 0 else ''
                    notes = 'Partial availability - balance on 1 week delay'
                else:
                    # Normal scenario
                    qty_confirmed = qty_ordered
                    qty_backordered = 0
                    status_code = 'AC'  # Accepted
                    promised_eta = order['need_by_date']
                    notes = 'Order confirmed'

                acknowledgments.append({
                    'po_number': order['po_number'],
                    'sku': sku,
                    'item_id': sku_data['id'],
                    'qty_ordered': qty_ordered,
                    'qty_confirmed': qty_confirmed,
                    'qty_backordered': qty_backordered,
                    'promised_eta': promised_eta,
                    'status_code': status_code,
                    'ack_date': order['order_date'],
                    'notes': notes
                })

    # Write CSV
    with open('order_status_855.csv', 'w', newline='') as f:
        writer = csv.DictWriter(f, fieldnames=[
            'po_number', 'sku', 'item_id', 'qty_ordered', 'qty_confirmed',
            'qty_backordered', 'promised_eta', 'status_code', 'ack_date', 'notes'
        ])
        writer.writeheader()
        writer.writerows(acknowledgments)

    print(f"Generated {len(acknowledgments)} order acknowledgments in order_status_855.csv")
    return acknowledgments

def generate_asn_856(orders):
    """Generate asn_856.csv - Advance Shipment Notices"""
    asns = []

    for order in orders:
        if order['status'] == 'complete':
            asn_number = f"ASN-{order['po_number'][-7:]}"
            ship_date = datetime.strptime(order['need_by_date'], '%Y-%m-%d') - timedelta(days=1)
            est_arrival = datetime.strptime(order['need_by_date'], '%Y-%m-%d')

            carrier = random.choice(['UPS Healthcare', 'FedEx Medical', 'Cardinal Logistics'])
            tracking = f"{random.randint(1000000000, 9999999999)}"

            asns.append({
                'asn_id': str(uuid.uuid4()),
                'asn_number': asn_number,
                'po_number': order['po_number'],
                'supplier_id': order['supplier_id'],
                'facility_id': order['facility_id'],
                'carrier': carrier,
                'tracking_number': tracking,
                'ship_date': ship_date.strftime('%Y-%m-%d'),
                'est_arrival': est_arrival.strftime('%Y-%m-%d'),
                'temperature_c_min': '2' if 'SKUB' in order['skus'] else '',
                'temperature_c_max': '8' if 'SKUB' in order['skus'] else '',
                'notes': 'Temperature controlled' if 'SKUB' in order['skus'] else 'Standard delivery'
            })

    # Write CSV
    with open('asn_856.csv', 'w', newline='') as f:
        writer = csv.DictWriter(f, fieldnames=[
            'asn_id', 'asn_number', 'po_number', 'supplier_id', 'facility_id',
            'carrier', 'tracking_number', 'ship_date', 'est_arrival',
            'temperature_c_min', 'temperature_c_max', 'notes'
        ])
        writer.writeheader()
        writer.writerows(asns)

    print(f"Generated {len(asns)} advance shipment notices in asn_856.csv")
    return asns

def generate_branch_snapshots():
    """Generate branch_snapshot.csv - Distributor availability with IFR crisis"""
    snapshots = []

    # Generate 72 hours of hourly snapshots for SKUA crisis
    start_time = datetime(2024, 3, 18, 8, 0, 0)  # March 18, 8 AM
    end_time = datetime(2024, 3, 20, 12, 0, 0)   # March 20, 12 PM

    current_time = start_time

    # SKUA crisis pattern: normal -> crisis -> recovery
    skua_data = {
        'normal': {'on_hand': 75, 'committed': 25, 'inbound': 100, 'allocation': 0.8},
        'crisis': {'on_hand': 12, 'committed': 88, 'inbound': 20, 'allocation': 0.1},
        'recovery': {'on_hand': 72, 'committed': 48, 'inbound': 350, 'allocation': 0.9}
    }

    while current_time <= end_time:
        hours_elapsed = (current_time - start_time).total_seconds() / 3600

        # Determine phase based on time
        if hours_elapsed < 16:  # First 16 hours - normal declining to crisis
            phase_progress = hours_elapsed / 16
            on_hand = int(skua_data['normal']['on_hand'] * (1 - phase_progress) +
                         skua_data['crisis']['on_hand'] * phase_progress)
            committed = int(skua_data['normal']['committed'] * (1 - phase_progress) +
                           skua_data['crisis']['committed'] * phase_progress)
            inbound = int(skua_data['normal']['inbound'] * (1 - phase_progress) +
                         skua_data['crisis']['inbound'] * phase_progress)
            allocation = skua_data['normal']['allocation'] * (1 - phase_progress) + \
                        skua_data['crisis']['allocation'] * phase_progress
        elif hours_elapsed < 28:  # Crisis period - worst point
            on_hand = skua_data['crisis']['on_hand']
            committed = skua_data['crisis']['committed']
            inbound = skua_data['crisis']['inbound']
            allocation = skua_data['crisis']['allocation']
        else:  # Recovery period
            phase_progress = min(1.0, (hours_elapsed - 28) / 24)  # 24 hour recovery
            on_hand = int(skua_data['crisis']['on_hand'] * (1 - phase_progress) +
                         skua_data['recovery']['on_hand'] * phase_progress)
            committed = int(skua_data['crisis']['committed'] * (1 - phase_progress) +
                           skua_data['recovery']['committed'] * phase_progress)
            inbound = int(skua_data['crisis']['inbound'] * (1 - phase_progress) +
                         skua_data['recovery']['inbound'] * phase_progress)
            allocation = skua_data['crisis']['allocation'] * (1 - phase_progress) + \
                        skua_data['recovery']['allocation'] * phase_progress

        # Calculate ATP
        atp = max(on_hand - committed, 0) + int(allocation * inbound)

        # Determine next ETA based on phase
        if hours_elapsed < 20:
            eta_date = '2024-03-22'
        elif hours_elapsed < 32:
            eta_date = '2024-03-30' if atp < 10 else '2024-03-25'
        else:
            eta_date = '2024-03-21'

        snapshots.append({
            'sku': 'SKUA',
            'catalog_number': 'ASK-A-2024',
            'branch_code': 'MED-NC-TRI',
            'snapshot_datetime': current_time.strftime('%Y-%m-%d %H:%M:%S'),
            'branch_on_hand': on_hand,
            'committed': committed,
            'inbound': inbound,
            'allocation_factor': f"{allocation:.2f}",
            'atp': atp,
            'next_branch_eta_utc': f"{eta_date} 08:00:00",
            'notes': f"Hours since start: {hours_elapsed:.0f}"
        })

        current_time += timedelta(hours=1)

    # Add some SKUB snapshots for comparison (stable)
    current_time = start_time
    while current_time <= end_time:
        if current_time.hour % 4 == 0:  # Every 4 hours
            # SKUB remains relatively stable
            on_hand = random.randint(28, 45)
            committed = random.randint(20, 35)
            inbound = random.randint(40, 80)
            allocation = round(random.uniform(0.6, 0.8), 2)
            atp = max(on_hand - committed, 0) + int(allocation * inbound)

            snapshots.append({
                'sku': 'SKUB',
                'catalog_number': 'CCK-B-2024',
                'branch_code': 'MED-NC-TRI',
                'snapshot_datetime': current_time.strftime('%Y-%m-%d %H:%M:%S'),
                'branch_on_hand': on_hand,
                'committed': committed,
                'inbound': inbound,
                'allocation_factor': f"{allocation:.2f}",
                'atp': atp,
                'next_branch_eta_utc': '2024-03-23 08:00:00',
                'notes': 'Stable supply'
            })

        current_time += timedelta(hours=1)

    # Write CSV
    with open('branch_snapshot.csv', 'w', newline='') as f:
        writer = csv.DictWriter(f, fieldnames=[
            'sku', 'catalog_number', 'branch_code', 'snapshot_datetime',
            'branch_on_hand', 'committed', 'inbound', 'allocation_factor',
            'atp', 'next_branch_eta_utc', 'notes'
        ])
        writer.writeheader()
        writer.writerows(snapshots)

    print(f"Generated {len(snapshots)} branch snapshots in branch_snapshot.csv")
    return snapshots

def generate_facility_inventory():
    """Generate facility_inventory.csv with days of cover calculations"""
    inventory = []

    for facility_code, facility in UNC_FACILITIES.items():
        for sku, sku_data in DEMO_SKUS.items():
            # Set realistic inventory levels based on facility size
            if facility_code == 'UNC-CH':  # Large facility
                on_hand = random.randint(15, 35)
                par_level = random.randint(40, 60)
                daily_usage = round(random.uniform(2.0, 4.0), 1)
            elif facility_code == 'UNC-REX':  # Medium facility
                on_hand = random.randint(10, 25)
                par_level = random.randint(20, 40)
                daily_usage = round(random.uniform(1.5, 3.0), 1)
            else:  # Small facility
                on_hand = random.randint(2, 8)
                par_level = random.randint(8, 20)
                daily_usage = round(random.uniform(0.5, 1.5), 1)

            # Create some low stock scenarios for demo
            if sku == 'SKUA' and facility_code in ['UNC-CH', 'UNC-HB']:
                on_hand = random.randint(4, 8)  # Low stock scenario
            elif sku == 'SKUA-ALT' and facility_code == 'UNC-CH':
                on_hand = random.randint(6, 10)  # Also low

            days_cover = round(on_hand / daily_usage, 1) if daily_usage > 0 else 999

            inventory.append({
                'facility_id': facility['id'],
                'facility_name': facility['name'],
                'item_id': sku_data['id'],
                'sku': sku,
                'item_name': sku_data['name'],
                'on_hand': on_hand,
                'par_level': par_level,
                'daily_usage': daily_usage,
                'days_of_cover': days_cover,
                'last_counted_at': '2024-03-19 08:00:00',
                'location_code': f"{facility['code']}-{sku[-1]}"
            })

    # Write CSV
    with open('facility_inventory.csv', 'w', newline='') as f:
        writer = csv.DictWriter(f, fieldnames=[
            'facility_id', 'facility_name', 'item_id', 'sku', 'item_name',
            'on_hand', 'par_level', 'daily_usage', 'days_of_cover',
            'last_counted_at', 'location_code'
        ])
        writer.writeheader()
        writer.writerows(inventory)

    print(f"Generated {len(inventory)} facility inventory records in facility_inventory.csv")
    return inventory

def main():
    """Generate all demo CSV files"""
    print("Generating Demo CSV Files for UNC Health Distributor Feed")
    print("=" * 60)

    # Generate in dependency order
    orders = generate_orders_850()
    acknowledgments = generate_order_status_855(orders)
    asns = generate_asn_856(orders)
    snapshots = generate_branch_snapshots()
    inventory = generate_facility_inventory()

    print("\nGeneration Complete!")
    print(f"Total files created: 5")
    print(f"- orders_850.csv: {len(orders)} records")
    print(f"- order_status_855.csv: {len(acknowledgments)} records")
    print(f"- asn_856.csv: {len(asns)} records")
    print(f"- branch_snapshot.csv: {len(snapshots)} records")
    print(f"- facility_inventory.csv: {len(inventory)} records")

    print("\nKey Demo Scenarios:")
    print("- SKUA IFR crisis: March 18-20 with 72-hour recovery")
    print("- SKUB warning scenario: Sustained IFR 0.4-0.7 range")
    print("- Multiple facilities with realistic stock levels")
    print("- Complete EDI 850/855/856 transaction flows")

if __name__ == "__main__":
    main()