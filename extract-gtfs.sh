#!/bin/bash

set -e

# ============================================================================
# GTFS Static Stream - Extraction Script
# ============================================================================
# Purpose: Extract GTFS static data from PostgreSQL
# Usage: ./extract-gtfs.sh [options]
#
# Options:
#   --date DATE       Extract for specific date (YYYY-MM-DD)
#   --output DIR      Custom output directory
#   --validate        Run GTFS validator after extraction
#   --help           Show this help message
# ============================================================================

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Default values
EXTRACT_DATE=$(date +%Y-%m-%d)
CUSTOM_OUTPUT=""
VALIDATE=false

# Parse command line arguments
while [[ $# -gt 0 ]]; do
    case $1 in
        --date)
            EXTRACT_DATE="$2"
            shift 2
            ;;
        --output)
            CUSTOM_OUTPUT="$2"
            shift 2
            ;;
        --validate)
            VALIDATE=true
            shift
            ;;
        --help)
            echo "Usage: $0 [options]"
            echo ""
            echo "Options:"
            echo "  --date DATE       Extract for specific date (YYYY-MM-DD)"
            echo "  --output DIR      Custom output directory"
            echo "  --validate        Run GTFS validator after extraction"
            echo "  --help           Show this help message"
            echo ""
            echo "Examples:"
            echo "  $0                                    # Extract with today's date"
            echo "  $0 --date 2025-10-23                  # Extract for specific date"
            echo "  $0 --output /tmp/gtfs                 # Custom output directory"
            echo "  $0 --validate                         # Extract and validate"
            exit 0
            ;;
        *)
            echo "Unknown option: $1"
            echo "Use --help for usage information"
            exit 1
            ;;
    esac
done

echo -e "${BLUE}=== GTFS Static Stream - Extraction ===${NC}"
echo ""

# Load environment variables if .env exists
if [ -f .env ]; then
    echo -e "${GREEN}Loading environment variables from .env${NC}"
    set -a
    source .env
    set +a
else
    echo -e "${YELLOW}⚠️  No .env file found, using defaults${NC}"
    echo "   Create .env from .env.example: cp .env.example .env"
fi

# Set output directory
if [ -n "$CUSTOM_OUTPUT" ]; then
    export OUTPUT_DIR="$CUSTOM_OUTPUT"
else
    export OUTPUT_DIR="${OUTPUT_DIR:-output/gtfs/$EXTRACT_DATE}"
fi

echo "Date: $EXTRACT_DATE"
echo "Output: $OUTPUT_DIR"
echo ""

