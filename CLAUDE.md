# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

GTFS Static Stream is a **completely self-contained** Flink 2.0.0-based application that extracts RTD transit data into validated GTFS (General Transit Feed Specification) feeds. The project has two operating modes:

1. **Flink Mode (Recommended)**: Pure Flink 2.0.0 processing using JSON data sinks, no PostgreSQL runtime dependency
2. **Standalone Mode (Legacy)**: Uses CSV data with temporary PostgreSQL for extraction

**Note:** This project is fully independent and does NOT require `/Users/jamesfeehan/demo/rtd-gtfs-pipeline-refArch1`. It has its own complete Oracle → PostgreSQL → JSON → GTFS pipeline.

## Common Commands

### Building and Testing
```bash
# Build the application
./gradlew clean build

# Build without tests
./gradlew clean build -x test

# Run tests
./gradlew test
```

### NextGen Pipeline (PostgreSQL Direct Extraction)
```bash
# ONE COMMAND - Extract GTFS from PostgreSQL TIES (easy wrapper)
./nextgen-extract.sh

# Or use Gradle directly
./gradlew runNextGenCorePipeline

# With custom PostgreSQL connection
POSTGRES_TIES_URL="jdbc:postgresql://localhost:5433/ties" \
POSTGRES_TIES_USER="ties" \
POSTGRES_TIES_PASSWORD="password" \
./gradlew runNextGenCorePipeline
```

### Flink Mode (Recommended)
```bash
# Extract GTFS from JSON using Flink 2.0.0 (regular usage)
./flink-extract.sh

# One-time setup: Export PostgreSQL data to JSON
./database/export-to-json.sh

# Gradle task for Flink extraction
./gradlew flinkExtract

# Gradle task for JSON export
./gradlew exportToJSON
```

### Standalone Mode (Legacy)
```bash
# One-command extraction with temporary PostgreSQL
./extract-standalone.sh

# Options
./extract-standalone.sh --keep-db    # Keep PostgreSQL running after extraction
./extract-standalone.sh --clean      # Clean old output before extraction

# Gradle tasks
./gradlew loadData       # Load CSV data into PostgreSQL
./gradlew extractGTFS    # Extract GTFS from PostgreSQL
```

### Oracle TIES to PostgreSQL Migration
```bash
# Migrate all data from Oracle TIES to PostgreSQL TIES (RTD + CDOT)
./gradlew runTIESMigrationALL

# Migrate RTD data only
./gradlew runTIESMigrationRTD

# Migrate CDOT/Bustang data only
./gradlew runTIESMigrationCDOT

# With custom agency parameter
./gradlew runTIESMigration -Pagency=RTD

# Prerequisites: VPN connection + Oracle credentials
source ~/ties-oracle-config.sh
./gradlew runTIESMigrationRTD

# Migration details: See TIES_MIGRATION_GUIDE.md and ORACLE_VPN_SETUP.md
```

### Trapeze Data Extraction (Source System for TIES)
```bash
# Extract Trapeze data to JSON (VPN required, one-time)
./trapeze-extract.sh Aug25

# Migrate Trapeze data to PostgreSQL (VPN required)
./trapeze-migrate.sh Aug25

# Gradle tasks
./gradlew runTrapezeMigration -Prunboard=Aug25 -PoutputMode=json      # JSON only
./gradlew runTrapezeMigration -Prunboard=Aug25 -PoutputMode=postgres  # PostgreSQL only
./gradlew runTrapezeMigration -Prunboard=Aug25 -PoutputMode=both      # Both outputs

# Prerequisites: VPN connection + Trapeze credentials
source ~/trapeze-config.sh
./trapeze-extract.sh Aug25

# Details: See TRAPEZE_PIPELINE.md
```

### Data Synchronization
```bash
# Check if JSON data needs updating
./check-for-changes.sh

# Full workflow: Oracle → PostgreSQL → JSON (requires VPN initially)
./sync-from-oracle.sh

# PostgreSQL → JSON only (no VPN required, PostgreSQL must be already updated)
./sync-from-postgres.sh

# Inspect specific data changes
./inspect-data-changes.sh routes
./inspect-data-changes.sh trips

# Monitor for changes continuously
./monitor-ties-changes.sh 60              # Check every 60 minutes
AUTO_SYNC=true ./monitor-ties-changes.sh  # Auto-sync when changes detected
```

