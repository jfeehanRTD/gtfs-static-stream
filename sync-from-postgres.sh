#!/bin/bash

set -e

# ============================================================================
# GTFS Static Stream - Sync JSON Data from PostgreSQL TIES
# ============================================================================
# Purpose: Export PostgreSQL TIES data to JSON format
# Frequency: After Oracle migration or when PostgreSQL data is updated
#
# Prerequisites:
#   1. PostgreSQL TIES database (ties-postgres) running on port 5433
#   2. Oracle data already migrated to PostgreSQL (use sync-from-oracle.sh for full workflow)
#   3. No VPN required (connects to local PostgreSQL)
#
# Usage: ./sync-from-postgres.sh
#
# This script:
#   1. Verifies PostgreSQL TIES database is accessible
#   2. Exports all GTFS data from PostgreSQL to JSON format
#   3. Shows data change summary
#   4. Prompts to commit changes to git
#
# NOTE: This only syncs PostgreSQL → JSON. For the full Oracle → PostgreSQL → JSON
#       workflow, use ./sync-from-oracle.sh instead.
# ============================================================================

# Colors
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

echo -e "${BLUE}╔══════════════════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║  GTFS Static Stream - Sync from PostgreSQL TIES             ║${NC}"
echo -e "${BLUE}╚══════════════════════════════════════════════════════════════╝${NC}"
echo ""

# Step 1: Verify prerequisites
echo -e "${BLUE}[1/5] Verifying prerequisites...${NC}"

# Check if ties-postgres is running
if ! docker ps | grep -q ties-postgres; then
    echo -e "${RED}❌ ERROR: ties-postgres container not running${NC}"
    echo ""
    echo "Start the TIES PostgreSQL database first:"
    echo "  docker-compose up -d ties-postgres"
    exit 1
fi

# Check PostgreSQL connection
if ! docker exec ties-postgres psql -U ties -d ties -c "\q" 2>/dev/null; then
    echo -e "${RED}❌ ERROR: Cannot connect to ties-postgres database${NC}"
    exit 1
fi

echo -e "${GREEN}✅ ties-postgres is running and accessible${NC}"

# Check if we can query data (skip if called from sync-from-oracle.sh)
if [ -z "$SKIP_DATA_CHECK" ]; then
    ROW_COUNT=$(docker exec ties-postgres psql -U ties -d ties -t -c "SELECT COUNT(*) FROM ties_google_routes_vw;" 2>/dev/null | tr -d ' ')

    if [ -z "$ROW_COUNT" ] || [ "$ROW_COUNT" -eq "0" ]; then
        echo -e "${YELLOW}⚠️  WARNING: No data found in TIES database${NC}"
        echo ""
        echo "You may need to migrate data from Oracle first:"
        echo "  1. Connect to VPN"
        echo "  2. Run: ./sync-from-oracle.sh"
        echo ""
        echo "Or if you have Oracle credentials configured:"
        echo "  1. source ~/ties-oracle-config.sh"
        echo "  2. ./gradlew runTIESMigrationRTD"
        echo ""
        read -p "Continue anyway? (y/N) " -n 1 -r
        echo
        if [[ ! $REPLY =~ ^[Yy]$ ]]; then
            exit 1
        fi
    else
        echo -e "${GREEN}✅ Found data in TIES database ($ROW_COUNT routes)${NC}"
    fi
else
    echo -e "${GREEN}✅ Skipping data check (migration just completed)${NC}"
fi

echo ""

# Step 2: Backup current JSON files
echo -e "${BLUE}[2/5] Backing up current JSON files...${NC}"

if [ -d "data/gtfs-json" ]; then
    BACKUP_DIR="data/gtfs-json-backup-$(date +%Y%m%d-%H%M%S)"
    cp -r data/gtfs-json "$BACKUP_DIR"
    echo -e "${GREEN}✅ Backup created: $BACKUP_DIR${NC}"
else
    echo -e "${YELLOW}⚠️  No existing JSON files to backup${NC}"
fi

echo ""

# Step 3: Build application if needed
echo -e "${BLUE}[3/5] Ensuring application is built...${NC}"

if [ ! -f "build/libs/gtfs-static-stream-1.0.0.jar" ]; then
    echo "Building application..."
    ./gradlew build -q
else
    echo -e "${GREEN}✅ Application already built${NC}"
fi

echo ""

# Step 4: Export data to JSON
echo -e "${BLUE}[4/5] Exporting GTFS data to JSON...${NC}"
echo ""

# Set environment for ties-postgres connection
export POSTGRES_URL="jdbc:postgresql://localhost:5433/ties"
export POSTGRES_USER="ties"
export POSTGRES_PASSWORD="TiesPassword123"
export DATA_DIR="data/gtfs-json"

# Run export
java -cp build/libs/gtfs-static-stream-1.0.0.jar com.rtd.gtfs.flink.DataExporter

echo ""

# Step 5: Show changes and commit prompt
echo -e "${BLUE}[5/5] Analyzing changes...${NC}"
echo ""

if [ -d ".git" ]; then
    # Check for changes in JSON files
    if git status --porcelain data/gtfs-json/ | grep -q .; then
        echo -e "${YELLOW}📝 JSON files have changed:${NC}"
        echo ""
        git status --short data/gtfs-json/
        echo ""

        # Show file size changes
        echo -e "${BLUE}File sizes:${NC}"
        du -sh data/gtfs-json/

        echo ""
        echo -e "${GREEN}╔══════════════════════════════════════════════════════════════╗${NC}"
        echo -e "${GREEN}║  JSON Data Export Complete!                                  ║${NC}"
        echo -e "${GREEN}╚══════════════════════════════════════════════════════════════╝${NC}"
        echo ""
        echo "Next steps:"
        echo ""
        echo "1. Review changes:"
        echo "   git diff data/gtfs-json/gtfs_routes.json | head -50"
        echo ""
        echo "2. Test Flink extraction with new data:"
        echo "   ./flink-extract.sh"
        echo ""
        echo "3. Validate generated GTFS:"
        echo "   ./validate-gtfs.sh output/gtfs/\$(date +%Y-%m-%d)/gtfs.zip"
        echo ""
        echo "4. Commit changes to git:"
        echo "   git add data/gtfs-json/"
        echo "   git commit -m \"Update GTFS data from Oracle TIES ($(date +%Y-%m-%d))\""
        echo ""
        echo "5. Push to remote (optional):"
        echo "   git push origin main"
        echo ""
    else
        echo -e "${GREEN}✅ No changes detected - JSON data is already up to date${NC}"
    fi
else
    echo -e "${YELLOW}⚠️  Not a git repository - skipping change detection${NC}"
    echo -e "${GREEN}✅ JSON data export complete${NC}"
fi

echo ""
echo -e "${BLUE}Summary:${NC}"
echo "  Data source: ties-postgres (localhost:5433)"
echo "  JSON files: data/gtfs-json/"
echo "  Total size: $(du -sh data/gtfs-json | cut -f1)"
echo "  Backup: ${BACKUP_DIR:-none}"
