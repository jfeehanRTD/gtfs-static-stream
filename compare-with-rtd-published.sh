#!/bin/bash

set -e

# ============================================================================
# GTFS Static Stream - Compare TIES Data with RTD Published GTFS
# ============================================================================
# Purpose: Compare TIES database with RTD's official published GTFS feed
# Usage: ./compare-with-rtd-published.sh
#
# This script:
#   1. Downloads latest RTD GTFS (via GTFS-Tools cache)
#   2. Compares TIES data with RTD's published data
#   3. Shows what's different and when changes occurred
# ============================================================================

# Colors
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

echo -e "${BLUE}╔══════════════════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║  Compare TIES Data with RTD Published GTFS                  ║${NC}"
echo -e "${BLUE}╚══════════════════════════════════════════════════════════════╝${NC}"
echo ""

# Check if GTFS-Tools cache exists
GTFS_CACHE="$HOME/.gtfs-tools/cache"
if [ ! -d "$GTFS_CACHE" ]; then
    echo -e "${RED}❌ ERROR: GTFS-Tools cache not found${NC}"
    echo ""
    echo "Install GTFS-Tools and download RTD GTFS first:"
    echo "  cd /Users/jamesfeehan/projects/GTFS-Tools"
    echo "  java -jar target/gtfs-tools-1.0.0.jar download"
    exit 1
fi

# Find latest RTD GTFS file
LATEST_GTFS=$(ls -t "$GTFS_CACHE"/rtd_gtfs_*.zip 2>/dev/null | head -1)

if [ -z "$LATEST_GTFS" ]; then
    echo -e "${RED}❌ ERROR: No RTD GTFS files found in cache${NC}"
    echo ""
    echo "Download RTD GTFS first:"
    echo "  cd /Users/jamesfeehan/projects/GTFS-Tools"
    echo "  java -jar target/gtfs-tools-1.0.0.jar download"
    exit 1
fi

# Extract download date from filename
GTFS_FILENAME=$(basename "$LATEST_GTFS")
GTFS_DATE=$(echo "$GTFS_FILENAME" | sed -E 's/rtd_gtfs_([0-9]{8})_([0-9]{4})\.zip/\1/')
GTFS_TIME=$(echo "$GTFS_FILENAME" | sed -E 's/rtd_gtfs_([0-9]{8})_([0-9]{4})\.zip/\2/')
GTFS_DATE_FORMATTED="${GTFS_DATE:0:4}-${GTFS_DATE:4:2}-${GTFS_DATE:6:2}"
GTFS_TIME_FORMATTED="${GTFS_TIME:0:2}:${GTFS_TIME:2:2}"

echo -e "${GREEN}✅ Found latest RTD GTFS: $GTFS_DATE_FORMATTED $GTFS_TIME_FORMATTED${NC}"
echo ""

# Extract GTFS to temp directory
TEMP_DIR="/tmp/rtd_gtfs_compare_$$"
mkdir -p "$TEMP_DIR"
unzip -q "$LATEST_GTFS" -d "$TEMP_DIR"

echo -e "${BLUE}Comparing data sources...${NC}"
echo ""

