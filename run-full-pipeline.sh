#!/bin/bash

set -e

# ============================================================================
# GTFS Static Stream - Complete End-to-End Pipeline
# ============================================================================
# Purpose: Run the complete GTFS generation workflow from Oracle to final GTFS
#
# Prerequisites:
#   1. VPN connected (for Oracle TIES access)
#   2. Oracle credentials loaded: source ~/ties-oracle-config.sh
#   3. PostgreSQL TIES container running (ties-postgres:5433)
#
# Steps:
#   1. Migrate data from Oracle TIES → PostgreSQL TIES
#   2. Extract GTFS from PostgreSQL TIES → GTFS files
#   3. Validate generated GTFS feed
#
# Usage: ./run-full-pipeline.sh [RTD|CDOT|ALL]
# ============================================================================

# Colors
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

# Get agency parameter (default: RTD)
AGENCY="${1:-RTD}"

if [[ ! "$AGENCY" =~ ^(RTD|CDOT|ALL)$ ]]; then
    echo -e "${RED}❌ ERROR: Invalid agency '$AGENCY'${NC}"
    echo "Usage: $0 [RTD|CDOT|ALL]"
    exit 1
fi

echo -e "${BLUE}╔══════════════════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║  GTFS Static Stream - Complete End-to-End Pipeline          ║${NC}"
echo -e "${BLUE}╚══════════════════════════════════════════════════════════════╝${NC}"
echo ""
echo "Agency: $AGENCY"
echo ""

# ============================================================================
# STEP 1: Oracle TIES → PostgreSQL TIES Migration
# ============================================================================

echo -e "${BLUE}═══════════════════════════════════════════════════════════════${NC}"
echo -e "${BLUE}STEP 1: Migrate data from Oracle TIES to PostgreSQL TIES${NC}"
echo -e "${BLUE}═══════════════════════════════════════════════════════════════${NC}"
echo ""

# Check Oracle credentials
if [ -z "$ORACLE_TIES_URL" ] || [ -z "$ORACLE_TIES_USER" ] || [ -z "$ORACLE_TIES_PASSWORD" ]; then
    echo -e "${YELLOW}⚠️  WARNING: Oracle credentials not found in environment${NC}"
    echo ""
    echo "Please load Oracle credentials first:"
    echo "  source ~/ties-oracle-config.sh"
    echo ""
    read -p "Do you want to continue anyway? (y/N) " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        exit 1
    fi
fi

# Check if ties-postgres is running
echo "Checking PostgreSQL TIES database..."
if ! docker ps | grep -q ties-postgres; then
    echo -e "${RED}❌ ERROR: ties-postgres container not running${NC}"
    echo ""
    echo "Start the TIES PostgreSQL database first:"
    echo "  docker-compose up -d ties-postgres"
    exit 1
fi
echo -e "${GREEN}✅ ties-postgres is running${NC}"
echo ""

# Run migration
echo "Running TIES migration for agency: $AGENCY"
echo "This will extract 14 tables from Oracle and load into PostgreSQL..."
echo ""

case "$AGENCY" in
    RTD)
        ./gradlew runTIESMigrationRTD --console=plain
        ;;
    CDOT)
        ./gradlew runTIESMigrationCDOT --console=plain
        ;;
    ALL)
        ./gradlew runTIESMigrationALL --console=plain
        ;;
esac

MIGRATION_EXIT=$?

if [ $MIGRATION_EXIT -ne 0 ]; then
    echo ""
    echo -e "${RED}❌ ERROR: TIES migration failed${NC}"
    exit 1
fi

echo ""
echo -e "${GREEN}✅ STEP 1 COMPLETE: Oracle → PostgreSQL migration successful${NC}"
echo ""
sleep 2

# ============================================================================
# STEP 2: PostgreSQL TIES → GTFS Files Extraction
# ============================================================================

