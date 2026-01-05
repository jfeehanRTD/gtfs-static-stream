#!/bin/bash

set -e

# ============================================================================
# GTFS Pipeline - Quick Sync and Extract
# ============================================================================
# Purpose: One-command to sync data and generate GTFS feed
#
# Usage:
#   ./sync-and-extract.sh              # Full sync from Oracle + extract
#   ./sync-and-extract.sh --skip-sync  # Extract only (use cached JSON)
#   ./sync-and-extract.sh --help       # Show help
# ============================================================================

# Colors
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

show_help() {
    echo "GTFS Pipeline - Quick Sync and Extract"
    echo ""
    echo "Usage:"
    echo "  $0                  Full sync from Oracle + GTFS extraction"
    echo "  $0 --skip-sync      Extract GTFS only (use cached JSON data)"
    echo "  $0 --help           Show this help"
    echo ""
    echo "Full Sync Mode (default):"
    echo "  1. Connects to Oracle TIES (requires VPN)"
    echo "  2. Migrates data to PostgreSQL TIES"
    echo "  3. Exports PostgreSQL to JSON files"
    echo "  4. Extracts GTFS from JSON using Flink"
    echo "  5. Validates GTFS feed"
    echo ""
    echo "Skip Sync Mode (--skip-sync):"
    echo "  - Uses existing JSON data (no VPN needed)"
    echo "  - Fast extraction (~2 seconds)"
    echo "  - Good for daily GTFS generation"
    echo ""
    exit 0
}

# Parse arguments
SKIP_SYNC=false
if [[ "$1" == "--help" ]] || [[ "$1" == "-h" ]]; then
    show_help
elif [[ "$1" == "--skip-sync" ]]; then
    SKIP_SYNC=true
fi

echo -e "${BLUE}╔══════════════════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║  GTFS Pipeline - Sync and Extract                           ║${NC}"
echo -e "${BLUE}╚══════════════════════════════════════════════════════════════╝${NC}"
echo ""

if [ "$SKIP_SYNC" = true ]; then
    echo -e "${YELLOW}Mode: EXTRACT ONLY (using cached JSON data)${NC}"
    echo ""
    echo "This will:"
    echo "  ✓ Skip Oracle/PostgreSQL sync"
    echo "  ✓ Use existing JSON files (data/gtfs-json/)"
    echo "  ✓ Extract GTFS using Flink (~2 seconds)"
    echo "  ✓ Validate GTFS feed"
    echo ""
else
    echo -e "${BLUE}Mode: FULL SYNC + EXTRACT${NC}"
    echo ""
    echo "This will:"
    echo "  1. Sync Oracle TIES → PostgreSQL TIES → JSON files"
    echo "  2. Extract GTFS from JSON using Flink"
    echo "  3. Validate GTFS feed"
    echo ""
    echo -e "${YELLOW}⚠️  IMPORTANT: This requires VPN connection for Oracle access${NC}"
    echo ""
    read -p "Press Enter to continue, or Ctrl+C to abort..."
    echo ""
fi

# ============================================================================
# STEP 1: Data Sync (if not skipped)
# ============================================================================

if [ "$SKIP_SYNC" = false ]; then
    echo -e "${BLUE}═══════════════════════════════════════════════════════════════${NC}"
    echo -e "${BLUE}STEP 1: Sync Data from Oracle TIES${NC}"
    echo -e "${BLUE}═══════════════════════════════════════════════════════════════${NC}"
    echo ""

    # Run sync workflow
    ./sync-from-oracle.sh

    SYNC_EXIT=$?
    if [ $SYNC_EXIT -ne 0 ]; then
        echo ""
        echo -e "${RED}❌ ERROR: Data sync failed${NC}"
        exit 1
    fi

    echo ""
    echo -e "${GREEN}✅ Data sync complete${NC}"
    echo ""
    sleep 2
