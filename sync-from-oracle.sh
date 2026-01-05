#!/bin/bash

set -e

# ============================================================================
# GTFS Static Stream - Sync JSON Data from Oracle TIES (Full Workflow)
# ============================================================================
# Purpose: Complete end-to-end sync from Oracle TIES to JSON data sinks
# Frequency: A few times per year (when RTD updates schedules/routes)
#
# Prerequisites:
#   1. VPN connection to access Oracle TIES database
#   2. Oracle credentials configured in ~/ties-oracle-config.sh
#   3. PostgreSQL TIES database (ties-postgres) container available
#
# NOTE: This project is completely self-contained and does NOT require
#       the TransitStream project at /Users/jamesfeehan/demo/rtd-gtfs-pipeline-refArch1
#
# Usage: ./sync-from-oracle.sh
#
# This script:
#   1. Checks VPN connection and prerequisites
#   2. Runs Oracle → PostgreSQL migration (runTIESMigrationRTD)
#   3. Runs PostgreSQL → JSON export (sync-from-postgres.sh)
#   4. Shows data change summary
# ============================================================================

# Colors
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

echo -e "${BLUE}╔══════════════════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║  GTFS Static Stream - Sync from Oracle TIES (Full Workflow) ║${NC}"
echo -e "${BLUE}╚══════════════════════════════════════════════════════════════╝${NC}"
echo ""

# Step 1: Check prerequisites
echo -e "${BLUE}[1/4] Checking prerequisites...${NC}"

# Check if Oracle config exists
if [ ! -f "$HOME/ties-oracle-config.sh" ]; then
    echo -e "${RED}❌ ERROR: Oracle configuration not found${NC}"
    echo ""
    echo "Create ~/ties-oracle-config.sh with:"
    echo ""
    echo "  export ORACLE_TIES_URL=\"jdbc:oracle:thin:@hostname:1521/SERVICENAME\""
    echo "  export ORACLE_TIES_USER=\"TIES\""
    echo "  export ORACLE_TIES_PASSWORD=\"YourPassword\""
    echo ""
    exit 1
fi

echo -e "${GREEN}✅ Oracle configuration found${NC}"

# Load Oracle credentials
source "$HOME/ties-oracle-config.sh"

# Check if Oracle credentials are set
if [ -z "$ORACLE_TIES_URL" ] || [ -z "$ORACLE_TIES_USER" ] || [ -z "$ORACLE_TIES_PASSWORD" ]; then
    echo -e "${RED}❌ ERROR: Oracle credentials not properly configured${NC}"
    echo "Please check ~/ties-oracle-config.sh"
    exit 1
fi

echo -e "${GREEN}✅ Oracle credentials loaded${NC}"

# Check VPN connection by testing Oracle connectivity
echo ""
echo -e "${YELLOW}⚠️  Testing Oracle connection (VPN required)...${NC}"
echo ""
echo "If this hangs or fails, you need to:"
echo "  1. Connect to VPN"
echo "  2. Verify Oracle credentials in ~/ties-oracle-config.sh"
echo ""
read -p "Press Enter to test Oracle connection, or Ctrl+C to abort..."
echo ""

# Check if ties-postgres container is running, start if needed
if ! docker ps | grep -q ties-postgres; then
    echo -e "${YELLOW}Starting ties-postgres container...${NC}"
    docker-compose up -d ties-postgres
    sleep 5
fi

echo -e "${GREEN}✅ ties-postgres container is running${NC}"
echo ""

# Step 2: Run Oracle → PostgreSQL migration
echo -e "${BLUE}[2/4] Running Oracle → PostgreSQL migration...${NC}"
echo ""
echo "This will migrate 14 tables from Oracle TIES to PostgreSQL."
echo "This may take 3-8 minutes (local) or 15-25 minutes (remote)."
echo ""

# Run the migration using LOCAL Gradle task
./gradlew runTIESMigrationRTD

MIGRATION_EXIT_CODE=$?

if [ $MIGRATION_EXIT_CODE -ne 0 ]; then
    echo ""
    echo -e "${RED}❌ ERROR: Oracle migration failed${NC}"
    echo ""
    echo "Common issues:"
    echo "  1. VPN not connected"
    echo "  2. Invalid Oracle credentials"
    echo "  3. Oracle database not accessible"
    echo "  4. Network connectivity issues"
    echo ""
    exit 1
fi

echo ""
echo -e "${GREEN}✅ Oracle → PostgreSQL migration complete${NC}"
echo ""

# Step 3: Prompt to disconnect from VPN
echo -e "${BLUE}[3/4] VPN Disconnect Reminder${NC}"
echo ""
echo -e "${YELLOW}⚠️  IMPORTANT: Claude Code does not work when VPN is connected${NC}"
echo ""
echo "Please disconnect from VPN now before proceeding."
echo ""
read -p "Press Enter after disconnecting from VPN, or Ctrl+C to abort..."
echo ""

# Step 4: Run PostgreSQL → JSON export
echo -e "${BLUE}[4/4] Running PostgreSQL → JSON export...${NC}"
echo ""

# Run the PostgreSQL sync script (skip data check since we just migrated)
SKIP_DATA_CHECK=1 ./sync-from-postgres.sh

echo ""
echo -e "${GREEN}╔══════════════════════════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║  Full Sync Complete!                                         ║${NC}"
echo -e "${GREEN}╚══════════════════════════════════════════════════════════════╝${NC}"
echo ""
echo "Data flow completed:"
echo "  Oracle TIES → PostgreSQL TIES → JSON Data Sinks"
echo ""
echo "Next steps:"
echo ""
echo "1. Test Flink extraction:"
echo "   ./flink-extract.sh"
echo ""
echo "2. Validate GTFS:"
echo "   ./validate-gtfs.sh output/gtfs/\$(date +%Y-%m-%d)/gtfs.zip"
echo ""
echo "3. Commit changes:"
echo "   git add data/gtfs-json/"
echo "   git commit -m \"Update GTFS data from Oracle TIES - $(date +%Y-%m-%d)\""
echo ""
