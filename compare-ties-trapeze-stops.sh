#!/bin/bash

# Compare TIES vs Trapeze Stop Data
# This script compares stop data from both systems to identify discrepancies

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

echo "========================================"
echo "TIES vs Trapeze Stop Data Comparison"
echo "========================================"
echo ""

# Check if data sources exist
TRAPEZE_STOPS="data/trapeze-json/trapeze_active_stops.json"
TIES_JSON_STOPS="data/gtfs-json/ties_google_stops_vw.json"

if [[ ! -f "$TRAPEZE_STOPS" ]]; then
    echo "❌ Error: Trapeze stops not found at $TRAPEZE_STOPS"
    echo "Run: ./trapeze-extract.sh Aug25"
    exit 1
fi

echo "✓ Trapeze stops found: $TRAPEZE_STOPS"

# Check for TIES data (JSON or PostgreSQL)
TIES_SOURCE="unknown"
if [[ -f "$TIES_JSON_STOPS" ]]; then
    echo "✓ TIES stops found: $TIES_JSON_STOPS (JSON)"
    TIES_SOURCE="json"
elif docker ps | grep -q ties-postgres; then
    echo "✓ TIES database found: PostgreSQL (ties-postgres)"
    TIES_SOURCE="postgres"

    # Export TIES stops to temp JSON
    echo "  Exporting TIES stops from PostgreSQL..."
    docker exec ties-postgres psql -U ties -d ties -t -A -F, -c "
        SELECT json_agg(row_to_json(t))
        FROM (
            SELECT stop_id, stop_name, stop_lat, stop_lon, fare_zone
            FROM ties_google_stops_vw
            ORDER BY stop_id
        ) t
    " > /tmp/ties_stops_temp.json 2>/dev/null || {
        echo "  ⚠️  Could not export from PostgreSQL, checking for view..."
        TIES_SOURCE="none"
    }

    if [[ "$TIES_SOURCE" == "postgres" ]] && [[ -f /tmp/ties_stops_temp.json ]]; then
        TIES_JSON_STOPS="/tmp/ties_stops_temp.json"
        echo "  ✓ Exported to temporary file"
    fi
else
    echo "⚠️  TIES data not found"
    echo "   Option 1: Export from TIES PostgreSQL: ./database/export-to-json.sh"
    echo "   Option 2: Start TIES database: docker-compose up -d ties-postgres"
    TIES_SOURCE="none"
fi

echo ""

# Create temporary directory for analysis
TEMP_DIR="/tmp/ties-trapeze-comparison-$$"
mkdir -p "$TEMP_DIR"

echo "Analyzing Trapeze stops..."

# Extract Trapeze stop IDs and details
jq -r '.[] | [.stop_id, .stop_name, .stop_lat, .stop_lon, .fare_zone // "null"] | @tsv' \
    "$TRAPEZE_STOPS" | sort > "$TEMP_DIR/trapeze_stops.tsv"

TRAPEZE_COUNT=$(wc -l < "$TEMP_DIR/trapeze_stops.tsv" | tr -d ' ')
echo "  Trapeze stops: $TRAPEZE_COUNT"

# Extract just stop IDs
cut -f1 "$TEMP_DIR/trapeze_stops.tsv" | sort > "$TEMP_DIR/trapeze_stop_ids.txt"