else
    echo -e "${BLUE}═══════════════════════════════════════════════════════════════${NC}"
    echo -e "${BLUE}STEP 1: Using Cached JSON Data${NC}"
    echo -e "${BLUE}═══════════════════════════════════════════════════════════════${NC}"
    echo ""

    # Check if JSON files exist
    if [ ! -d "data/gtfs-json" ] || [ -z "$(ls -A data/gtfs-json/*.json 2>/dev/null)" ]; then
        echo -e "${RED}❌ ERROR: No JSON data files found${NC}"
        echo ""
        echo "JSON data directory is empty or missing."
        echo "Run full sync first: ./sync-and-extract.sh"
        exit 1
    fi

    JSON_COUNT=$(ls -1 data/gtfs-json/*.json 2>/dev/null | wc -l | tr -d ' ')
    JSON_SIZE=$(du -sh data/gtfs-json 2>/dev/null | cut -f1)

    echo -e "${GREEN}✅ Found $JSON_COUNT JSON files ($JSON_SIZE)${NC}"
    echo ""

    # Show last sync time
    LATEST_JSON=$(ls -t data/gtfs-json/*.json | head -1)
    if [ -f "$LATEST_JSON" ]; then
        LAST_MODIFIED=$(stat -f "%Sm" -t "%Y-%m-%d %H:%M" "$LATEST_JSON" 2>/dev/null || stat -c "%y" "$LATEST_JSON" 2>/dev/null | cut -d'.' -f1)
        echo "Last synced: $LAST_MODIFIED"
        echo ""
    fi

    sleep 1
fi

# ============================================================================
# STEP 2: Extract GTFS
# ============================================================================

echo -e "${BLUE}═══════════════════════════════════════════════════════════════${NC}"
echo -e "${BLUE}STEP 2: Extract GTFS from JSON Data${NC}"
echo -e "${BLUE}═══════════════════════════════════════════════════════════════${NC}"
echo ""

./flink-extract.sh

EXTRACT_EXIT=$?
if [ $EXTRACT_EXIT -ne 0 ]; then
    echo ""
    echo -e "${RED}❌ ERROR: GTFS extraction failed${NC}"
    exit 1
fi

echo ""
echo -e "${GREEN}✅ GTFS extraction complete${NC}"
echo ""
sleep 2

# ============================================================================
# STEP 3: Validate GTFS
# ============================================================================

echo -e "${BLUE}═══════════════════════════════════════════════════════════════${NC}"
echo -e "${BLUE}STEP 3: Validate GTFS Feed${NC}"
echo -e "${BLUE}═══════════════════════════════════════════════════════════════${NC}"
echo ""

OUTPUT_DATE=$(date +%Y-%m-%d)
GTFS_ZIP="output/gtfs/$OUTPUT_DATE/gtfs.zip"

if [ ! -f "$GTFS_ZIP" ]; then
    echo -e "${RED}❌ ERROR: GTFS zip not found: $GTFS_ZIP${NC}"
    exit 1
fi

echo "Validating: $GTFS_ZIP"
echo ""

./validate-gtfs.sh "$GTFS_ZIP"

VALIDATE_EXIT=$?

echo ""

# ============================================================================
# FINAL SUMMARY
# ============================================================================

echo ""
echo -e "${GREEN}╔══════════════════════════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║  🎉 PIPELINE COMPLETE!                                      ║${NC}"
echo -e "${GREEN}╚══════════════════════════════════════════════════════════════╝${NC}"
echo ""

if [ "$SKIP_SYNC" = false ]; then
    echo "Completed steps:"
    echo "  ✅ Oracle TIES → PostgreSQL TIES → JSON files"
    echo "  ✅ JSON files → GTFS extraction (Flink)"
    echo "  ✅ GTFS validation"
else
    echo "Completed steps:"
    echo "  ✅ JSON files → GTFS extraction (Flink)"
    echo "  ✅ GTFS validation"
fi
echo ""

if [ -f "$GTFS_ZIP" ]; then
    echo "📦 Generated GTFS Feed:"
    echo "  Location: $GTFS_ZIP"
    echo "  Size: $(du -h "$GTFS_ZIP" | cut -f1)"
    echo ""

    # Show stop count
    STOPS_FILE="output/gtfs/$OUTPUT_DATE/stops.txt"
    if [ -f "$STOPS_FILE" ]; then
        STOP_COUNT=$(tail -n +2 "$STOPS_FILE" | wc -l | tr -d ' ')
        echo "  Stops: $STOP_COUNT"
    fi
    echo ""

    if [ $VALIDATE_EXIT -eq 0 ]; then
        echo -e "${GREEN}✅ Validation: PASSED${NC}"
    else
        echo -e "${YELLOW}⚠️  Validation: WARNINGS (check output above)${NC}"
    fi
    echo ""

    echo "Next steps:"
    echo "  1. Review validation results above"
    echo "  2. Compare with RTD: ./compare-with-rtd-published.sh"
    echo "  3. Deploy to production"
    echo ""

    if [ "$SKIP_SYNC" = false ]; then
        echo "  4. Commit JSON updates:"
        echo "     git add data/gtfs-json/"
        echo "     git commit -m \"Update GTFS data - $(date +%Y-%m-%d)\""
        echo ""
    fi
fi

echo "Pipeline completed at: $(date)"
echo ""
