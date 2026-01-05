#!/bin/bash

set -e

# ============================================================================
# GTFS Static Stream - NextGen Pipeline Extraction
# ============================================================================
# Purpose: Extract GTFS directly from PostgreSQL TIES database
# This mirrors the ./gradlew runNextGenCorePipeline from TransitStream project
#
# Prerequisites:
#   1. PostgreSQL TIES database (ties-postgres) running on port 5433
#   2. TIES views (ties_google_*_vw) exist in the database
#
# Usage: ./nextgen-extract.sh
# ============================================================================

# Colors
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

echo -e "${BLUE}╔══════════════════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║  GTFS Static Stream - NextGen Pipeline Extraction           ║${NC}"
echo -e "${BLUE}╚══════════════════════════════════════════════════════════════╝${NC}"
echo ""

# Step 1: Check prerequisites
echo -e "${BLUE}[1/3] Checking prerequisites...${NC}"

# Check if ties-postgres is running
if ! docker ps | grep -q ties-postgres; then
    echo -e "${RED}❌ ERROR: ties-postgres container not running${NC}"
    echo ""
    echo "Start the TIES PostgreSQL database first:"
    echo "  docker-compose up -d ties-postgres"
    exit 1
fi

echo -e "${GREEN}✅ ties-postgres is running${NC}"

# Test PostgreSQL connection
if ! docker exec ties-postgres psql -U ties -d ties -c "\q" 2>/dev/null; then
    echo -e "${RED}❌ ERROR: Cannot connect to ties-postgres database${NC}"
    exit 1
fi

echo -e "${GREEN}✅ PostgreSQL TIES database is accessible${NC}"

# Check for GTFS views
VIEW_COUNT=$(docker exec ties-postgres psql -U ties -d ties -t -c "SELECT COUNT(*) FROM information_schema.views WHERE table_name LIKE 'ties_google_%_vw';" 2>/dev/null | tr -d ' ')

if [ -z "$VIEW_COUNT" ] || [ "$VIEW_COUNT" -eq "0" ]; then
    echo -e "${YELLOW}⚠️  WARNING: No GTFS views found in TIES database${NC}"
    echo ""
    echo "Expected views like: ties_google_agency_vw, ties_google_routes_vw, etc."
    echo "You may need to create these views first or run Oracle migration."
    echo ""
    read -p "Continue anyway? (y/N) " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        exit 1
    fi
else
    echo -e "${GREEN}✅ Found $VIEW_COUNT GTFS views${NC}"
fi

echo ""

# Step 2: Build if needed
echo -e "${BLUE}[2/3] Ensuring application is built...${NC}"

if [ ! -f "build/libs/gtfs-static-stream-1.0.0.jar" ]; then
    echo "Building application..."
    ./gradlew build -q
    echo -e "${GREEN}✅ Build complete${NC}"
else
    echo -e "${GREEN}✅ Application already built${NC}"
fi

echo ""

# Step 3: Run extraction
echo -e "${BLUE}[3/3] Running NextGen Pipeline extraction...${NC}"
echo ""
echo "Extracting GTFS from PostgreSQL TIES database..."
echo "  Database: localhost:5433/ties"
echo "  Output: output/gtfs/$(date +%Y-%m-%d)/"
echo ""

# Set default environment variables if not already set
export POSTGRES_URL="${POSTGRES_TIES_URL:-jdbc:postgresql://localhost:5433/ties}"
export POSTGRES_USER="${POSTGRES_TIES_USER:-ties}"
export POSTGRES_PASSWORD="${POSTGRES_TIES_PASSWORD:-TiesPassword123}"
export OUTPUT_DIR="${OUTPUT_DIR:-output/gtfs/$(date +%Y-%m-%d)}"

# Run the NextGen pipeline
./gradlew runNextGenCorePipeline --quiet --console=plain

EXIT_CODE=$?

if [ $EXIT_CODE -ne 0 ]; then
    echo ""
    echo -e "${RED}❌ ERROR: NextGen Pipeline extraction failed${NC}"
    exit 1
fi

echo ""
echo -e "${GREEN}╔══════════════════════════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║  NextGen Pipeline Extraction Complete!                      ║${NC}"
echo -e "${GREEN}╚══════════════════════════════════════════════════════════════╝${NC}"
echo ""

OUTPUT_DATE=$(date +%Y-%m-%d)
OUTPUT_PATH="output/gtfs/$OUTPUT_DATE"

if [ -f "$OUTPUT_PATH/gtfs.zip" ]; then
    echo "GTFS feed created:"
    echo "  Location: $OUTPUT_PATH/gtfs.zip"
    echo "  Size: $(du -h "$OUTPUT_PATH/gtfs.zip" | cut -f1)"
    echo ""

    # List generated files
    echo "Generated files:"
    ls -lh "$OUTPUT_PATH"/*.txt 2>/dev/null | awk '{printf "  - %-30s %8s\n", $9, $5}' | sed "s|$OUTPUT_PATH/||g"
    echo ""

    echo "Next steps:"
    echo "  1. Validate: ./validate-gtfs.sh $OUTPUT_PATH/gtfs.zip"
    echo "  2. Deploy to production or publish feed"
else
    echo -e "${YELLOW}⚠️  Warning: gtfs.zip not found in expected location${NC}"
    echo "Check output directory: $OUTPUT_PATH"
fi

echo ""
