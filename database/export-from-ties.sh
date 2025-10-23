#!/bin/bash

set -e

# ============================================================================
# GTFS Static Stream - Data Export Script
# ============================================================================
# Purpose: Export data from existing ties-postgres views to static SQL files
# Usage: ./export-from-ties.sh
#
# This creates a snapshot of current GTFS data that can be loaded into
# any PostgreSQL instance without needing Oracle or the main TIES database.
# ============================================================================

echo "=== GTFS Static Stream - Data Export ==="
echo ""

# Source database configuration
SOURCE_HOST="localhost"
SOURCE_PORT="5433"
SOURCE_DB="ties"
SOURCE_USER="ties"
SOURCE_PASSWORD="TiesPassword123"

# Output directory
OUTPUT_DIR="database/sample-data"
mkdir -p "$OUTPUT_DIR"

echo "Source: $SOURCE_HOST:$SOURCE_PORT/$SOURCE_DB"
echo "Output: $OUTPUT_DIR"
echo ""

# GTFS views to export (16 views)
VIEWS=(
    "ties_google_agency_vw"
    "ties_google_routes_vw"
    "ties_google_trips_vw"
    "ties_google_stops_vw"
    "ties_google_stop_times_vw"
    "ties_google_calendar_vw"
    "ties_google_calendar_dates_vw"
    "ties_google_feed_info_vw"
    "ties_google_fare_media_vw"
    "ties_google_fare_products_vw"
    "ties_google_fare_leg_rules_vw"
    "ties_google_fare_transfer_rules_vw"
    "ties_google_areas_vw"
    "ties_google_stop_areas_vw"
    "ties_google_networks_vw"
    "ties_google_route_networks_vw"
)

# Verify source database is accessible
echo "Verifying source database connection..."
docker exec ties-postgres psql -U $SOURCE_USER -d $SOURCE_DB -c "\q" 2>/dev/null || {
    echo "❌ ERROR: Cannot connect to source database at $SOURCE_HOST:$SOURCE_PORT"
    echo "Ensure ties-postgres container is running:"
    echo "  docker ps | grep ties-postgres"
    exit 1
}
echo "✅ Source database accessible"
echo ""

# Create header file with timestamp
cat > "$OUTPUT_DIR/00-header.sql" <<EOF
-- ============================================================================
-- GTFS Static Stream - Exported Data
-- ============================================================================
-- Exported from: ties-postgres
-- Export date: $(date +"%Y-%m-%d %H:%M:%S")
-- Database: $SOURCE_DB
-- Total views: ${#VIEWS[@]}
--
-- This data represents a snapshot of RTD GTFS data and can be loaded into
-- any PostgreSQL database for GTFS extraction.
-- ============================================================================

SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

EOF

echo "Created header file"
echo ""

# Export each view
total_rows=0
for view in "${VIEWS[@]}"; do
    echo "Exporting $view..."

    # Get row count
    row_count=$(docker exec ties-postgres psql -U $SOURCE_USER -d $SOURCE_DB -t -c "SELECT COUNT(*) FROM $view;" | tr -d ' ')

    # Determine target table name (remove _vw suffix, change ties_google to gtfs)
    if [[ $view == ties_google_* ]]; then
        table_name=$(echo "$view" | sed 's/ties_google_/gtfs_/' | sed 's/_vw$//')
    else
        table_name=$(echo "$view" | sed 's/_vw$//')
    fi

    # Create CSV export file
    output_file="$OUTPUT_DIR/${table_name}.csv"

    # Export data as CSV
    docker exec ties-postgres psql -U $SOURCE_USER -d $SOURCE_DB -c "\COPY (SELECT * FROM $view) TO STDOUT WITH (FORMAT CSV, HEADER true)" > "$output_file"

    # Check file size
    file_size=$(du -h "$output_file" | cut -f1)
    echo "  ✓ Exported ${row_count} rows (${file_size})"

    total_rows=$((total_rows + row_count))
    echo ""
done

echo "=== Export Complete ==="
echo ""
echo "Total rows exported: $(printf "%'d" $total_rows)"
echo "Output directory: $OUTPUT_DIR"
echo "Files: $(ls -1 $OUTPUT_DIR/*.csv 2>/dev/null | wc -l | tr -d ' ') CSV files"
echo ""
echo "Disk usage:"
du -sh "$OUTPUT_DIR"
echo ""
echo "Files:"
ls -lh "$OUTPUT_DIR"/*.csv 2>/dev/null || echo "No CSV files found"
echo ""
echo "Next steps:"
echo "1. Review exported files: ls -lh $OUTPUT_DIR"
echo "2. Load into standalone database: ./database/load-sample-data.sh"
echo "3. Run extraction: ./extract-gtfs.sh"
