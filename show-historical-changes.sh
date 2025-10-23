#!/bin/bash

set -e

# ============================================================================
# GTFS Static Stream - Show Historical RTD GTFS Changes
# ============================================================================
# Purpose: Analyze GTFS-Tools cache to show when RTD made changes
# Usage: ./show-historical-changes.sh [file_type]
#
# Examples:
#   ./show-historical-changes.sh           # Analyze all files
#   ./show-historical-changes.sh stops     # Analyze stops.txt only
#   ./show-historical-changes.sh routes    # Analyze routes.txt only
# ============================================================================

# Colors
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
CYAN='\033[0;36m'
GRAY='\033[0;90m'
NC='\033[0m' # No Color

FILE_FILTER=${1:-"all"}

echo -e "${BLUE}╔══════════════════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║  RTD GTFS Historical Changes Analysis                       ║${NC}"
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

# Get list of cached GTFS files sorted by date
CACHED_FILES=$(ls -t "$GTFS_CACHE"/rtd_gtfs_*.zip 2>/dev/null)

if [ -z "$CACHED_FILES" ]; then
    echo -e "${RED}❌ ERROR: No cached GTFS files found${NC}"
    exit 1
fi

FILE_COUNT=$(echo "$CACHED_FILES" | wc -l | tr -d ' ')
echo -e "${GREEN}Found $FILE_COUNT cached RTD GTFS downloads${NC}"
echo ""

# Create temp directory
TEMP_DIR="/tmp/gtfs_historical_$$"
mkdir -p "$TEMP_DIR"

