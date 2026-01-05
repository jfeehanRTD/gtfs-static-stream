#!/bin/bash

# Extract Trapeze data to JSON files (requires VPN connection)
# This script extracts raw Trapeze data and saves it as JSON for offline processing
#
# Usage:
#   ./trapeze-extract.sh                    # Use latest runboard
#   ./trapeze-extract.sh Aug25              # Specify runboard
#
# Prerequisites:
#   - VPN connection to Trapeze database
#   - Trapeze credentials in environment or ~/trapeze-config.sh

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

# Load Trapeze credentials if available
if [[ -f ~/trapeze-config.sh ]]; then
    echo "Loading Trapeze credentials from ~/trapeze-config.sh"
    source ~/trapeze-config.sh
fi

# Get runboard from command line or use latest
RUNBOARD=${1:-""}

echo "========================================"
echo "Trapeze Data Extraction to JSON"
echo "========================================"
echo ""

if [[ -z "$RUNBOARD" ]]; then
    echo "Runboard: LATEST (auto-detect)"
else
    echo "Runboard: $RUNBOARD"
fi
echo "Output: data/trapeze-json/"
echo ""

# Check environment variables
if [[ -z "$TRAPEZE_URL" ]]; then
    echo "⚠️  Warning: TRAPEZE_URL not set"
    echo "   Set in ~/trapeze-config.sh or export TRAPEZE_URL=..."
fi

if [[ -z "$TRAPEZE_USER" ]] || [[ -z "$TRAPEZE_PASSWORD" ]]; then
    echo "⚠️  Warning: TRAPEZE_USER or TRAPEZE_PASSWORD not set"
    echo "   Set in ~/trapeze-config.sh or export TRAPEZE_USER=... TRAPEZE_PASSWORD=..."
fi

echo ""
echo "Starting extraction..."
echo ""

# Run Gradle task
if [[ -z "$RUNBOARD" ]]; then
    ./gradlew runTrapezeMigrationJSON -PoutputMode=json
else
    ./gradlew runTrapezeMigrationJSON -Prunboard="$RUNBOARD" -PoutputMode=json
fi

echo ""
echo "========================================"
echo "✅ Extraction Complete!"
echo "========================================"
echo ""
echo "JSON files created in: data/trapeze-json/"
ls -lh data/trapeze-json/*.json 2>/dev/null || echo "No JSON files found - check logs above"
echo ""
echo "Next steps:"
echo "  1. Disconnect from VPN"
echo "  2. Commit JSON files to git (if needed)"
echo "  3. Use data for offline analysis or GTFS generation"
echo ""
