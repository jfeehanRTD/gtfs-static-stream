#!/bin/bash

# Migrate Trapeze data to PostgreSQL (requires VPN connection)
# This script extracts data from Oracle Trapeze and loads it into PostgreSQL
#
# Usage:
#   ./trapeze-migrate.sh                    # Use latest runboard
#   ./trapeze-migrate.sh Aug25              # Specify runboard
#
# Prerequisites:
#   - VPN connection to Trapeze database
#   - Trapeze credentials in environment or ~/trapeze-config.sh
#   - PostgreSQL Trapeze database running (docker-compose up -d)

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
echo "Trapeze Data Migration to PostgreSQL"
echo "========================================"
echo ""

if [[ -z "$RUNBOARD" ]]; then
    echo "Runboard: LATEST (auto-detect)"
else
    echo "Runboard: $RUNBOARD"
fi
echo "Source: Oracle Trapeze"
echo "Target: PostgreSQL (localhost:5434)"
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

# Check if PostgreSQL is running
echo "Checking PostgreSQL connection..."
if docker ps | grep -q trapeze-postgres; then
    echo "✓ PostgreSQL container is running"
else
    echo "⚠️  PostgreSQL container not running"
    echo "   Start it with: docker-compose up -d"
    read -p "Start PostgreSQL now? (y/N) " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        docker-compose up -d
        sleep 3
    else
        echo "Exiting. Start PostgreSQL and try again."
        exit 1
    fi
fi

echo ""
echo "Starting migration..."
echo ""

# Run Gradle task
if [[ -z "$RUNBOARD" ]]; then
    ./gradlew runTrapezeMigrationPostgres -PoutputMode=postgres
else
    ./gradlew runTrapezeMigrationPostgres -Prunboard="$RUNBOARD" -PoutputMode=postgres
fi

echo ""
echo "========================================"
echo "✅ Migration Complete!"
echo "========================================"
echo ""
echo "Data loaded into PostgreSQL at localhost:5434"
echo ""
echo "To query the data:"
echo "  docker exec -it trapeze-postgres psql -U trapeze -d trapeze"
echo ""
echo "Example queries:"
echo "  SELECT COUNT(*) FROM trapeze_active_stops;"
echo "  SELECT COUNT(*) FROM trapeze_trips;"
echo "  SELECT * FROM trapeze_signup_periods;"
echo ""
