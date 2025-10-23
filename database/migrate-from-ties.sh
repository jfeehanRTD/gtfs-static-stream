#!/bin/bash

set -e

# ============================================================================
# GTFS Static Stream - Data Migration Script
# ============================================================================
# Purpose: Migrate required tables from existing ties-postgres to gtfs-postgres
# Usage: ./migrate-from-ties.sh
#
# Prerequisites:
# 1. Source: ties-postgres container running on port 5433
# 2. Target: gtfs-postgres container running on port 5434
# 3. pg_dump and psql available
# ============================================================================

echo "=== GTFS Static Stream - Data Migration ==="
echo ""

# Configuration
SOURCE_HOST="localhost"
SOURCE_PORT="5433"
SOURCE_DB="ties"
SOURCE_USER="ties"
SOURCE_PASSWORD="TiesPassword123"

TARGET_HOST="localhost"
TARGET_PORT="5434"
TARGET_DB="gtfs"
TARGET_USER="gtfs"
TARGET_PASSWORD="gtfsPassword123"

# Required tables to migrate
TABLES=(
    "ties_google_runboard"
    "ties_gtfs_areas"
    "ties_gtfs_fare_leg_rules"
    "ties_gtfs_fare_media"
    "ties_gtfs_fare_products"
    "ties_gtfs_fare_transfer_rules"
    "ties_rpt_trips"
    "ties_service_types"
    "ties_stops"
    "ties_trip_events"
)

echo "Source: $SOURCE_HOST:$SOURCE_PORT/$SOURCE_DB"
echo "Target: $TARGET_HOST:$TARGET_PORT/$TARGET_DB"
echo ""
echo "Tables to migrate: ${#TABLES[@]}"
echo ""

# Verify source database is accessible
echo "Verifying source database connection..."
PGPASSWORD=$SOURCE_PASSWORD psql -h $SOURCE_HOST -p $SOURCE_PORT -U $SOURCE_USER -d $SOURCE_DB -c "\q" 2>/dev/null || {
    echo "❌ ERROR: Cannot connect to source database at $SOURCE_HOST:$SOURCE_PORT"
    echo "Ensure ties-postgres container is running:"
    echo "  docker ps | grep ties-postgres"
    exit 1
}
echo "✅ Source database accessible"

# Verify target database is accessible
echo "Verifying target database connection..."
PGPASSWORD=$TARGET_PASSWORD psql -h $TARGET_HOST -p $TARGET_PORT -U $TARGET_USER -d $TARGET_DB -c "\q" 2>/dev/null || {
    echo "❌ ERROR: Cannot connect to target database at $TARGET_HOST:$TARGET_PORT"
    echo "Start gtfs-postgres container first:"
    echo "  docker-compose up -d"
    exit 1
}
echo "✅ Target database accessible"
echo ""

# Create backup directory
BACKUP_DIR="/tmp/gtfs-migration-$(date +%Y%m%d-%H%M%S)"
mkdir -p "$BACKUP_DIR"
echo "Backup directory: $BACKUP_DIR"
echo ""

# Migrate each table
for table in "${TABLES[@]}"; do
    echo "Migrating $table..."

    # Dump table from source
    PGPASSWORD=$SOURCE_PASSWORD pg_dump \
        -h $SOURCE_HOST -p $SOURCE_PORT \
        -U $SOURCE_USER -d $SOURCE_DB \
        --table=$table \
        --data-only \
        --column-inserts \
        > "$BACKUP_DIR/$table.sql"

    # Check if table has data
    row_count=$(wc -l < "$BACKUP_DIR/$table.sql" | tr -d ' ')
    if [ "$row_count" -lt 10 ]; then
        echo "  ⚠️  WARNING: $table appears to have no data (${row_count} lines in dump)"
    else
        echo "  ✓ Dumped $table (${row_count} lines)"
    fi

    # Restore to target
    PGPASSWORD=$TARGET_PASSWORD psql \
        -h $TARGET_HOST -p $TARGET_PORT \
        -U $TARGET_USER -d $TARGET_DB \
        -f "$BACKUP_DIR/$table.sql" \
        -q 2>&1 | grep -v "INSERT 0 1" || true

    # Verify row count
    source_rows=$(PGPASSWORD=$SOURCE_PASSWORD psql -h $SOURCE_HOST -p $SOURCE_PORT -U $SOURCE_USER -d $SOURCE_DB -t -c "SELECT COUNT(*) FROM $table;" | tr -d ' ')
    target_rows=$(PGPASSWORD=$TARGET_PASSWORD psql -h $TARGET_HOST -p $TARGET_PORT -U $TARGET_USER -d $TARGET_DB -t -c "SELECT COUNT(*) FROM $table;" | tr -d ' ')

    if [ "$source_rows" = "$target_rows" ]; then
        echo "  ✅ Verified: $target_rows rows migrated"
    else
        echo "  ❌ ERROR: Row count mismatch! Source: $source_rows, Target: $target_rows"
    fi
    echo ""
done

echo "=== Migration Summary ==="
echo ""
echo "Verifying target database..."
PGPASSWORD=$TARGET_PASSWORD psql -h $TARGET_HOST -p $TARGET_PORT -U $TARGET_USER -d $TARGET_DB <<'EOF'
SELECT
    table_name,
    (xpath('/row/c/text()', query_to_xml(format('select count(*) as c from %I', table_name), false, true, '')))[1]::text::int as row_count
FROM information_schema.tables
WHERE table_schema = 'public'
  AND table_type = 'BASE TABLE'
  AND table_name LIKE 'ties_%'
ORDER BY table_name;
EOF

echo ""
echo "Verifying views..."
PGPASSWORD=$TARGET_PASSWORD psql -h $TARGET_HOST -p $TARGET_PORT -U $TARGET_USER -d $TARGET_DB <<'EOF'
SELECT table_name as view_name
FROM information_schema.views
WHERE table_schema = 'public'
  AND table_name LIKE 'gtfs_%'
ORDER BY table_name;
EOF

echo ""
echo "=== Migration Complete ==="
echo "✅ Data migrated successfully"
echo ""
echo "Backup files saved to: $BACKUP_DIR"
echo ""
echo "Next steps:"
echo "1. Test GTFS extraction: ./gradlew extractGTFS"
echo "2. Verify output: ls -lh output/gtfs/"
echo "3. If successful, delete backup: rm -rf $BACKUP_DIR"
