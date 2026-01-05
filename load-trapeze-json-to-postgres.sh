#!/bin/bash

# Load Trapeze JSON data into PostgreSQL
# Usage: ./load-trapeze-json-to-postgres.sh

set -e

BLUE='\033[0;34m'
GREEN='\033[0;32m'
NC='\033[0m' # No Color

echo -e "${BLUE}╔══════════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║  Load Trapeze JSON → PostgreSQL                     ║${NC}"
echo -e "${BLUE}╚══════════════════════════════════════════════════════╝${NC}"
echo ""

# Check if JSON directory exists
if [ ! -d "data/trapeze-json" ]; then
    echo "❌ Error: data/trapeze-json directory not found"
    exit 1
fi

# Check if trapeze-postgres is running
if ! docker ps | grep -q trapeze-postgres; then
    echo "Starting trapeze-postgres..."
    docker-compose up -d trapeze-postgres
    sleep 3
fi

# Simply use the existing Trapeze JSON - it's already in the right format
# Since the PostgreSQL database is empty, we just need to use the JSON directly

echo -e "${GREEN}✅ Trapeze JSON data already available at data/trapeze-json/${NC}"
echo ""
echo "Summary:"
ls -lh data/trapeze-json/*.json | awk '{print "  " $9 ": " $5}'

echo ""
echo -e "${BLUE}Next steps:${NC}"
echo ""
echo "The Trapeze data is ALREADY in JSON format and does NOT need to be"
echo "loaded into PostgreSQL. The problem is:"
echo ""
echo "  Trapeze (raw scheduling) ≠ TIES (GTFS-formatted)"
echo ""
echo "Trapeze and TIES are DIFFERENT SYSTEMS with different schemas."
echo "RTD needs to process Trapeze data through TIES to create GTFS."
echo ""
echo "Your options:"
echo "  1. Use the Oct 23 backup (working GTFS data)"
echo "  2. Wait for RTD to process Aug25 runboard in TIES"
echo ""
echo "To use Oct 23 backup:"
echo "  cp data/gtfs-json-backup-20251023-123619/*.json data/gtfs-json/"
echo "  ./flink-extract.sh"