echo -e "${BLUE}═══════════════════════════════════════════════════════════════${NC}"
echo -e "${BLUE}STEP 2: Extract GTFS files from PostgreSQL TIES${NC}"
echo -e "${BLUE}═══════════════════════════════════════════════════════════════${NC}"
echo ""

echo "Running NextGen Pipeline extraction..."
echo "Output directory: output/gtfs/$(date +%Y-%m-%d)/"
echo ""

# Run NextGen extraction
./nextgen-extract.sh

EXTRACT_EXIT=$?

if [ $EXTRACT_EXIT -ne 0 ]; then
    echo ""
    echo -e "${RED}❌ ERROR: GTFS extraction failed${NC}"
    exit 1
fi

echo ""
echo -e "${GREEN}✅ STEP 2 COMPLETE: GTFS extraction successful${NC}"
echo ""
sleep 2

# ============================================================================
# STEP 3: Validate GTFS Feed
# ============================================================================

echo -e "${BLUE}═══════════════════════════════════════════════════════════════${NC}"
echo -e "${BLUE}STEP 3: Validate GTFS feed${NC}"
echo -e "${BLUE}═══════════════════════════════════════════════════════════════${NC}"
echo ""

OUTPUT_DATE=$(date +%Y-%m-%d)
GTFS_ZIP="output/gtfs/$OUTPUT_DATE/gtfs.zip"

if [ -f "$GTFS_ZIP" ]; then
    echo "Validating GTFS feed: $GTFS_ZIP"
    echo "Using RTD-specific GTFS validator (checks fare structure, airport stops, etc.)"
    echo ""

    # Run Java-based validation
    ./gradlew validateGTFS -PgtfsFile="$GTFS_ZIP" --console=plain
    VALIDATE_EXIT=$?

    if [ $VALIDATE_EXIT -eq 0 ]; then
        echo ""
        echo -e "${GREEN}✅ STEP 3 COMPLETE: GTFS validation successful${NC}"
    else
        echo ""
        echo -e "${RED}❌ ERROR: GTFS validation failed${NC}"
        echo "Check validation output above for details."
        echo ""
        echo "Common issues:"
        echo "  - Unauthorized airport fares ($10.00 on non-airport routes)"
        echo "  - Cumulative fares creating $12.75 total (Google Maps issue)"
        echo "  - Missing required GTFS files"
        echo "  - Invalid stop coordinates or duplicate IDs"
    fi
else
    echo -e "${RED}❌ ERROR: GTFS zip file not found: $GTFS_ZIP${NC}"
    VALIDATE_EXIT=1
fi

echo ""
sleep 1

# ============================================================================
# FINAL SUMMARY
# ============================================================================

echo ""
echo -e "${GREEN}╔══════════════════════════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║  🎉 COMPLETE END-TO-END PIPELINE FINISHED!                  ║${NC}"
echo -e "${GREEN}╚══════════════════════════════════════════════════════════════╝${NC}"
echo ""

echo "Summary:"
echo "  ✅ Step 1: Oracle TIES → PostgreSQL TIES migration ($AGENCY)"
echo "  ✅ Step 2: PostgreSQL TIES → GTFS files extraction"
echo "  ✅ Step 3: GTFS validation"
echo ""

if [ -f "$GTFS_ZIP" ]; then
    echo "📦 Final GTFS Feed:"
    echo "  Location: $GTFS_ZIP"
    echo "  Size: $(du -h "$GTFS_ZIP" | cut -f1)"
    echo ""

    # Count files
    FILE_COUNT=$(unzip -l "$GTFS_ZIP" 2>/dev/null | grep ".txt" | wc -l | tr -d ' ')
    echo "  Files: $FILE_COUNT GTFS files"
    echo ""

    echo "Next steps:"
    echo "  1. Review validation results above"
    echo "  2. Compare with published RTD feed: ./compare-with-rtd-published.sh"
    echo "  3. Deploy to production or publish feed"
    echo "  4. Upload to Google Transit Partner Dashboard"
fi

echo ""
echo "Pipeline completed at: $(date)"
echo ""
