#!/bin/bash

set -e

# ============================================================================
# GTFS Static Stream - Export to JSON (One-Time Setup)
# ============================================================================
# Purpose: Export PostgreSQL GTFS data to JSON format for Flink processing
# Usage: ./database/export-to-json.sh
#
# This is a ONE-TIME operation to create JSON data sinks.
# After this, you can use pure Flink extraction (no PostgreSQL needed).
# ============================================================================

echo "=== GTFS Static Stream - Export to JSON ==="
echo ""

# Check if PostgreSQL is accessible
docker exec ties-postgres psql -U ties -d ties -c "\q" 2>/dev/null || {
    echo "❌ ERROR: Cannot connect to ties-postgres database"
    echo ""
    echo "This export requires access to the existing TIES PostgreSQL database."
    echo "Make sure ties-postgres container is running:"
    echo "  docker ps | grep ties-postgres"
    exit 1
}

echo "✅ Connected to ties-postgres"
echo ""

# Build application if needed
if [ ! -f "build/libs/gtfs-static-stream-1.0.0.jar" ]; then
    echo "Building application..."
    ./gradlew build -q
fi

# Set environment for ties-postgres connection
export POSTGRES_URL="jdbc:postgresql://localhost:5433/ties"
export POSTGRES_USER="ties"
export POSTGRES_PASSWORD="TiesPassword123"
export DATA_DIR="data/gtfs-json"

# Run export
java -cp build/libs/gtfs-static-stream-1.0.0.jar com.rtd.gtfs.flink.DataExporter

echo ""
echo "=== Export Complete ==="
echo ""
echo "JSON data files created in: data/gtfs-json/"
echo "Total size: $(du -sh data/gtfs-json | cut -f1)"
echo ""
echo "Next steps:"
echo "1. Review JSON files: ls -lh data/gtfs-json/"
echo "2. Run Flink extraction: ./flink-extract.sh"
echo "3. Commit JSON files to git (permanent data storage)"