# Verify PostgreSQL is accessible
echo -e "${BLUE}Checking database connection...${NC}"
POSTGRES_HOST=$(echo ${POSTGRES_URL:-jdbc:postgresql://localhost:5434/gtfs} | sed 's|jdbc:postgresql://||' | cut -d'/' -f1 | cut -d':' -f1)
POSTGRES_PORT=$(echo ${POSTGRES_URL:-jdbc:postgresql://localhost:5434/gtfs} | sed 's|jdbc:postgresql://||' | cut -d'/' -f1 | cut -d':' -f2)
POSTGRES_DB=$(echo ${POSTGRES_URL:-jdbc:postgresql://localhost:5434/gtfs} | sed 's|jdbc:postgresql://||' | cut -d'/' -f2)
POSTGRES_USER=${POSTGRES_USER:-gtfs}
POSTGRES_PASSWORD=${POSTGRES_PASSWORD:-gtfsPassword123}

PGPASSWORD=$POSTGRES_PASSWORD psql -h $POSTGRES_HOST -p $POSTGRES_PORT -U $POSTGRES_USER -d $POSTGRES_DB -c "\q" 2>/dev/null || {
    echo -e "${RED}❌ ERROR: Cannot connect to PostgreSQL at $POSTGRES_HOST:$POSTGRES_PORT${NC}"
    echo ""
    echo "Troubleshooting steps:"
    echo "1. Check if PostgreSQL container is running:"
    echo "   docker ps | grep gtfs-postgres"
    echo ""
    echo "2. Start PostgreSQL if not running:"
    echo "   docker-compose up -d"
    echo ""
    echo "3. Check connection settings in .env file"
    exit 1
}
echo -e "${GREEN}✅ Database connection successful${NC}"
echo ""

# Verify views exist
echo -e "${BLUE}Verifying database views...${NC}"
VIEW_COUNT=$(PGPASSWORD=$POSTGRES_PASSWORD psql -h $POSTGRES_HOST -p $POSTGRES_PORT -U $POSTGRES_USER -d $POSTGRES_DB -t -c "SELECT COUNT(*) FROM information_schema.views WHERE table_schema = 'public' AND table_name LIKE 'gtfs_%';" | tr -d ' ')

if [ "$VIEW_COUNT" -lt 16 ]; then
    echo -e "${RED}❌ ERROR: Expected 16 views, found $VIEW_COUNT${NC}"
    echo ""
    echo "Views are missing. Initialize the database:"
    echo "  docker exec -i gtfs-postgres psql -U gtfs -d gtfs < database/init/01-create-views.sql"
    exit 1
fi
echo -e "${GREEN}✅ Found $VIEW_COUNT views${NC}"
echo ""

# Build application if JAR doesn't exist
JAR_FILE="build/libs/gtfs-static-stream-1.0.0.jar"
if [ ! -f "$JAR_FILE" ]; then
    echo -e "${YELLOW}⚠️  JAR not found, building application...${NC}"
    ./gradlew clean build
    echo ""
fi

# Create output directory
mkdir -p "$OUTPUT_DIR"

# Run extraction
echo -e "${BLUE}Starting GTFS extraction...${NC}"
echo ""

START_TIME=$(date +%s)

java -jar "$JAR_FILE"
EXTRACTION_STATUS=$?

END_TIME=$(date +%s)
DURATION=$((END_TIME - START_TIME))

echo ""

if [ $EXTRACTION_STATUS -eq 0 ]; then
    echo -e "${GREEN}✅ Extraction completed successfully in ${DURATION}s${NC}"
else
    echo -e "${RED}❌ Extraction failed with exit code $EXTRACTION_STATUS${NC}"
    exit $EXTRACTION_STATUS
fi

# Show output files
echo ""
echo -e "${BLUE}Generated files:${NC}"
ls -lh "$OUTPUT_DIR" | grep -E "\.(txt|zip)$" | awk '{printf "  %-20s %8s\n", $9, $5}'

# Calculate total rows
echo ""
echo -e "${BLUE}File statistics:${NC}"
for file in "$OUTPUT_DIR"/*.txt; do
    if [ -f "$file" ]; then
        filename=$(basename "$file")
        row_count=$(($(wc -l < "$file") - 1))  # Subtract header row
        printf "  %-30s %10s rows\n" "$filename" "$(printf "%'d" $row_count)"
    fi
done

# Calculate total size
TOTAL_SIZE=$(du -sh "$OUTPUT_DIR" | cut -f1)
echo ""
echo -e "${GREEN}Total output size: $TOTAL_SIZE${NC}"

# Run validation if requested
if [ "$VALIDATE" = true ]; then
    echo ""
    echo -e "${BLUE}Running GTFS validation...${NC}"

    GTFS_ZIP="$OUTPUT_DIR/gtfs.zip"
    if [ ! -f "$GTFS_ZIP" ]; then
        echo -e "${RED}❌ ERROR: GTFS ZIP not found at $GTFS_ZIP${NC}"
        exit 1
    fi

    VALIDATOR_JAR="${VALIDATOR_JAR_PATH:-gtfs-validator.jar}"
    if [ ! -f "$VALIDATOR_JAR" ]; then
        echo -e "${YELLOW}⚠️  GTFS validator not found, downloading...${NC}"
        curl -L https://github.com/MobilityData/gtfs-validator/releases/latest/download/gtfs-validator-cli.jar -o "$VALIDATOR_JAR"
    fi

    VALIDATION_OUTPUT="$OUTPUT_DIR/validation"
    mkdir -p "$VALIDATION_OUTPUT"

    java -jar "$VALIDATOR_JAR" -i "$GTFS_ZIP" -o "$VALIDATION_OUTPUT"

    echo ""
    echo -e "${GREEN}✅ Validation complete${NC}"
    echo "   Results: $VALIDATION_OUTPUT/report.html"
fi

echo ""
echo -e "${GREEN}=== Extraction Complete ===${NC}"
echo ""
echo "Next steps:"
echo "1. Verify output: ls -lh $OUTPUT_DIR"
echo "2. Validate feed: ./validate-gtfs.sh $OUTPUT_DIR/gtfs.zip"
echo "3. Upload to Google Transit Partner Dashboard"
