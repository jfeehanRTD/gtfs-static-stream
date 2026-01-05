#!/bin/bash
# ============================================================================
# Query TIES Production Oracle Database for GTFS Stops
# ============================================================================
# Purpose: Extract active stops from production TIES Oracle database
# Requires: VPN connection to RTD network
# Output: CSV file suitable for GTFS stops.txt
#
# IMPORTANT: This queries TIES (ops2p), NOT Trapeze (MMSP)
#
# Usage:
#   ./query-oracle-ties-stops.sh [production|all|diagnostics]
#
# Modes:
#   production  - Use TIES_GOOGLE_STOPS_VW (default, ~7,500 expected)
#   all         - All stops in current runboard (less filtering)
#   diagnostics - Run diagnostic queries only (counts and checks)
# ============================================================================

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

# Load Oracle TIES credentials (NOT Trapeze)
if [[ -f ~/ties-oracle-config.sh ]]; then
    source ~/ties-oracle-config.sh
else
    echo "❌ Error: TIES Oracle credentials not found"
    echo ""
    echo "Expected file: ~/ties-oracle-config.sh"
    echo ""
    echo "Should contain:"
    echo "  export ORACLE_TIES_URL=\"jdbc:oracle:thin:@10.1.77.23:1521/ops2p\""
    echo "  export ORACLE_TIES_USER=\"ties\""
    echo "  export ORACLE_TIES_PASSWORD=\"your_password\""
    echo ""
    echo "Note: TIES uses ops2p service, Trapeze uses MMSP"
    echo ""
    exit 1
fi

# Extract connection details from JDBC URL
# Format: jdbc:oracle:thin:@10.1.77.23:1521/ops2p
if [[ -z "$ORACLE_TIES_URL" ]] || [[ -z "$ORACLE_TIES_USER" ]] || [[ -z "$ORACLE_TIES_PASSWORD" ]]; then
    echo "❌ Error: ORACLE_TIES_URL, ORACLE_TIES_USER, and ORACLE_TIES_PASSWORD must be set"
    exit 1
fi

# Parse JDBC URL to extract host, port, service
# jdbc:oracle:thin:@10.1.77.23:1521/ops2p -> 10.1.77.23:1521/ops2p
CONN_STRING=$(echo "$ORACLE_TIES_URL" | sed 's/jdbc:oracle:thin:@//')
TIES_HOST=$(echo "$CONN_STRING" | cut -d: -f1)
TIES_PORT=$(echo "$CONN_STRING" | cut -d: -f2 | cut -d/ -f1)
TIES_SERVICE=$(echo "$CONN_STRING" | cut -d/ -f2)

# Determine query mode
MODE="${1:-production}"

echo "╔══════════════════════════════════════════════════════════════╗"
echo "║  Query TIES Production Oracle Database                       ║"
echo "╚══════════════════════════════════════════════════════════════╝"
echo ""
echo "Mode: $MODE"
echo "Database: TIES (NOT Trapeze)"
echo "Host: $TIES_HOST:$TIES_PORT/$TIES_SERVICE"
echo "User: $ORACLE_TIES_USER"
echo ""

# Check VPN connection
echo "Checking VPN connection..."
if ! ping -c 1 -W 2 "$TIES_HOST" &>/dev/null; then
    echo "❌ Error: Cannot reach $TIES_HOST"
    echo ""
    echo "Please connect to RTD VPN first:"
    echo "  1. Connect VPN client"
    echo "  2. Verify connection: ping $TIES_HOST"
    echo "  3. Re-run this script"
    echo ""
    echo "Note: TIES host is different from Trapeze"
    echo "  TIES:    10.1.77.23 (ops2p)"
    echo "  Trapeze: ep02-scan.rtd-denver.com (MMSP)"
    echo ""
    exit 1
fi
echo "✓ VPN connection OK"
echo ""

# Check sqlplus availability
if ! command -v sqlplus &>/dev/null; then
    echo "❌ Error: sqlplus not found"
    echo ""
    echo "Please install Oracle Instant Client:"
    echo "  brew install --cask oracle-instantclient-sqlplus"
    echo ""
    exit 1
fi

# Build connection string for sqlplus
# Format: user/password@//host:port/service
ORACLE_CONN="${ORACLE_TIES_USER}/${ORACLE_TIES_PASSWORD}@//${TIES_HOST}:${TIES_PORT}/${TIES_SERVICE}"