if [[ "$TIES_SOURCE" != "none" ]]; then
    echo "Analyzing TIES stops..."

    # Extract TIES stop IDs and details
    jq -r '.[] | [.stop_id, .stop_name, .stop_lat, .stop_lon, .fare_zone // "null"] | @tsv' \
        "$TIES_JSON_STOPS" | sort > "$TEMP_DIR/ties_stops.tsv"

    TIES_COUNT=$(wc -l < "$TEMP_DIR/ties_stops.tsv" | tr -d ' ')
    echo "  TIES stops: $TIES_COUNT"

    # Extract just stop IDs
    cut -f1 "$TEMP_DIR/ties_stops.tsv" | sort > "$TEMP_DIR/ties_stop_ids.txt"

    echo ""
    echo "========================================"
    echo "Comparison Results"
    echo "========================================"
    echo ""

    # Count differences
    comm -23 "$TEMP_DIR/trapeze_stop_ids.txt" "$TEMP_DIR/ties_stop_ids.txt" > "$TEMP_DIR/only_in_trapeze.txt"
    comm -13 "$TEMP_DIR/trapeze_stop_ids.txt" "$TEMP_DIR/ties_stop_ids.txt" > "$TEMP_DIR/only_in_ties.txt"
    comm -12 "$TEMP_DIR/trapeze_stop_ids.txt" "$TEMP_DIR/ties_stop_ids.txt" > "$TEMP_DIR/in_both.txt"

    ONLY_TRAPEZE=$(wc -l < "$TEMP_DIR/only_in_trapeze.txt" | tr -d ' ')
    ONLY_TIES=$(wc -l < "$TEMP_DIR/only_in_ties.txt" | tr -d ' ')
    IN_BOTH=$(wc -l < "$TEMP_DIR/in_both.txt" | tr -d ' ')

    echo "📊 Stop ID Comparison:"
    echo "  In both systems:        $IN_BOTH stops"
    echo "  Only in Trapeze:        $ONLY_TRAPEZE stops"
    echo "  Only in TIES:           $ONLY_TIES stops"
    echo "  Total unique stops:     $((IN_BOTH + ONLY_TRAPEZE + ONLY_TIES))"
    echo ""

    # Show percentage overlap
    if [[ $TRAPEZE_COUNT -gt 0 ]]; then
        OVERLAP_PCT=$(echo "scale=1; $IN_BOTH * 100 / $TRAPEZE_COUNT" | bc)
        echo "  Match rate: ${OVERLAP_PCT}% of Trapeze stops found in TIES"
    fi
    echo ""

    # Show stops only in Trapeze
    if [[ $ONLY_TRAPEZE -gt 0 ]]; then
        echo "⚠️  Stops in Trapeze but NOT in TIES ($ONLY_TRAPEZE stops):"
        head -20 "$TEMP_DIR/only_in_trapeze.txt" | while read stop_id; do
            grep "^${stop_id}	" "$TEMP_DIR/trapeze_stops.tsv" | \
                awk -F'\t' '{printf "  %s - %s (lat/lon: %s,%s, zone: %s)\n", $1, $2, $3, $4, $5}'
        done
        if [[ $ONLY_TRAPEZE -gt 20 ]]; then
            echo "  ... and $((ONLY_TRAPEZE - 20)) more"
        fi
        echo ""
    fi

    # Show stops only in TIES
    if [[ $ONLY_TIES -gt 0 ]]; then
        echo "⚠️  Stops in TIES but NOT in Trapeze ($ONLY_TIES stops):"
        head -20 "$TEMP_DIR/only_in_ties.txt" | while read stop_id; do
            grep "^${stop_id}	" "$TEMP_DIR/ties_stops.tsv" | \
                awk -F'\t' '{printf "  %s - %s (lat/lon: %s,%s, zone: %s)\n", $1, $2, $3, $4, $5}'
        done
        if [[ $ONLY_TIES -gt 20 ]]; then
            echo "  ... and $((ONLY_TIES - 20)) more"
        fi
        echo ""
    fi

    # Compare coordinates for matching stops
    echo "🔍 Checking coordinate differences for matching stops..."
    echo ""

    COORD_DIFF_COUNT=0
    NAME_DIFF_COUNT=0
    ZONE_DIFF_COUNT=0

    head -100 "$TEMP_DIR/in_both.txt" | while read stop_id; do
        TRAPEZE_DATA=$(grep "^${stop_id}	" "$TEMP_DIR/trapeze_stops.tsv")
        TIES_DATA=$(grep "^${stop_id}	" "$TEMP_DIR/ties_stops.tsv")

        TRAP_LAT=$(echo "$TRAPEZE_DATA" | cut -f3)
        TRAP_LON=$(echo "$TRAPEZE_DATA" | cut -f4)
        TIES_LAT=$(echo "$TIES_DATA" | cut -f3)
        TIES_LON=$(echo "$TIES_DATA" | cut -f4)

        # Check if coordinates differ significantly (more than 0.0001 degrees ~= 11 meters)
        if [[ -n "$TRAP_LAT" ]] && [[ -n "$TIES_LAT" ]]; then
            LAT_DIFF=$(echo "$TRAP_LAT - $TIES_LAT" | bc | tr -d '-')
            LON_DIFF=$(echo "$TRAP_LON - $TIES_LON" | bc | tr -d '-')

            if (( $(echo "$LAT_DIFF > 0.0001" | bc -l) )) || (( $(echo "$LON_DIFF > 0.0001" | bc -l) )); then
                if [[ $COORD_DIFF_COUNT -lt 10 ]]; then
                    echo "  ⚠️  $stop_id: Coordinate mismatch"
                    echo "      Trapeze: $TRAP_LAT, $TRAP_LON"
                    echo "      TIES:    $TIES_LAT, $TIES_LON"
                    echo "      Diff:    $LAT_DIFF, $LON_DIFF (degrees)"
                fi
                COORD_DIFF_COUNT=$((COORD_DIFF_COUNT + 1))
            fi
        fi

        # Check name differences
        TRAP_NAME=$(echo "$TRAPEZE_DATA" | cut -f2)
        TIES_NAME=$(echo "$TIES_DATA" | cut -f2)
        if [[ "$TRAP_NAME" != "$TIES_NAME" ]]; then
            if [[ $NAME_DIFF_COUNT -lt 5 ]]; then
                echo "  ℹ️  $stop_id: Name differs"
                echo "      Trapeze: $TRAP_NAME"
                echo "      TIES:    $TIES_NAME"
            fi
            NAME_DIFF_COUNT=$((NAME_DIFF_COUNT + 1))
        fi

        # Check fare zone differences
        TRAP_ZONE=$(echo "$TRAPEZE_DATA" | cut -f5)
        TIES_ZONE=$(echo "$TIES_DATA" | cut -f5)
        if [[ "$TRAP_ZONE" != "$TIES_ZONE" ]]; then
            ZONE_DIFF_COUNT=$((ZONE_DIFF_COUNT + 1))
        fi
    done

    echo ""
    echo "Summary of differences in first 100 matching stops:"
    echo "  Coordinate mismatches: $COORD_DIFF_COUNT"
    echo "  Name differences:      $NAME_DIFF_COUNT"
    echo "  Fare zone differences: $ZONE_DIFF_COUNT"
    echo ""

    # Export detailed comparison
    echo "Detailed comparison files created:"
    echo "  $TEMP_DIR/only_in_trapeze.txt"
    echo "  $TEMP_DIR/only_in_ties.txt"
    echo "  $TEMP_DIR/in_both.txt"
    echo "  $TEMP_DIR/trapeze_stops.tsv"
    echo "  $TEMP_DIR/ties_stops.tsv"
    echo ""

