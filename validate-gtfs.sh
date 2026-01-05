#!/bin/bash

set -e

# ============================================================================
# GTFS Static Stream - GTFS Validation
# ============================================================================
# Purpose: Validate GTFS feed for compliance and RTD-specific rules
# Usage: ./validate-gtfs.sh [path/to/gtfs.zip]
#
# Validates:
#  - GTFS specification compliance
#  - RTD-specific business rules
#  - Data integrity and relationships
# ============================================================================

# Colors
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

echo -e "${BLUE}╔══════════════════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║  GTFS Static Stream - GTFS Validation                       ║${NC}"
echo -e "${BLUE}╚══════════════════════════════════════════════════════════════╝${NC}"
echo ""

# Get GTFS file path from argument or use default
if [ -n "$1" ]; then
    GTFS_FILE="$1"
else
    # Default to today's date
    GTFS_FILE="output/gtfs/$(date +%Y-%m-%d)/gtfs.zip"
fi

# Check if file exists
if [ ! -f "$GTFS_FILE" ]; then
    echo -e "${RED}❌ ERROR: GTFS file not found: $GTFS_FILE${NC}"
    echo ""
    echo "Usage: ./validate-gtfs.sh [path/to/gtfs.zip]"
    echo ""
    echo "Examples:"
    echo "  ./validate-gtfs.sh output/gtfs/2025-10-27/gtfs.zip"
    echo "  ./validate-gtfs.sh                    # Uses today's date"
    exit 1
fi

echo -e "${BLUE}Validating: ${NC}$GTFS_FILE"
FILE_SIZE=$(du -h "$GTFS_FILE" | cut -f1)
echo -e "${BLUE}File size:  ${NC}$FILE_SIZE"
echo ""

# Run validation using Gradle task
echo -e "${BLUE}Running validation...${NC}"
echo ""

./gradlew validateGTFS -PgtfsFile="$GTFS_FILE" --quiet

echo ""
echo -e "${GREEN}╔══════════════════════════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║  Validation Complete!                                        ║${NC}"
echo -e "${GREEN}╚══════════════════════════════════════════════════════════════╝${NC}"
