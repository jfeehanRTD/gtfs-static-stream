#!/bin/bash

set -e

# ============================================================================
# GTFS Static Stream - Change Detection
# ============================================================================
# Purpose: Detect if Oracle TIES data has changed and sync is needed
# Usage: ./check-for-changes.sh
#
# This script compares PostgreSQL TIES database with current JSON files
# to determine if runboard data has changed and re-sync is needed.
#
# Exit codes:
#   0 = No changes detected
#   1 = Changes detected, sync needed
#   2 = Error (database not accessible, etc.)
# ============================================================================

# Colors
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

echo -e "${BLUE}╔══════════════════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║  GTFS Static Stream - Change Detection                      ║${NC}"
echo -e "${BLUE}╚══════════════════════════════════════════════════════════════╝${NC}"
echo ""

# Check if ties-postgres is running
if ! docker ps | grep -q ties-postgres; then
    echo -e "${RED}❌ ERROR: ties-postgres container not running${NC}"
    echo ""
    echo "Start the TIES PostgreSQL database first:"
    echo "  cd /Users/jamesfeehan/demo/rtd-gtfs-pipeline-refArch1"
    echo "  docker-compose up -d ties-postgres"
    exit 2
fi

# Check PostgreSQL connection
if ! docker exec ties-postgres psql -U ties -d ties -c "\q" 2>/dev/null; then
    echo -e "${RED}❌ ERROR: Cannot connect to ties-postgres database${NC}"
    exit 2
fi

echo -e "${GREEN}✅ Connected to ties-postgres${NC}"
echo ""

# Check if JSON files exist
if [ ! -d "data/gtfs-json" ]; then
    echo -e "${YELLOW}⚠️  No JSON files found - initial sync needed${NC}"
    echo ""
    echo "Run initial export:"
    echo "  ./database/export-to-json.sh"
    exit 1
fi

echo -e "${BLUE}Comparing PostgreSQL data with JSON files...${NC}"
echo ""

# Define views and their corresponding JSON files
declare -a VIEWS=(
    "ties_google_agency_vw:gtfs_agency.json"
    "ties_google_routes_vw:gtfs_routes.json"
    "ties_google_trips_vw:gtfs_trips.json"
    "ties_google_stops_vw:gtfs_stops.json"
    "ties_google_stop_times_vw:gtfs_stop_times.json"
    "ties_google_calendar_vw:gtfs_calendar.json"
    "ties_google_calendar_dates_vw:gtfs_calendar_dates.json"
    "ties_google_feed_info_vw:gtfs_feed_info.json"
    "ties_google_fare_media_vw:gtfs_fare_media.json"
    "ties_google_fare_products_vw:gtfs_fare_products.json"
    "ties_google_fare_leg_rules_vw:gtfs_fare_leg_rules.json"
    "ties_google_fare_transfer_rules_vw:gtfs_fare_transfer_rules.json"
    "ties_google_areas_vw:gtfs_areas.json"
    "ties_google_stop_areas_vw:gtfs_stop_areas.json"
    "ties_google_networks_vw:gtfs_networks.json"
    "ties_google_route_networks_vw:gtfs_route_networks.json"
)

CHANGES_DETECTED=0
CHANGES_SUMMARY=""

# Function to get row count from PostgreSQL
get_pg_count() {
    local view_name=$1
    docker exec ties-postgres psql -U ties -d ties -t -c "SELECT COUNT(*) FROM $view_name;" 2>/dev/null | tr -d ' '
}

# Function to get row count from JSON file
get_json_count() {
    local json_file=$1
    if [ -f "data/gtfs-json/$json_file" ]; then
        # Count lines that look like JSON objects (contains "{")
        grep -c '{' "data/gtfs-json/$json_file" || echo "0"
    else
        echo "0"
    fi
}

# Compare each view with its JSON file
for view_mapping in "${VIEWS[@]}"; do
    VIEW_NAME="${view_mapping%%:*}"
    JSON_FILE="${view_mapping##*:}"

    # Get counts
    PG_COUNT=$(get_pg_count "$VIEW_NAME")
    JSON_COUNT=$(get_json_count "$JSON_FILE")

    # Handle special case for networks view (column1, column2)
    if [ "$VIEW_NAME" = "ties_google_networks_vw" ]; then
        PG_COUNT=$(docker exec ties-postgres psql -U ties -d ties -t -c "SELECT COUNT(*) FROM (SELECT column1, column2 FROM $VIEW_NAME) AS subq;" 2>/dev/null | tr -d ' ')
    fi

    # Compare counts
    if [ "$PG_COUNT" != "$JSON_COUNT" ]; then
        CHANGES_DETECTED=1
        DIFF=$((PG_COUNT - JSON_COUNT))

        if [ $DIFF -gt 0 ]; then
            CHANGE_ICON="📈"
            CHANGE_TEXT="$DIFF more rows"
        else
            CHANGE_ICON="📉"
            CHANGE_TEXT="${DIFF#-} fewer rows"
        fi

        echo -e "${YELLOW}$CHANGE_ICON  $JSON_FILE${NC}"
        echo "    PostgreSQL: $PG_COUNT rows"
        echo "    JSON file:  $JSON_COUNT rows"
        echo "    Change:     $CHANGE_TEXT"
        echo ""

        CHANGES_SUMMARY="${CHANGES_SUMMARY}\n  - $JSON_FILE: $CHANGE_TEXT"
    else
        echo -e "${GREEN}✅ $JSON_FILE${NC} (unchanged: $PG_COUNT rows)"
    fi
done

echo ""
echo -e "${BLUE}═══════════════════════════════════════════════════════════════${NC}"
echo ""

if [ $CHANGES_DETECTED -eq 1 ]; then
    echo -e "${YELLOW}⚠️  CHANGES DETECTED - Sync Required${NC}"
    echo ""
    echo "The following files have changed:"
    echo -e "$CHANGES_SUMMARY"
    echo ""
    echo "RTD has updated runboard data in Oracle TIES."
    echo ""
    echo -e "${BLUE}Recommended actions:${NC}"
    echo ""
    echo "1. Sync JSON files from PostgreSQL:"
    echo "   ./sync-from-postgres.sh  (PostgreSQL already has updated data)"
    echo "   OR"
    echo "   ./sync-from-oracle.sh    (Full Oracle → PostgreSQL → JSON workflow)"
    echo ""
    echo "2. Test extraction with updated data:"
    echo "   ./flink-extract.sh"
    echo ""
    echo "3. Validate generated GTFS:"
    echo "   ./validate-gtfs.sh output/gtfs/\$(date +%Y-%m-%d)/gtfs.zip"
    echo ""
    echo "4. Commit changes:"
    echo "   git add data/gtfs-json/"
    echo "   git commit -m \"Update GTFS data from Oracle TIES - \$(date +%Y-%m-%d)\""
    echo ""
    exit 1
else
    echo -e "${GREEN}✅ NO CHANGES DETECTED${NC}"
    echo ""
    echo "Your JSON files are up to date with PostgreSQL TIES database."
    echo "No sync needed at this time."
    echo ""
    exit 0
fi
