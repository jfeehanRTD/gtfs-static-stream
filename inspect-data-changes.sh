#!/bin/bash

set -e

# ============================================================================
# GTFS Static Stream - Detailed Data Change Inspection
# ============================================================================
# Purpose: Show detailed differences between PostgreSQL and JSON files
# Usage: ./inspect-data-changes.sh [table_name]
#
# Examples:
#   ./inspect-data-changes.sh                    # Inspect all tables
#   ./inspect-data-changes.sh routes             # Inspect only routes
#   ./inspect-data-changes.sh stop_times         # Inspect only stop_times
# ============================================================================

# Colors
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

TABLE_FILTER=${1:-"all"}

echo -e "${BLUE}╔══════════════════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║  GTFS Static Stream - Detailed Change Inspection            ║${NC}"
echo -e "${BLUE}╚══════════════════════════════════════════════════════════════╝${NC}"
echo ""

# Check if ties-postgres is running
if ! docker ps | grep -q ties-postgres; then
    echo -e "${RED}❌ ERROR: ties-postgres container not running${NC}"
    exit 1
fi

# Check PostgreSQL connection
if ! docker exec ties-postgres psql -U ties -d ties -c "\q" 2>/dev/null; then
    echo -e "${RED}❌ ERROR: Cannot connect to ties-postgres database${NC}"
    exit 1
fi

# Function to inspect a specific table
inspect_table() {
    local view_name=$1
    local json_file=$2
    local display_name=$3

    # Skip if filter doesn't match
    if [ "$TABLE_FILTER" != "all" ] && [[ ! "$display_name" =~ $TABLE_FILTER ]]; then
        return
    fi

    echo -e "${CYAN}═══════════════════════════════════════════════════════════════${NC}"
    echo -e "${CYAN}$display_name${NC}"
    echo -e "${CYAN}═══════════════════════════════════════════════════════════════${NC}"
    echo ""

    # Get row count from PostgreSQL
    if [ "$view_name" = "ties_google_networks_vw" ]; then
        PG_COUNT=$(docker exec ties-postgres psql -U ties -d ties -t -c "SELECT COUNT(*) FROM (SELECT column1, column2 FROM $view_name) AS subq;" 2>/dev/null | tr -d ' ')
    else
        PG_COUNT=$(docker exec ties-postgres psql -U ties -d ties -t -c "SELECT COUNT(*) FROM $view_name;" 2>/dev/null | tr -d ' ')
    fi

    # Get row count from JSON
    if [ -f "data/gtfs-json/$json_file" ]; then
        JSON_COUNT=$(grep -c '{' "data/gtfs-json/$json_file" || echo "0")
    else
        JSON_COUNT=0
    fi

    echo "Row counts:"
    echo "  PostgreSQL: $PG_COUNT rows"
    echo "  JSON file:  $JSON_COUNT rows"

    if [ "$PG_COUNT" != "$JSON_COUNT" ]; then
        DIFF=$((PG_COUNT - JSON_COUNT))
        echo -e "  ${YELLOW}Difference: $DIFF rows${NC}"
    else
        echo -e "  ${GREEN}Status: Identical${NC}"
    fi

    echo ""

    # Show sample data from PostgreSQL
    echo "Sample PostgreSQL data (first 3 rows):"
    if [ "$view_name" = "ties_google_networks_vw" ]; then
        docker exec ties-postgres psql -U ties -d ties -c "SELECT column1 AS network_id, column2 AS network_name FROM $view_name LIMIT 3;" 2>/dev/null
    else
        docker exec ties-postgres psql -U ties -d ties -c "SELECT * FROM $view_name LIMIT 3;" 2>/dev/null
    fi

    echo ""

    # Show sample data from JSON
    if [ -f "data/gtfs-json/$json_file" ]; then
        echo "Sample JSON data (first 3 records):"
        grep '{' "data/gtfs-json/$json_file" | head -3 | while read line; do
            # Remove trailing comma
            line="${line%,}"
            echo "$line" | jq -C '.'
        done
    else
        echo -e "${RED}JSON file not found: data/gtfs-json/$json_file${NC}"
    fi

    echo ""

    # If there are differences, try to identify what changed
    if [ "$PG_COUNT" != "$JSON_COUNT" ]; then
        echo -e "${YELLOW}Analysis:${NC}"

        if [ $PG_COUNT -gt $JSON_COUNT ]; then
            NEW_ROWS=$((PG_COUNT - JSON_COUNT))
            echo "  📈 $NEW_ROWS new rows added to PostgreSQL"
            echo ""
            echo "  Possible reasons:"
            echo "    - RTD added new routes/trips/stops"
            echo "    - Schedule update added more service"
            echo "    - Fare structure expanded"
        elif [ $PG_COUNT -lt $JSON_COUNT ]; then
            DELETED_ROWS=$((JSON_COUNT - PG_COUNT))
            echo "  📉 $DELETED_ROWS rows removed from PostgreSQL"
            echo ""
            echo "  Possible reasons:"
            echo "    - RTD removed/deactivated routes/trips"
            echo "    - Service reduction"
            echo "    - Fare products discontinued"
        fi

        echo ""
        echo -e "${BLUE}Recommended action:${NC}"
        echo "  Run sync to update JSON files:"
        echo "  ./sync-from-oracle.sh"
    fi

    echo ""
}

# Inspect all tables or specific table
if [ "$TABLE_FILTER" = "all" ]; then
    echo "Inspecting all GTFS tables..."
    echo ""
fi

inspect_table "ties_google_agency_vw" "gtfs_agency.json" "Agency"
inspect_table "ties_google_routes_vw" "gtfs_routes.json" "Routes"
inspect_table "ties_google_trips_vw" "gtfs_trips.json" "Trips"
inspect_table "ties_google_stops_vw" "gtfs_stops.json" "Stops"
inspect_table "ties_google_stop_times_vw" "gtfs_stop_times.json" "Stop Times"
inspect_table "ties_google_calendar_vw" "gtfs_calendar.json" "Calendar"
inspect_table "ties_google_calendar_dates_vw" "gtfs_calendar_dates.json" "Calendar Dates"
inspect_table "ties_google_feed_info_vw" "gtfs_feed_info.json" "Feed Info"
inspect_table "ties_google_fare_media_vw" "gtfs_fare_media.json" "Fare Media"
inspect_table "ties_google_fare_products_vw" "gtfs_fare_products.json" "Fare Products"
inspect_table "ties_google_fare_leg_rules_vw" "gtfs_fare_leg_rules.json" "Fare Leg Rules"
inspect_table "ties_google_fare_transfer_rules_vw" "gtfs_fare_transfer_rules.json" "Fare Transfer Rules"
inspect_table "ties_google_areas_vw" "gtfs_areas.json" "Areas"
inspect_table "ties_google_stop_areas_vw" "gtfs_stop_areas.json" "Stop Areas"
inspect_table "ties_google_networks_vw" "gtfs_networks.json" "Networks"
inspect_table "ties_google_route_networks_vw" "gtfs_route_networks.json" "Route Networks"

echo -e "${BLUE}╔══════════════════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║  Inspection Complete                                         ║${NC}"
echo -e "${BLUE}╚══════════════════════════════════════════════════════════════╝${NC}"