# Create output directory
OUTPUT_DIR="data/oracle-ties-exports"
mkdir -p "$OUTPUT_DIR"

TIMESTAMP=$(date +%Y%m%d-%H%M%S)

case "$MODE" in
    production)
        echo "Querying TIES_GOOGLE_STOPS_VW (production stops)..."
        OUTPUT_FILE="$OUTPUT_DIR/ties_production_stops_${TIMESTAMP}.csv"

        sqlplus -S "$ORACLE_CONN" <<EOF
SET PAGESIZE 0
SET FEEDBACK OFF
SET HEADING ON
SET LINESIZE 32000
SET TRIMSPOOL ON
SET COLSEP ','
SET ECHO OFF
SET VERIFY OFF

SPOOL $OUTPUT_FILE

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
    stop_timezone,
    wheelchair_boarding
FROM TIES.TIES_GOOGLE_STOPS_VW
ORDER BY stop_id;

SPOOL OFF
EXIT;
EOF

        if [[ -f "$OUTPUT_FILE" ]]; then
            # Clean up Oracle SQL*Plus formatting artifacts
            sed -i '' '/^$/d' "$OUTPUT_FILE" 2>/dev/null || sed -i '/^$/d' "$OUTPUT_FILE"

            STOP_COUNT=$(tail -n +2 "$OUTPUT_FILE" | grep -v "^$" | wc -l | tr -d ' ')
            echo ""
            echo "✅ Success! Extracted $STOP_COUNT stops"
            echo ""
            echo "Output: $OUTPUT_FILE"
            echo ""

            # Show sample
            echo "Sample (first 5 stops):"
            head -6 "$OUTPUT_FILE"
            echo ""

            if [[ $STOP_COUNT -lt 1000 ]]; then
                echo "⚠️  Warning: Only $STOP_COUNT stops extracted"
                echo "   Expected: ~7,500 stops"
                echo ""
                echo "Possible issues:"
                echo "  1. TIES_GOOGLE_RUNBOARD table may be empty/incorrect"
                echo "  2. Runboard may not have trip data"
                echo "  3. Route categories may be filtered too aggressively"
                echo ""
                echo "Try running diagnostics:"
                echo "  ./query-oracle-ties-stops.sh diagnostics"
            fi
        else
            echo "❌ Error: Query failed or no output generated"
            exit 1
        fi
        ;;

    all)
        echo "Querying all stops in current runboard (less filtering)..."
        OUTPUT_FILE="$OUTPUT_DIR/ties_all_stops_${TIMESTAMP}.csv"

        sqlplus -S "$ORACLE_CONN" @query-ties-all-stops.sql > "$OUTPUT_FILE" 2>&1

        if [[ -f "$OUTPUT_FILE" ]]; then
            STOP_COUNT=$(grep -v "^stop_id," "$OUTPUT_FILE" | grep -v "^$" | wc -l | tr -d ' ')
            echo ""
            echo "✅ Success! Extracted $STOP_COUNT stops"
            echo ""
            echo "Output: $OUTPUT_FILE"
            echo ""

            echo "Sample (first 5 stops):"
            head -6 "$OUTPUT_FILE"
        else
            echo "❌ Error: Query failed"
            exit 1
        fi
        ;;

    diagnostics)
        echo "Running diagnostic queries..."
        echo ""

        sqlplus -S "$ORACLE_CONN" <<EOF
SET PAGESIZE 50
SET FEEDBACK ON
SET HEADING ON
SET LINESIZE 120

-- Check current production runboards
PROMPT ============================================
PROMPT Current Production Runboards
PROMPT ============================================
SELECT
    rb.runboard_id,
    rb.runboard_name,
    rb.runboard_type,
    rb.runboard_status,
    TO_CHAR(rb.effective_timestamp, 'YYYY-MM-DD') as effective_date,
    TO_CHAR(rb.termination_timestamp, 'YYYY-MM-DD') as termination_date
FROM TIES.TIES_GOOGLE_RUNBOARD tgr
JOIN TIES.TIES_RUNBOARDS rb ON rb.runboard_id = tgr.runboard_id
ORDER BY rb.runboard_id;

-- Count stops by runboard
PROMPT
PROMPT ============================================
PROMPT Stop Counts by Runboard
PROMPT ============================================
SELECT
    ts.runboard_id,
    rb.runboard_name,
    COUNT(DISTINCT ts.stop_abbreviation) as unique_stops,
    COUNT(*) as total_records
