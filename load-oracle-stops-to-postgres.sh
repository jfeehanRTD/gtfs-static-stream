#!/bin/bash

set -e

# ============================================================================
# Load Oracle TIES Stops CSV into PostgreSQL TIES
# ============================================================================
# Purpose: Update PostgreSQL TIES database with Oracle production stop data
# This is a temporary solution until full Oracle migration is run
#
# Usage: ./load-oracle-stops-to-postgres.sh
# ============================================================================

# Colors
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

echo -e "${BLUE}╔══════════════════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║  Load Oracle Stops CSV into PostgreSQL TIES                 ║${NC}"
echo -e "${BLUE}╚══════════════════════════════════════════════════════════════╝${NC}"
echo ""

# Check if CSV file exists
CSV_FILE=$(ls -t data/oracle-ties-exports/ties_production_stops_*_cleaned.csv 2>/dev/null | head -1)

if [ -z "$CSV_FILE" ]; then
    echo -e "${RED}❌ ERROR: No Oracle stops CSV file found${NC}"
    echo ""
    echo "Expected file: data/oracle-ties-exports/ties_production_stops_*_cleaned.csv"
    echo ""
    echo "Run this first:"
    echo "  ./query-oracle-ties-stops.sh production"
    exit 1
fi

echo "Using CSV file: $CSV_FILE"

# Count rows in CSV
ROW_COUNT=$(tail -n +2 "$CSV_FILE" | wc -l | tr -d ' ')
echo "CSV contains: $ROW_COUNT stops"
echo ""

# Check if ties-postgres is running
if ! docker ps | grep -q ties-postgres; then
    echo -e "${RED}❌ ERROR: ties-postgres container not running${NC}"
    echo ""
    echo "Start it first:"
    echo "  cd /Users/jamesfeehan/demo/rtd-gtfs-pipeline-refArch1"
    echo "  docker-compose up -d ties-postgres"
    exit 1
fi

echo -e "${GREEN}✅ ties-postgres is running${NC}"
echo ""

# Create a temporary table for CSV import
echo "Creating temporary import table..."

docker exec -i ties-postgres psql -U ties -d ties <<EOF
-- Drop temp table if exists
DROP TABLE IF EXISTS temp_oracle_stops_import;

-- Create temp table matching CSV structure
CREATE TABLE temp_oracle_stops_import (
    stop_id VARCHAR(255),
    stop_code VARCHAR(255),
    stop_name VARCHAR(255),
    stop_desc TEXT,
    stop_lat NUMERIC(10,6),
    stop_lon NUMERIC(10,6),
    zone_id VARCHAR(255),
    stop_url TEXT,
    location_type INTEGER,
    parent_station VARCHAR(255),
    stop_timezone VARCHAR(255),
    wheelchair_boarding INTEGER
);

-- Show table created
\dt temp_oracle_stops_import
EOF

echo ""
echo -e "${GREEN}✅ Temporary import table created${NC}"
echo ""

# Copy CSV file into container
echo "Copying CSV file to container..."
docker cp "$CSV_FILE" ties-postgres:/tmp/stops_import.csv

echo "Importing CSV data..."

docker exec ties-postgres psql -U ties -d ties -c "\copy temp_oracle_stops_import FROM '/tmp/stops_import.csv' WITH (FORMAT CSV, HEADER true);"

IMPORT_EXIT=$?

if [ $IMPORT_EXIT -ne 0 ]; then
    echo ""
    echo -e "${RED}❌ ERROR: CSV import failed${NC}"
    exit 1
fi

# Clean up
docker exec ties-postgres rm /tmp/stops_import.csv

echo ""
echo -e "${GREEN}✅ CSV data imported to temporary table${NC}"
echo ""

# Verify import
echo "Verifying import..."
IMPORTED_COUNT=$(docker exec ties-postgres psql -U ties -d ties -t -c "SELECT COUNT(*) FROM temp_oracle_stops_import;" | tr -d ' ')

echo "Imported rows: $IMPORTED_COUNT"
echo ""

if [ "$IMPORTED_COUNT" != "$ROW_COUNT" ]; then
    echo -e "${YELLOW}⚠️  WARNING: Row count mismatch${NC}"
    echo "  CSV: $ROW_COUNT rows"
    echo "  Imported: $IMPORTED_COUNT rows"
    echo ""
fi

# Update the view to use temp table (or update source table if it exists)
echo "Updating TIES stops data..."
echo ""
echo -e "${YELLOW}Note: This creates a temporary override. For permanent fix, run:${NC}"
echo "  ./sync-from-oracle.sh"
echo ""

# Create a replacement view that uses our temp data
docker exec -i ties-postgres psql -U ties -d ties <<EOF
-- Drop and recreate the view to use our imported data
DROP VIEW IF EXISTS ties_google_stops_vw CASCADE;

CREATE VIEW ties_google_stops_vw AS
SELECT
    stop_id,
    stop_code,
    stop_name,
    stop_desc,
    stop_lat,
    stop_lon,
    zone_id,
    stop_url,
    location_type,
    parent_station,
    wheelchair_boarding,
    stop_timezone
FROM temp_oracle_stops_import
ORDER BY stop_id;

-- Show view created
\dv ties_google_stops_vw

-- Show count
SELECT COUNT(*) as stop_count FROM ties_google_stops_vw;
EOF

echo ""
echo -e "${GREEN}╔══════════════════════════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║  ✅ PostgreSQL TIES Updated!                                ║${NC}"
echo -e "${GREEN}╚══════════════════════════════════════════════════════════════╝${NC}"
echo ""

# Verify final count
FINAL_COUNT=$(docker exec ties-postgres psql -U ties -d ties -t -c "SELECT COUNT(*) FROM ties_google_stops_vw;" | tr -d ' ')

echo "Results:"
echo "  PostgreSQL TIES stops: $FINAL_COUNT"
echo "  JSON stops: $(jq '. | length' data/gtfs-json/gtfs_stops.json 2>/dev/null || echo 'N/A')"
echo ""

echo "Next steps:"
echo "  1. Run comparison: ./compare-with-rtd-published.sh"
echo "  2. Extract GTFS: ./flink-extract.sh"
echo "  3. For permanent fix: ./sync-from-oracle.sh (requires VPN)"
echo ""

echo -e "${YELLOW}⚠️  IMPORTANT: This is a temporary fix using CSV data${NC}"
echo "For permanent solution, run full Oracle migration when on VPN."
echo ""
