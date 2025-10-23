#!/bin/bash

set -e

# ============================================================================
# GTFS Static Stream - Standalone Extraction Script
# ============================================================================
# Purpose: Complete GTFS extraction with temporary PostgreSQL
# Usage: ./extract-standalone.sh [--keep-db]
#
# This script performs a complete standalone extraction:
# 1. Start PostgreSQL container (if not running)
# 2. Load CSV data into database
# 3. Run GTFS extraction
# 4. Stop PostgreSQL container (unless --keep-db specified)
#
# Perfect for CI/CD pipelines and scheduled jobs!
# ============================================================================

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Configuration
KEEP_DB=false
CLEAN_DATA=false

# Parse arguments
while [[ $# -gt 0 ]]; do
    case $1 in
        --keep-db)
            KEEP_DB=true
            shift
            ;;
        --clean)
            CLEAN_DATA=true
            shift
            ;;
        --help)
            echo "Usage: $0 [options]"
            echo ""
            echo "Options:"
            echo "  --keep-db    Keep PostgreSQL running after extraction"
            echo "  --clean      Remove old output files before extraction"
            echo "  --help       Show this help message"
            echo ""
            echo "This script performs a complete standalone GTFS extraction:"
            echo "1. Start PostgreSQL (temporary)"
            echo "2. Load data from CSV files"
            echo "3. Extract GTFS files"
            echo "4. Stop PostgreSQL (unless --keep-db)"
            exit 0
            ;;
        *)
            echo "Unknown option: $1"
            echo "Use --help for usage information"
            exit 1
            ;;
    esac
done

echo -e "${BLUE}╔══════════════════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║  GTFS Static Stream - Standalone Extraction                 ║${NC}"
echo -e "${BLUE}╚══════════════════════════════════════════════════════════════╝${NC}"
echo ""

START_TIME=$(date +%s)

# Step 1: Check if data exists
echo -e "${BLUE}[1/5] Checking data files...${NC}"
if [ ! -d "database/sample-data" ] || [ -z "$(ls -A database/sample-data/*.csv 2>/dev/null)" ]; then
    echo -e "${RED}❌ ERROR: No CSV data files found${NC}"
    echo ""
    echo "Export data first:"
    echo "  ./database/export-from-ties.sh"
    exit 1
fi

CSV_COUNT=$(ls -1 database/sample-data/*.csv 2>/dev/null | wc -l | tr -d ' ')
DATA_SIZE=$(du -sh database/sample-data | cut -f1)
echo -e "${GREEN}✅ Found ${CSV_COUNT} CSV files (${DATA_SIZE})${NC}"
echo ""

# Step 2: Start PostgreSQL
echo -e "${BLUE}[2/5] Starting PostgreSQL...${NC}"

# Check if already running
if docker ps --format '{{.Names}}' | grep -q '^gtfs-postgres$'; then
    echo -e "${YELLOW}⚠️  PostgreSQL already running${NC}"
    DB_WAS_RUNNING=true
else
    echo "Starting container..."
    docker-compose up -d postgres
    DB_WAS_RUNNING=false

    # Wait for PostgreSQL to be ready
    echo "Waiting for PostgreSQL to be ready..."
    sleep 5

    # Check health
    for i in {1..30}; do
        if docker exec gtfs-postgres pg_isready -U gtfs >/dev/null 2>&1; then
            echo -e "${GREEN}✅ PostgreSQL ready${NC}"
            break
        fi
        if [ $i -eq 30 ]; then
            echo -e "${RED}❌ ERROR: PostgreSQL failed to start${NC}"
            exit 1
        fi
        sleep 1
    done
fi
echo ""

# Step 3: Load data
echo -e "${BLUE}[3/5] Loading data into PostgreSQL...${NC}"
./database/load-sample-data.sh
echo ""

# Step 4: Build and run extraction
echo -e "${BLUE}[4/5] Running GTFS extraction...${NC}"

# Clean old output if requested
if [ "$CLEAN_DATA" = true ]; then
    echo "Cleaning old output files..."
    rm -rf output/gtfs/*
fi

# Check if JAR exists
if [ ! -f "build/libs/gtfs-static-stream-1.0.0.jar" ]; then
    echo "Building application..."
    ./gradlew clean build -q
fi

# Set environment to use gtfs-postgres
export POSTGRES_URL="jdbc:postgresql://localhost:5434/gtfs"
export POSTGRES_USER="gtfs"
export POSTGRES_PASSWORD="gtfsPassword123"

# Run extraction
java -jar build/libs/gtfs-static-stream-1.0.0.jar

echo ""

# Step 5: Cleanup
echo -e "${BLUE}[5/5] Cleanup...${NC}"

if [ "$KEEP_DB" = true ]; then
    echo -e "${YELLOW}⚠️  Keeping PostgreSQL running (--keep-db specified)${NC}"
    echo "   Stop manually: docker-compose down"
elif [ "$DB_WAS_RUNNING" = true ]; then
    echo -e "${YELLOW}⚠️  PostgreSQL was already running, keeping it running${NC}"
else
    echo "Stopping PostgreSQL..."
    docker-compose down
    echo -e "${GREEN}✅ PostgreSQL stopped${NC}"
fi

END_TIME=$(date +%s)
DURATION=$((END_TIME - START_TIME))

echo ""
echo -e "${GREEN}╔══════════════════════════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║  Extraction Complete!                                        ║${NC}"
echo -e "${GREEN}╚══════════════════════════════════════════════════════════════╝${NC}"
echo ""
echo -e "${GREEN}Duration: ${DURATION}s${NC}"
echo ""

# Show output summary
OUTPUT_DATE=$(date +%Y-%m-%d)
OUTPUT_DIR="output/gtfs/$OUTPUT_DATE"

if [ -d "$OUTPUT_DIR" ]; then
    echo "Output directory: $OUTPUT_DIR"
    echo ""

    # Count files
    FILE_COUNT=$(ls -1 "$OUTPUT_DIR"/*.txt 2>/dev/null | wc -l | tr -d ' ')
    echo "Generated files: ${FILE_COUNT}"

    # Show ZIP file if exists
    if [ -f "$OUTPUT_DIR/gtfs.zip" ]; then
        ZIP_SIZE=$(du -h "$OUTPUT_DIR/gtfs.zip" | cut -f1)
        echo "GTFS package: gtfs.zip (${ZIP_SIZE})"
    fi

    echo ""
    echo "Next steps:"
    echo "1. Validate GTFS: ./validate-gtfs.sh $OUTPUT_DIR/gtfs.zip"
    echo "2. Upload to Google Transit Partner Dashboard"
    echo "3. Deploy to production"
fi