FROM TIES.TIES_STOPS ts
JOIN TIES.TIES_RUNBOARDS rb ON rb.runboard_id = ts.runboard_id
WHERE ts.runboard_id IN (SELECT runboard_id FROM TIES.TIES_GOOGLE_RUNBOARD)
GROUP BY ts.runboard_id, rb.runboard_name
ORDER BY ts.runboard_id;

-- Count stops in view
PROMPT
PROMPT ============================================
PROMPT Stops in Production GTFS View
PROMPT ============================================
SELECT
    COUNT(DISTINCT stop_id) as unique_stops,
    COUNT(*) as total_records
FROM TIES.TIES_GOOGLE_STOPS_VW;

-- Check route categories
PROMPT
PROMPT ============================================
PROMPT Route Categories in Production
PROMPT ============================================
SELECT
    cat.route_category,
    COUNT(DISTINCT tt.route_abbr) as routes,
    COUNT(DISTINCT tt.trip_id) as trips
FROM TIES.TIES_RPT_TRIPS tt
JOIN TIES.TIES_ROUTE_TYPE_CATEGORIES_VW cat
    ON cat.runboard_id = tt.runboard_id
    AND cat.route_type = tt.route_type
WHERE tt.runboard_id IN (SELECT runboard_id FROM TIES.TIES_GOOGLE_RUNBOARD)
GROUP BY cat.route_category
ORDER BY trips DESC;

-- Compare stop counts at different filter levels
PROMPT
PROMPT ============================================
PROMPT Stop Counts at Different Filter Levels
PROMPT ============================================
SELECT 'All stops in TIES_STOPS' as filter_level,
       COUNT(DISTINCT ts.stop_abbreviation) as stop_count
FROM TIES.TIES_STOPS ts
WHERE ts.runboard_id IN (SELECT runboard_id FROM TIES.TIES_GOOGLE_RUNBOARD)
UNION ALL
SELECT 'Stops with valid coordinates' as filter_level,
       COUNT(DISTINCT ts.stop_abbreviation) as stop_count
FROM TIES.TIES_STOPS ts
WHERE ts.runboard_id IN (SELECT runboard_id FROM TIES.TIES_GOOGLE_RUNBOARD)
  AND ts.stop_latitude IS NOT NULL
  AND ts.stop_longitude IS NOT NULL
UNION ALL
SELECT 'Stops used in trip events' as filter_level,
       COUNT(DISTINCT ts.stop_abbreviation) as stop_count
FROM TIES.TIES_STOPS ts
WHERE ts.runboard_id IN (SELECT runboard_id FROM TIES.TIES_GOOGLE_RUNBOARD)
  AND ts.stop_id IN (
    SELECT DISTINCT tte.stop_id
    FROM TIES.TIES_TRIP_EVENTS tte
    WHERE tte.runboard_id IN (SELECT runboard_id FROM TIES.TIES_GOOGLE_RUNBOARD)
  )
UNION ALL
SELECT 'Stops in GTFS view (final)' as filter_level,
       COUNT(DISTINCT stop_id) as stop_count
FROM TIES.TIES_GOOGLE_STOPS_VW;

EXIT;
EOF
        ;;

    *)
        echo "❌ Error: Invalid mode '$MODE'"
        echo ""
        echo "Usage: $0 [production|all|diagnostics]"
        echo ""
        echo "Modes:"
        echo "  production  - Use TIES_GOOGLE_STOPS_VW (RTD's production filter)"
        echo "  all         - All stops in current runboard (minimal filtering)"
        echo "  diagnostics - Run diagnostic queries (counts and checks)"
        echo ""
        exit 1
        ;;
esac

echo ""
echo "╔══════════════════════════════════════════════════════════════╗"
echo "║  Query Complete                                              ║"
echo "╚══════════════════════════════════════════════════════════════╝"
echo ""

if [[ "$MODE" != "diagnostics" ]]; then
    echo "Next steps:"
    echo "  1. Review output: $OUTPUT_FILE"
    echo "  2. If stop count is correct (~7,500), use this data"
    echo "  3. If stop count is too low, run diagnostics:"
    echo "     ./query-oracle-ties-stops.sh diagnostics"
    echo "  4. Convert to JSON and integrate with pipeline"
    echo ""
fi