else
    echo "========================================"
    echo "Trapeze-Only Analysis"
    echo "========================================"
    echo ""
    echo "📊 Trapeze Stop Statistics:"
    echo "  Total stops: $TRAPEZE_COUNT"
    echo ""

    # Analyze fare zones
    echo "🎫 Fare Zone Distribution:"
    cut -f5 "$TEMP_DIR/trapeze_stops.tsv" | sort | uniq -c | sort -rn | head -10
    echo ""

    # Show sample stops
    echo "📍 Sample Stops (first 10):"
    head -10 "$TEMP_DIR/trapeze_stops.tsv" | \
        awk -F'\t' '{printf "  %s - %s (lat/lon: %s,%s, zone: %s)\n", $1, $2, $3, $4, $5}'
    echo ""
fi

echo "========================================"
echo "Analysis Complete!"
echo "========================================"
echo ""

if [[ "$TIES_SOURCE" != "none" ]]; then
    echo "Next Steps:"
    echo "  1. Review stops only in Trapeze - are they new?"
    echo "  2. Review stops only in TIES - are they inactive?"
    echo "  3. Check coordinate differences - which is correct?"
    echo "  4. Update TIES if Trapeze is source of truth"
else
    echo "Next Steps:"
    echo "  1. Export TIES data for comparison"
    echo "  2. Run: ./database/export-to-json.sh"
    echo "  3. Re-run this comparison"
fi
echo ""

# Cleanup option
read -p "Keep temporary files? (y/N) " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    rm -rf "$TEMP_DIR"
    echo "✓ Temporary files cleaned up"
else
    echo "✓ Files saved in: $TEMP_DIR"
fi