# Function to analyze a specific file across all versions
analyze_file() {
    local gtfs_file=$1
    local display_name=$2

    echo -e "${CYAN}═══════════════════════════════════════════════════════════════${NC}"
    echo -e "${CYAN}$display_name History${NC}"
    echo -e "${CYAN}═══════════════════════════════════════════════════════════════${NC}"
    echo ""

    # Create temp file to store results
    RESULTS_FILE="$TEMP_DIR/results.txt"
    > "$RESULTS_FILE"

    # Extract and count rows from each version
    for zip_file in $CACHED_FILES; do
        FILENAME=$(basename "$zip_file")
        DATE_TIME=$(echo "$FILENAME" | sed -E 's/rtd_gtfs_([0-9]{8})_([0-9]{4})\.zip/\1 \2/')
        DATE=$(echo "$DATE_TIME" | awk '{print $1}')
        TIME=$(echo "$DATE_TIME" | awk '{print $2}')
        DATE_FORMATTED="${DATE:0:4}-${DATE:4:2}-${DATE:6:2}"
        TIME_FORMATTED="${TIME:0:2}:${TIME:2:2}"
        DATETIME="$DATE_FORMATTED $TIME_FORMATTED"

        # Extract just the file we need
        if unzip -q -p "$zip_file" "$gtfs_file" > "$TEMP_DIR/temp_file.txt" 2>/dev/null; then
            ROW_COUNT=$(($(wc -l < "$TEMP_DIR/temp_file.txt") - 1))  # Subtract header
            echo "$DATETIME|$ROW_COUNT" >> "$RESULTS_FILE"
        fi
    done

    # Sort results by date (descending)
    sort -r "$RESULTS_FILE" > "$TEMP_DIR/sorted_results.txt"

    # Print timeline
    echo "Timeline of changes:"
    echo ""
    printf "%-18s  %10s  %s\n" "Date" "Row Count" "Change"
    echo "${GRAY}────────────────────────────────────────────────────────────────${NC}"

    PREV_COUNT=""
    OLDEST_COUNT=""
    OLDEST_DATE=""
    NEWEST_COUNT=""
    NEWEST_DATE=""

    while IFS='|' read -r datetime count; do
        # Track first and last
        if [ -z "$NEWEST_COUNT" ]; then
            NEWEST_COUNT=$count
            NEWEST_DATE=$datetime
        fi
        OLDEST_COUNT=$count
        OLDEST_DATE=$datetime

        if [ -z "$PREV_COUNT" ]; then
            CHANGE=""
            COLOR=$NC
        elif [ $count -gt $PREV_COUNT ]; then
            DIFF=$((count - PREV_COUNT))
            CHANGE="+$DIFF"
            COLOR=$GREEN
        elif [ $count -lt $PREV_COUNT ]; then
            DIFF=$((PREV_COUNT - count))
            CHANGE="-$DIFF"
            COLOR=$YELLOW
        else
            CHANGE="(no change)"
            COLOR=$GRAY
        fi

        printf "${COLOR}%-18s  %10d  %s${NC}\n" "$datetime" "$count" "$CHANGE"
        PREV_COUNT=$count
    done < "$TEMP_DIR/sorted_results.txt"

    echo ""

    # Show summary
    TOTAL_CHANGE=$((NEWEST_COUNT - OLDEST_COUNT))

    echo "Summary:"
    echo "  Oldest record: $OLDEST_DATE ($OLDEST_COUNT rows)"
    echo "  Newest record: $NEWEST_DATE ($NEWEST_COUNT rows)"

    if [ $TOTAL_CHANGE -gt 0 ]; then
        echo -e "  ${GREEN}Net change: +$TOTAL_CHANGE rows (added)${NC}"
    elif [ $TOTAL_CHANGE -lt 0 ]; then
        TOTAL_CHANGE_ABS=${TOTAL_CHANGE#-}
        echo -e "  ${YELLOW}Net change: -$TOTAL_CHANGE_ABS rows (removed)${NC}"
    else
        echo -e "  ${GRAY}Net change: No change${NC}"
    fi

    echo ""
}

# Analyze files based on filter
if [ "$FILE_FILTER" = "all" ] || [ "$FILE_FILTER" = "stops" ]; then
    analyze_file "stops.txt" "Stops"
fi

if [ "$FILE_FILTER" = "all" ] || [ "$FILE_FILTER" = "routes" ]; then
    analyze_file "routes.txt" "Routes"
fi

if [ "$FILE_FILTER" = "all" ] || [ "$FILE_FILTER" = "trips" ]; then
    analyze_file "trips.txt" "Trips"
fi

if [ "$FILE_FILTER" = "all" ] || [ "$FILE_FILTER" = "stop_times" ]; then
    analyze_file "stop_times.txt" "Stop Times"
fi

if [ "$FILE_FILTER" = "all" ] || [ "$FILE_FILTER" = "calendar" ]; then
    analyze_file "calendar_dates.txt" "Calendar Dates (Service Exceptions)"
fi

# Show file modification dates
echo -e "${CYAN}═══════════════════════════════════════════════════════════════${NC}"
echo -e "${CYAN}Cache File Information${NC}"
echo -e "${CYAN}═══════════════════════════════════════════════════════════════${NC}"
echo ""

echo "All cached GTFS downloads:"
echo ""
ls -lh "$GTFS_CACHE"/rtd_gtfs_*.zip | awk '{
    size=$5
    filename=$9
    match(filename, /rtd_gtfs_([0-9]{8})_([0-9]{4})\.zip/, arr)
    date=arr[1]
    time=arr[2]
    date_formatted=substr(date,1,4)"-"substr(date,5,2)"-"substr(date,7,2)
    time_formatted=substr(time,1,2)":"substr(time,3,2)
    print "  " date_formatted " " time_formatted "  " size
}'

# Cleanup
rm -rf "$TEMP_DIR"

echo ""
echo -e "${BLUE}╔══════════════════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║  Historical Analysis Complete                                ║${NC}"
echo -e "${BLUE}╚══════════════════════════════════════════════════════════════╝${NC}"
echo ""

echo "Interpretation:"
echo ""
echo "• ${GREEN}Green (+N)${NC} = RTD added rows (new routes, stops, trips)"
echo "• ${YELLOW}Yellow (-N)${NC} = RTD removed rows (deactivated routes, stops, trips)"
echo "• ${GRAY}Gray (no change)${NC} = No data changes between versions"
echo ""
echo "This shows when RTD made changes to their published GTFS feed."
echo "These changes may appear in TIES database after internal processing."
echo ""
echo "Next steps:"
echo "  • Compare with TIES: ./compare-with-rtd-published.sh"
echo "  • Check for TIES changes: ./check-for-changes.sh"
echo "  • Download latest RTD GTFS: cd ~/projects/GTFS-Tools && java -jar target/gtfs-tools-1.0.0.jar download"