# Function to compare counts
compare_file() {
    local gtfs_file=$1
    local ties_view=$2
    local json_file=$3
    local display_name=$4

    echo -e "${CYAN}═══════════════════════════════════════════════════════════════${NC}"
    echo -e "${CYAN}$display_name${NC}"
    echo -e "${CYAN}═══════════════════════════════════════════════════════════════${NC}"
    echo ""

    # RTD Published count (subtract header)
    if [ -f "$TEMP_DIR/$gtfs_file" ]; then
        RTD_COUNT=$(($(wc -l < "$TEMP_DIR/$gtfs_file") - 1))
    else
        RTD_COUNT=0
    fi

    # TIES PostgreSQL count
    if docker ps | grep -q ties-postgres; then
        TIES_COUNT=$(docker exec ties-postgres psql -U ties -d ties -t -c "SELECT COUNT(*) FROM $ties_view;" 2>/dev/null | tr -d ' ' || echo "0")
    else
        TIES_COUNT="N/A"
    fi

    # JSON file count
    if [ -f "data/gtfs-json/$json_file" ]; then
        JSON_COUNT=$(grep -c '{' "data/gtfs-json/$json_file" || echo "0")
    else
        JSON_COUNT=0
    fi

    echo "Row counts:"
    echo "  RTD Published ($GTFS_DATE_FORMATTED): $RTD_COUNT rows"
    echo "  TIES PostgreSQL:                     $TIES_COUNT rows"
    echo "  JSON files:                          $JSON_COUNT rows"
    echo ""

    # Show differences
    if [ "$TIES_COUNT" != "N/A" ]; then
        if [ "$TIES_COUNT" -ne "$JSON_COUNT" ]; then
            DIFF=$((TIES_COUNT - JSON_COUNT))
            echo -e "${YELLOW}⚠️  TIES vs JSON difference: $DIFF rows${NC}"
            echo "   → This means RTD changed data in Oracle TIES"
            echo "   → Run: ./sync-from-oracle.sh"
            echo ""
        fi

        if [ "$RTD_COUNT" -ne "$TIES_COUNT" ]; then
            DIFF=$((RTD_COUNT - TIES_COUNT))
            echo -e "${YELLOW}📊 RTD Published vs TIES difference: $DIFF rows${NC}"

            if [ $DIFF -gt 0 ]; then
                echo "   → RTD's published GTFS has $DIFF MORE rows than TIES"
                echo "   → TIES view may be filtering data (active_flag, location_type, etc.)"
            else
                DIFF_ABS=${DIFF#-}
                echo "   → RTD's published GTFS has $DIFF_ABS FEWER rows than TIES"
                echo "   → TIES may have newer/unreleased data"
            fi
            echo ""
        fi
    fi

    # Show sample data
    echo "Sample RTD Published data (first 3 rows):"
    if [ -f "$TEMP_DIR/$gtfs_file" ]; then
        head -4 "$TEMP_DIR/$gtfs_file" | tail -3 | while read line; do
            echo "  $line"
        done
    fi
    echo ""
}

# Compare key files
compare_file "stops.txt" "ties_google_stops_vw" "gtfs_stops.json" "Stops"
compare_file "routes.txt" "ties_google_routes_vw" "gtfs_routes.json" "Routes"
compare_file "trips.txt" "ties_google_trips_vw" "gtfs_trips.json" "Trips"
compare_file "stop_times.txt" "ties_google_stop_times_vw" "gtfs_stop_times.json" "Stop Times"

# Show historical changes from GTFS-Tools cache
echo -e "${CYAN}═══════════════════════════════════════════════════════════════${NC}"
echo -e "${CYAN}Historical Changes (from GTFS-Tools cache)${NC}"
echo -e "${CYAN}═══════════════════════════════════════════════════════════════${NC}"
echo ""

echo "Available RTD GTFS downloads:"
ls -lh "$GTFS_CACHE"/rtd_gtfs_*.zip | awk '{
    size=$5
    filename=$9
    # Extract date and time from filename
    match(filename, /rtd_gtfs_([0-9]{8})_([0-9]{4})\.zip/, arr)
    date=arr[1]
    time=arr[2]
    date_formatted=substr(date,1,4)"-"substr(date,5,2)"-"substr(date,7,2)
    time_formatted=substr(time,1,2)":"substr(time,3,2)
    print "  " date_formatted " " time_formatted "  (" size ")"
}' | tail -10

echo ""
echo -e "${BLUE}Total cached versions: $(ls "$GTFS_CACHE"/rtd_gtfs_*.zip 2>/dev/null | wc -l | tr -d ' ')${NC}"

# Cleanup
rm -rf "$TEMP_DIR"

echo ""
echo -e "${BLUE}╔══════════════════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║  Comparison Complete                                         ║${NC}"
echo -e "${BLUE}╚══════════════════════════════════════════════════════════════╝${NC}"
echo ""

echo "Key insights:"
echo ""
echo "1. RTD Published GTFS = Official public GTFS feed from RTD"
echo "   - Downloaded from: https://nodejs-prod.rtd-denver.com/api/download/gtfs/"
echo "   - Last updated: $GTFS_DATE_FORMATTED $GTFS_TIME_FORMATTED"
echo ""
echo "2. TIES PostgreSQL = Internal RTD database (may be filtered)"
echo "   - Accessed via: ties-postgres:5433"
echo "   - May filter to specific stop types, active records, etc."
echo ""
echo "3. JSON files = Your cached TIES data"
echo "   - Location: data/gtfs-json/"
echo "   - Use: ./sync-from-oracle.sh to update"
echo ""
echo "Next steps:"
echo "  • If TIES vs JSON differs: Run ./sync-from-oracle.sh"
echo "  • To see historical changes: ./show-historical-changes.sh"
echo "  • To download latest RTD GTFS: cd ~/projects/GTFS-Tools && java -jar target/gtfs-tools-1.0.0.jar download"