### Validation
```bash
# Validate generated GTFS feed
./validate-gtfs.sh output/gtfs/$(date +%Y-%m-%d)/gtfs.zip

# Compare with RTD published GTFS
./compare-with-rtd-published.sh

# Show historical data changes
./show-historical-changes.sh
```

### Database Management
```bash
# Start PostgreSQL (for standalone mode or data export)
docker-compose up -d

# Stop PostgreSQL
docker-compose down

# Connect to PostgreSQL
docker exec -it gtfs-postgres psql -U gtfs -d gtfs

# Check TIES database (source data)
docker exec ties-postgres psql -U ties -d ties -c "SELECT COUNT(*) FROM ties_google_routes_vw"
```

## Architecture

### Data Flow (Flink Mode) - Self-Contained Pipeline
```
Oracle TIES (VPN required, RTD remote server)
  ↓ ONE-TIME MIGRATION (local code: TIESDataMigrationPipeline.java)
PostgreSQL TIES (local: ties-postgres:5433)
  ↓ ONE-TIME EXPORT (local code: DataExporter.java)
JSON Data Sinks (local: data/gtfs-json/, 200MB, 835K rows)
  ↓ REGULAR EXTRACTION (local code: FlinkGTFSExtractor.java)
GTFS Output (local: output/gtfs/*, 16 .txt files + gtfs.zip, 6.4MB)
```

**All code runs locally in this project** - only the Oracle database is remote (requires VPN).

### Key Components

**Main Classes:**
- `FlinkGTFSExtractor.java` - Flink-based GTFS extraction (reads JSON, writes GTFS CSV)
- `DataExporter.java` - One-time PostgreSQL to JSON exporter
- `GTFSExtractor.java` - Legacy JDBC-based extractor (standalone mode)
- `CSVDataLoader.java` - CSV data loader for standalone mode
- `TIESDataMigrationPipeline.java` - Oracle TIES to PostgreSQL migration (14 tables)
- `ties/OracleTIESSourceConnector.java` - Oracle TIES data extraction connector
- `ties/PostgreSQLTIESSinkConnector.java` - PostgreSQL data loading connector
- `TrapezeDataMigrationPipeline.java` - Oracle Trapeze to PostgreSQL/JSON migration (9 tables)
- `trapeze/TrapezeSourceConnector.java` - Oracle Trapeze data extraction connector (includes improved active stops query)
- `trapeze/TrapezeSinkConnector.java` - PostgreSQL and JSON data output connector

**Data Storage:**
- `data/gtfs-json/` - TIES JSON data sinks (16 files, 200MB, committed to git)
- `data/trapeze-json/` - Trapeze JSON data sinks (9 files, ~21MB, optional)
- `database/sample-data/` - CSV data for standalone mode (32MB)
- `database/init/01-create-views.sql` - PostgreSQL view definitions for GTFS schema transformation

**Output:**
- `output/gtfs/YYYY-MM-DD/` - Generated GTFS files (16 .txt files + gtfs.zip)

### GTFS Files Generated (16 files)
1. Core: agency.txt, routes.txt, trips.txt, stops.txt, stop_times.txt, calendar.txt, calendar_dates.txt, feed_info.txt
2. GTFS v2 Fares: fare_media.txt, fare_products.txt, fare_leg_rules.txt, fare_transfer_rules.txt, areas.txt, stop_areas.txt
3. Networks: networks.txt, route_networks.txt

## Important Patterns

### Two-Stage Architecture
The Flink mode uses a two-stage approach to avoid PostgreSQL runtime dependency:
1. **One-time export**: PostgreSQL TIES views → JSON files (DataExporter.java)
2. **Regular extraction**: JSON files → GTFS CSV files (FlinkGTFSExtractor.java)

JSON files are permanent storage, committed to git, and serve as the data source for Flink processing.

### Data Synchronization Workflow
RTD updates runboard data a few times per year. Two sync options:

**Option 1: Automated (Recommended)**
```bash
./sync-from-oracle.sh  # Handles full Oracle → PostgreSQL → JSON workflow
```

