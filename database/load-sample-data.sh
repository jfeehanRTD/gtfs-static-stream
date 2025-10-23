#!/bin/bash

set -e

# ============================================================================
# GTFS Static Stream - Data Loader Script
# ============================================================================
# Purpose: Load CSV data into PostgreSQL database
# Usage: ./database/load-sample-data.sh
#
# This script simply calls the Java CSVDataLoader class
# ============================================================================

echo "=== GTFS Static Stream - Data Loader ==="
echo ""

# Check if CSV files exist
if [ ! -d "database/sample-data" ] || [ -z "$(ls -A database/sample-data/*.csv 2>/dev/null)" ]; then
    echo "❌ ERROR: No CSV files found in database/sample-data"
    echo ""
    echo "Run the export script first:"
    echo "  ./database/export-from-ties.sh"
    exit 1
fi

# Check if database is running
docker exec gtfs-postgres psql -U gtfs -d gtfs -c "\q" 2>/dev/null || {
    echo "❌ ERROR: Cannot connect to database"
    echo ""
    echo "Start the database first:"
    echo "  docker-compose up -d"
    exit 1
}

# Check if JAR exists
if [ ! -f "build/libs/gtfs-static-stream-1.0.0.jar" ]; then
    echo "Building application..."
    ./gradlew build -q
fi

# Run Java loader
java -cp build/libs/gtfs-static-stream-1.0.0.jar com.rtd.gtfs.CSVDataLoader
