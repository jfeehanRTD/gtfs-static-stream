#!/bin/bash

# ============================================================================
# GTFS Static Stream - Continuous TIES Change Monitoring
# ============================================================================
# Purpose: Periodically check for Oracle TIES data changes
# Usage: ./monitor-ties-changes.sh [interval_minutes]
#
# This script runs continuously and checks for changes at specified intervals.
# When changes are detected, it can optionally trigger automatic sync.
#
# Examples:
#   ./monitor-ties-changes.sh          # Check every 60 minutes (default)
#   ./monitor-ties-changes.sh 30       # Check every 30 minutes
#   ./monitor-ties-changes.sh 1440     # Check once per day
# ============================================================================

# Get interval from argument or default to 60 minutes
INTERVAL_MINUTES=${1:-60}
INTERVAL_SECONDS=$((INTERVAL_MINUTES * 60))

# Colors
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
GRAY='\033[0;90m'
NC='\033[0m' # No Color

# Configuration
AUTO_SYNC=${AUTO_SYNC:-false}  # Set to 'true' to enable automatic sync
LOG_FILE="logs/ties-monitoring.log"

# Create logs directory
mkdir -p logs

echo -e "${BLUE}╔══════════════════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║  GTFS TIES Change Monitoring - Starting                     ║${NC}"
echo -e "${BLUE}╚══════════════════════════════════════════════════════════════╝${NC}"
echo ""
echo "Configuration:"
echo "  Check interval: $INTERVAL_MINUTES minutes"
echo "  Auto sync:      $AUTO_SYNC"
echo "  Log file:       $LOG_FILE"
echo ""
echo "Press Ctrl+C to stop monitoring"
echo ""

# Function to log with timestamp
log() {
    local timestamp=$(date "+%Y-%m-%d %H:%M:%S")
    echo "[$timestamp] $1" | tee -a "$LOG_FILE"
}

# Function to check for changes
check_changes() {
    local timestamp=$(date "+%Y-%m-%d %H:%M:%S")

    echo -e "${GRAY}──────────────────────────────────────────────────────────────${NC}"
    log "Running change detection..."

    # Run change detection script
    if ./check-for-changes.sh > /tmp/change-check.log 2>&1; then
        # No changes detected (exit code 0)
        echo -e "${GREEN}✅ No changes detected${NC}"
        log "No changes detected"
        cat /tmp/change-check.log | grep -A5 "NO CHANGES" | tee -a "$LOG_FILE"
    else
        EXIT_CODE=$?

        if [ $EXIT_CODE -eq 1 ]; then
            # Changes detected
            echo -e "${YELLOW}⚠️  CHANGES DETECTED!${NC}"
            log "CHANGES DETECTED - Sync required"

            # Show change summary
            cat /tmp/change-check.log | tee -a "$LOG_FILE"

            # Send notification (if configured)
            if command -v osascript &> /dev/null; then
                osascript -e 'display notification "RTD TIES data has changed. Sync required." with title "GTFS Change Detected"'
            fi

            # Auto-sync if enabled
            if [ "$AUTO_SYNC" = "true" ]; then
                echo ""
                echo -e "${BLUE}Auto-sync enabled - running sync...${NC}"
                log "Starting automatic sync (PostgreSQL → JSON)..."

                if ./sync-from-postgres.sh | tee -a "$LOG_FILE"; then
                    log "Automatic sync completed successfully"

                    # Test extraction
                    log "Testing Flink extraction..."
                    if ./flink-extract.sh | tee -a "$LOG_FILE"; then
                        log "Flink extraction successful"

                        # Commit changes
                        if [ -d ".git" ]; then
                            log "Committing changes to git..."
                            git add data/gtfs-json/
                            git commit -m "Auto-update GTFS data from Oracle TIES - $(date +%Y-%m-%d)" | tee -a "$LOG_FILE"
                            log "Changes committed to git"
                        fi
                    else
                        log "ERROR: Flink extraction failed"
                    fi
                else
                    log "ERROR: Automatic sync failed"
                fi
            else
                echo ""
                echo -e "${YELLOW}Manual sync required. Run:${NC}"
                echo "  ./sync-from-postgres.sh  (if PostgreSQL is already updated)"
                echo "  OR"
                echo "  ./sync-from-oracle.sh    (full Oracle → PostgreSQL → JSON workflow)"
            fi
        else
            # Error (exit code 2)
            echo -e "${RED}❌ Error checking for changes${NC}"
            log "ERROR: Change detection failed"
            cat /tmp/change-check.log | tee -a "$LOG_FILE"
        fi
    fi

    echo -e "${GRAY}Next check in $INTERVAL_MINUTES minutes...${NC}"
    echo ""
}

# Trap Ctrl+C
trap 'echo ""; echo "Monitoring stopped"; log "Monitoring stopped by user"; exit 0' INT

# Initial check
log "TIES monitoring started (interval: $INTERVAL_MINUTES minutes)"
check_changes

# Continuous monitoring loop
while true; do
    sleep $INTERVAL_SECONDS
    check_changes
done