**Option 2: Manual Steps**
1. **On VPN**: Update PostgreSQL TIES from Oracle using main TransitStream project
2. **Off VPN**: Run `./sync-from-postgres.sh` to export PostgreSQL → JSON
3. Test with `./flink-extract.sh`
4. Validate with `./validate-gtfs.sh`
5. Commit updated JSON files to git

**Script Naming:**
- `sync-from-oracle.sh` - Full workflow including Oracle migration (requires VPN initially)
- `sync-from-postgres.sh` - PostgreSQL to JSON export only (no VPN required)

See `docs/DATA_SYNC_WORKFLOW.md` for complete details.

### PostgreSQL Views Transform Schema
The database has 10 source tables (ties_*) and 16 views (ties_google_*_vw) that transform RTD's internal schema to GTFS schema. View definitions are in `database/init/01-create-views.sql`.

### CSV Escaping
Both extractors handle CSV escaping for GTFS compliance:
- Quote values containing commas, quotes, or newlines
- Escape internal quotes by doubling them
- Use UTF-8 encoding

## Environment Configuration

### Flink Mode
```bash
DATA_DIR=data/gtfs-json      # JSON data source directory
OUTPUT_DIR=output/gtfs/date  # GTFS output directory
```

### Standalone Mode
```bash
POSTGRES_URL=jdbc:postgresql://localhost:5434/gtfs
POSTGRES_USER=gtfs
POSTGRES_PASSWORD=gtfsPassword123
OUTPUT_DIR=output/gtfs/date
```

### Data Export (One-time)
```bash
POSTGRES_URL=jdbc:postgresql://localhost:5433/ties  # Source TIES database
POSTGRES_USER=ties
POSTGRES_PASSWORD=TiesPassword123
DATA_DIR=data/gtfs-json                             # Output JSON directory
```

## Dependencies and Versions

- **Java**: 24 (sourceCompatibility/targetCompatibility)
- **Flink**: 2.0.0 (matches TransitStream main project)
- **PostgreSQL JDBC**: 42.7.1 (for one-time export only)
- **Jackson**: 2.15.2 (JSON processing)
- **Gradle**: Wrapper included

## Relationship to TransitStream

This project is **fully independent and self-contained**. It does NOT require the TransitStream project at `/Users/jamesfeehan/demo/rtd-gtfs-pipeline-refArch1`.

However, they share compatibility for potential integration:

- **Flink Version Compatibility**: Both use Flink 2.0.0
- **Data Source**: Can share PostgreSQL TIES database (ties-postgres:5433)
- **Architecture Alignment**: Uses same JSON data sink pattern
- **Deployment**: Could optionally be deployed as part of TransitStream Flink job cluster

**This project has its own complete pipeline:**
```
Oracle TIES (VPN)
  → PostgreSQL TIES (local Oracle migration code)
  → JSON Data Sinks (local export code)
  → GTFS Files (local Flink extraction)
```

## File Organization

- `src/main/java/com/rtd/gtfs/` - Java source code
  - `flink/` - Flink-specific classes (FlinkGTFSExtractor, DataExporter)
  - `GTFSExtractor.java` - Legacy JDBC extractor
  - `CSVDataLoader.java` - CSV data loader
- `data/gtfs-json/` - JSON data sinks (200MB, committed to git)
- `database/` - Database scripts and sample data
  - `init/01-create-views.sql` - GTFS view definitions
  - `sample-data/` - CSV data for standalone mode
- `output/gtfs/` - Generated GTFS files (gitignored)
- `docs/` - Documentation
  - `DATA_SYNC_WORKFLOW.md` - Complete sync workflow
  - `CHANGE_DETECTION.md` - Change detection documentation

## Performance Characteristics

- **Flink Extraction**: ~2 seconds for 835K rows
- **PostgreSQL Export**: ~10 seconds to export 200MB JSON
- **Total Data**: 835,798 rows across 16 GTFS files
- **Largest File**: stop_times.txt (~811K rows)
- **Output Size**: 6.4MB compressed (gtfs.zip), 34MB uncompressed
- **Validation**: 0 errors, ~418 warnings (INFO-level, non-critical)

## VPN Requirements

**Oracle TIES Access**: Requires VPN connection to access Oracle database
**PostgreSQL TIES Access**: No VPN required (localhost:5433)
**Claude Code**: Does not work when VPN is connected

**Workflow**: Connect VPN → run Oracle migration → disconnect VPN → run JSON sync → work with Claude Code
