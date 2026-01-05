#!/usr/bin/env python3
"""
Load Trapeze JSON files into PostgreSQL database
Usage: python3 load-trapeze-json.py
"""

import json
import sys
import os

try:
    import psycopg2
    from psycopg2.extras import execute_batch
except ImportError:
    print("❌ Error: psycopg2 not installed")
    print()
    print("Install with:")
    print("  pip3 install psycopg2-binary")
    print()
    print("Or on Mac:")
    print("  brew install postgresql")
    print("  pip3 install psycopg2")
    sys.exit(1)

# Configuration
DB_CONFIG = {
    'host': 'localhost',
    'port': 5434,
    'database': 'trapeze',
    'user': 'trapeze',
    'password': 'TrapezePassword123'
}

JSON_DIR = 'data/trapeze-json'

# Tables to load (in dependency order)
TABLES = [
    ('trapeze_signup_periods.json', 'trapeze_signup_periods'),
    ('trapeze_active_stops.json', 'trapeze_active_stops'),
    ('trapeze_master_lines.json', 'trapeze_master_lines'),
    ('trapeze_master_patterns.json', 'trapeze_master_patterns'),
    ('trapeze_lines.json', 'trapeze_lines'),
    ('trapeze_line_stops.json', 'trapeze_line_stops'),
    ('trapeze_stop_pattern.json', 'trapeze_stop_pattern'),
    # ('trapeze_stop_pattern_flags.json', 'trapeze_stop_pattern_flags'),  # May not exist
    ('trapeze_trips.json', 'trapeze_trips'),
]

def load_json_file(filepath):
    """Load JSON file"""
    print(f"  📂 Reading {filepath}")
    with open(filepath, 'r') as f:
        data = json.load(f)
    print(f"  ✓ Loaded {len(data):,} rows")
    return data

def insert_data(cursor, table_name, data):
    """Insert data into PostgreSQL table"""
    if not data:
        print(f"  ⚠️  No data to insert")
        return 0

    # Get columns from first row
    columns = list(data[0].keys())
    placeholders = ','.join(['%s'] * len(columns))
    column_list = ','.join(columns)

    # Build INSERT statement
    insert_sql = f"INSERT INTO {table_name} ({column_list}) VALUES ({placeholders})"

    # Prepare values
    values = [[row.get(col) for col in columns] for row in data]

    # Insert in batches
    batch_size = 1000
    total = len(values)

    print(f"  💾 Inserting {total:,} rows into {table_name}")

    for i in range(0, total, batch_size):
        batch = values[i:i+batch_size]
        execute_batch(cursor, insert_sql, batch, page_size=batch_size)

        inserted = min(i + batch_size, total)
        if inserted % 10000 == 0 or inserted == total:
            print(f"     Inserted {inserted:,} / {total:,} rows")

    return total

def main():
    print("╔═══════════════════════════════════════════════════════╗")
    print("║  Load Trapeze JSON → PostgreSQL                      ║")
    print("╚═══════════════════════════════════════════════════════╝")
    print()

    # Check JSON directory
    if not os.path.exists(JSON_DIR):
        print(f"❌ Error: {JSON_DIR} directory not found")
        sys.exit(1)

    # Connect to PostgreSQL
    print("🔌 Connecting to PostgreSQL...")
    try:
        conn = psycopg2.connect(**DB_CONFIG)
        cursor = conn.cursor()
        print("✓ Connected to trapeze-postgres:5434")
        print()
    except Exception as e:
        print(f"❌ Connection failed: {e}")
        sys.exit(1)

    total_rows = 0

    # Load each table
    for json_file, table_name in TABLES:
        filepath = os.path.join(JSON_DIR, json_file)

        if not os.path.exists(filepath):
            print(f"⚠️  Skipping {json_file} (not found)")
            continue

        print(f"{'='*60}")
        print(f"Loading: {json_file} → {table_name}")
        print(f"{'='*60}")

        try:
            # Load JSON
            data = load_json_file(filepath)

            # Truncate table
            cursor.execute(f"TRUNCATE TABLE {table_name} CASCADE")
            conn.commit()
            print(f"  🗑️  Truncated {table_name}")

            # Insert data
            rows_inserted = insert_data(cursor, table_name, data)
            conn.commit()

            print(f"  ✅ Loaded {rows_inserted:,} rows")
            total_rows += rows_inserted

        except Exception as e:
            print(f"  ❌ Error loading {json_file}: {e}")
            conn.rollback()
            continue

        print()

    # Close connection
    cursor.close()
    conn.close()

    print("╔═══════════════════════════════════════════════════════╗")
    print("║  Loading Complete!                                    ║")
    print("╚═══════════════════════════════════════════════════════╝")
    print()
    print(f"Total rows loaded: {total_rows:,}")
    print()
    print("Next steps:")
    print("  1. Create transformation views: psql -f trapeze-gtfs-views.sql")
    print("  2. Run transformer: ./gradlew runTrapezeGTFSTransformer")
    print("  3. Extract GTFS: ./flink-extract.sh")

if __name__ == '__main__':
    main()
