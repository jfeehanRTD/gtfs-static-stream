#!/bin/bash

set -e

# ============================================================================
# GTFS Static Stream - Flink GTFS Extraction
# ============================================================================
# Purpose: Extract GTFS files using Apache Flink from JSON data sources
# Usage: ./flink-extract.sh
#
# Pure Flink pipeline - NO PostgreSQL required!
# Reads JSON files, produces GTFS files using Flink 2.0.0
#
# Perfect for integration with TransitStream Flink architecture.
# ============================================================================

# Colors
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

echo -e "${BLUE}╔══════════════════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║  GTFS Static Stream - Flink Extraction                      ║${NC}"
echo -e "${BLUE}╚══════════════════════════════════════════════════════════════╝${NC}"
echo ""

START_TIME=$(date +%s)

# Step 1: Check JSON data files
echo -e "${BLUE}[1/3] Checking JSON data files...${NC}"

if [ ! -d "data/gtfs-json" ] || [ -z "$(ls -A data/gtfs-json/*.json 2>/dev/null)" ]; then
    echo -e "${RED}❌ ERROR: No JSON data files found${NC}"
    echo ""
    echo "Export data first:"
    echo "  ./database/export-to-json.sh"
    echo ""
    echo "Or if you already have JSON files, place them in: data/gtfs-json/"
    exit 1
fi

JSON_COUNT=$(ls -1 data/gtfs-json/*.json 2>/dev/null | wc -l | tr -d ' ')
DATA_SIZE=$(du -sh data/gtfs-json | cut -f1)
echo -e "${GREEN}✅ Found ${JSON_COUNT} JSON files (${DATA_SIZE})${NC}"
echo ""

# Step 2: Build application
echo -e "${BLUE}[2/3] Building Flink application...${NC}"

if [ ! -f "build/libs/gtfs-static-stream-1.0.0.jar" ]; then
    ./gradlew clean build
else
    echo -e "${GREEN}✅ JAR already built${NC}"
fi
echo ""

# Step 3: Run Flink extraction
echo -e "${BLUE}[3/3] Running Flink GTFS extraction...${NC}"

# Set environment variables
export DATA_DIR="data/gtfs-json"
export OUTPUT_DIR="output/gtfs/$(date +%Y-%m-%d)"

# Run Flink job
java -cp build/libs/gtfs-static-stream-1.0.0.jar com.rtd.gtfs.flink.FlinkGTFSExtractor

END_TIME=$(date +%s)
DURATION=$((END_TIME - START_TIME))

echo ""
echo -e "${GREEN}╔══════════════════════════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║  Flink Extraction Complete!                                  ║${NC}"
echo -e "${GREEN}╚══════════════════════════════════════════════════════════════╝${NC}"
echo ""
echo -e "${GREEN}Duration: ${DURATION}s${NC}"
echo ""

# Show output summary
if [ -d "$OUTPUT_DIR" ]; then
    echo "Output directory: $OUTPUT_DIR"
    echo ""

    # Count files
    FILE_COUNT=$(ls -1 "$OUTPUT_DIR"/*.txt 2>/dev/null | wc -l | tr -d ' ')
    echo "Generated files: ${FILE_COUNT} GTFS files"

    # Show ZIP file
    if [ -f "$OUTPUT_DIR/gtfs.zip" ]; then
        ZIP_SIZE=$(du -h "$OUTPUT_DIR/gtfs.zip" | cut -f1)
        echo "GTFS package: gtfs.zip (${ZIP_SIZE})"
    fi

    echo ""
    echo "Architecture highlights:"
    echo "  ✅ Pure Flink 2.0.0 processing"
    echo "  ✅ No PostgreSQL runtime dependency"
    echo "  ✅ JSON data sinks ($(du -sh data/gtfs-json | cut -f1))"
    echo "  ✅ Integrates with TransitStream"
    echo ""
    echo "Next steps:"
    echo "1. Validate GTFS: ./validate-gtfs.sh $OUTPUT_DIR/gtfs.zip"
    echo "2. Integrate with TransitStream Flink pipeline"
    echo "3. Deploy to production"
fi
