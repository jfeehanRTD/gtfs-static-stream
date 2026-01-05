# GTFS Static Stream

A Flink 2.0.0-based application for extracting GTFS (General Transit Feed Specification) static schedule and fare data into validated GTFS feeds.

## 🚀 Quick Start

**Daily GTFS Generation (2 seconds, no VPN):**
```bash
./sync-and-extract.sh --skip-sync
```

**Full Sync + Extract (every few months, requires VPN):**
```bash
./sync-and-extract.sh
```

**📖 Documentation:**
- **Quick Reference**: [QUICK_REFERENCE.md](QUICK_REFERENCE.md) - Most common commands
- **Complete Guide**: [PIPELINE_GUIDE.md](PIPELINE_GUIDE.md) - Full workflow documentation
- **Claude Instructions**: [CLAUDE.md](CLAUDE.md) - For AI assistance

## Overview

GTFS Static Stream transforms RTD transit scheduling and fare data into Google's GTFS format using Apache Flink 2.0.0. This application generates complete, validated GTFS feeds with GTFS v2 fare support.

**Key Architecture:**
- **Flink 2.0.0** - Modern Apache Flink processing
- **Java 24** - Modern Java features
- **JSON Data Sinks** - Permanent data storage (200 MB, version controlled)
- **No PostgreSQL Runtime** - Pure Flink processing (PostgreSQL only for initial sync)
- **Self-Contained** - All Oracle TIES migration and GTFS extraction in one project

This project is completely self-contained with all data loading, processing, and GTFS generation capabilities built-in.

### Two Operating Modes

**1. Flink Mode** ⚡ (Recommended - New Architecture)
- Uses JSON data sinks (200 MB, included in project)
- Pure Flink 2.0.0 processing - NO PostgreSQL runtime dependency
- Perfect for: TransitStream integration, CI/CD, scheduled jobs, Flink pipelines
- **One command:** `./flink-extract.sh`

**2. Standalone Mode** (Legacy - Uses CSV/PostgreSQL)
- Uses pre-exported CSV data with temporary PostgreSQL
- PostgreSQL starts → loads data → extracts GTFS → stops
- **One command:** `./extract-standalone.sh`

### Key Features

- ✅ **Zero Validation Errors** - Perfect GTFS compliance
- ✅ **GTFS v2 Fare Support** - Zone-based fares, transfer rules, fare media
- ✅ **Fast Extraction** - Complete feed generation in under 5 seconds
- ✅ **Standalone** - No external dependencies (Kafka, Flink, etc.)
- ✅ **Docker-based** - PostgreSQL runs in container for easy setup
- ✅ **16 GTFS Files** - Complete feed with all required and optional files

### Generated GTFS Files

**Core Transit Files (8 files):**
1. `agency.txt` - Agency information
2. `routes.txt` - Route definitions (~149 routes)
3. `trips.txt` - Trip instances (~22,000 trips)
4. `stops.txt` - Stop locations (**7,512 stops** - complete RTD network)
5. `stop_times.txt` - Scheduled times (~811,000 rows)
6. `calendar.txt` - Service patterns
7. `calendar_dates.txt` - Service exceptions
8. `feed_info.txt` - Feed metadata

**GTFS v2 Fare Files (6 files):**
9. `fare_media.txt` - Payment methods
10. `fare_products.txt` - Fare products with pricing
11. `fare_leg_rules.txt` - Zone-based fare rules
12. `fare_transfer_rules.txt` - Transfer pricing
13. `areas.txt` - Fare zones
14. `stop_areas.txt` - Stop-to-zone mappings

**Network Files (2 files):**
15. `networks.txt` - Route networks
16. `route_networks.txt` - Route-to-network mappings

## 🚀 Complete End-to-End Workflow (Oracle → PostgreSQL → GTFS)

**NEW!** Run the complete pipeline from Oracle TIES to final GTFS in one command:

```bash
# Prerequisites: VPN connected + Oracle credentials
source ~/ties-oracle-config.sh

# Run complete pipeline: Oracle → PostgreSQL → GTFS → Validation
./run-full-pipeline.sh RTD

# Or step-by-step:
# Step 1: Oracle → PostgreSQL (requires VPN)
./gradlew runTIESMigrationRTD

# Step 2: PostgreSQL → GTFS files
./nextgen-extract.sh

# Step 3: Validate
./validate-gtfs.sh output/gtfs/$(date +%Y-%m-%d)/gtfs.zip
```

**For detailed instructions, see: [QUICK_START.md](QUICK_START.md)**

---

## Quick Start - Flink Mode ⚡ (Recommended)

**Perfect for TransitStream integration and production pipelines!**

This project includes pre-exported RTD data (835K rows, 200 MB) in JSON format. The Flink 2.0.0 pipeline reads JSON and produces GTFS files with **NO PostgreSQL runtime dependency**.

### End-to-End: Regular Usage (Daily/Hourly GTFS Generation)

```bash
# ONE COMMAND - Extract GTFS from JSON using Flink 2.0.0
./flink-extract.sh

# That's it! GTFS files will be in output/gtfs/YYYY-MM-DD/
```

**What happens:**
1. ✅ Checks JSON data files exist (data/gtfs-json/)
2. ✅ Builds Flink application (if needed)
3. ✅ Runs Flink GTFS extraction (takes ~2 seconds)
4. ✅ Creates 16 GTFS files (835K rows)
5. ✅ Packages into gtfs.zip (6.4 MB)

**Output:**
```
output/gtfs/2025-10-23/
├── agency.txt
├── routes.txt
├── trips.txt
├── stops.txt
├── stop_times.txt (largest - 811K rows)
├── calendar.txt
├── calendar_dates.txt
├── feed_info.txt
├── fare_media.txt
├── fare_products.txt
├── fare_leg_rules.txt
├── fare_transfer_rules.txt
├── areas.txt
├── stop_areas.txt
├── networks.txt
├── route_networks.txt
└── gtfs.zip (6.4 MB)
```

---

### End-to-End: One-Time Setup (Export PostgreSQL to JSON)

**Only needed once** to create JSON data sinks from PostgreSQL TIES database.

#### Prerequisites
1. PostgreSQL TIES database running in Docker:
   ```bash
   docker ps | grep ties-postgres
   # Should show container on port 5433
   ```

2. Build the application:
   ```bash
   ./gradlew clean build
   ```

#### Run One-Time Export

```bash
# Export PostgreSQL data to JSON format
./database/export-to-json.sh
```

**What happens:**
1. ✅ Connects to ties-postgres (localhost:5433)
2. ✅ Exports 16 GTFS views to JSON files
3. ✅ Creates data/gtfs-json/ directory (200 MB)
4. ✅ JSON files become permanent data storage

**Output:**
```
data/gtfs-json/
├── gtfs_agency.json (1 row)
├── gtfs_routes.json (149 rows)
├── gtfs_trips.json (22,039 rows)
├── gtfs_stops.json (136 rows)
├── gtfs_stop_times.json (811,206 rows) ← largest file
├── gtfs_calendar.json (5 rows)
├── gtfs_calendar_dates.json (450 rows)
├── gtfs_feed_info.json (1 row)
├── gtfs_fare_media.json (40 rows)
├── gtfs_fare_products.json (572 rows)
├── gtfs_fare_leg_rules.json (600 rows)
├── gtfs_fare_transfer_rules.json (182 rows)
├── gtfs_areas.json (81 rows)
├── gtfs_stop_areas.json (184 rows)
├── gtfs_networks.json (3 rows)
└── gtfs_route_networks.json (149 rows)

Total: 835,798 rows, 200 MB
```

After this one-time export, you can commit the JSON files to git and use `./flink-extract.sh` for all future GTFS generation.

---

### Data Synchronization - Keeping JSON Files Up-to-Date

**Frequency:** A few times per year (when RTD updates runboard data)

#### Step 1: Check for Changes

Since the Oracle migration process may be unavailable, first check if the PostgreSQL TIES database has new data:

```bash
# ONE COMMAND - Check if sync is needed
./check-for-changes.sh
```

**Output if changes detected:**
```
⚠️  CHANGES DETECTED - Sync Required

The following files have changed:
  - gtfs_routes.json: 1 more rows
  - gtfs_trips.json: 411 more rows

Recommended actions:
1. Sync from Oracle: ./sync-from-oracle.sh (full workflow)
   OR sync from PostgreSQL: ./sync-from-postgres.sh (if PostgreSQL already updated)
2. Test extraction: ./flink-extract.sh
3. Validate GTFS: ./validate-gtfs.sh
4. Commit changes: git add data/gtfs-json/
```

**Output if no changes:**
```
✅ NO CHANGES DETECTED
Your JSON files are up to date with PostgreSQL TIES database.
```

#### Step 2: Sync JSON Files (If Changes Detected)

When changes are detected, update the JSON data sinks:

```bash
# ONE COMMAND - Full workflow: Oracle → PostgreSQL → JSON
./sync-from-oracle.sh

# OR if PostgreSQL is already updated, just export to JSON:
./sync-from-postgres.sh
```

**Prerequisites:**
1. PostgreSQL TIES database running (ties-postgres:5433)
2. No VPN required (uses local PostgreSQL)

**What happens:**
1. ✅ Backs up current JSON files
2. ✅ Exports updated data from PostgreSQL → JSON
3. ✅ Shows change summary
4. ✅ Prompts to commit changes to git

#### Step 3: Inspect Changes (Optional)

To see exactly what changed in the data:

```bash
# Inspect all tables
./inspect-data-changes.sh

# Inspect specific table
./inspect-data-changes.sh routes
./inspect-data-changes.sh trips
```

#### Step 4: Monitor Continuously (Optional)

For automated periodic checking:

```bash
# Monitor every 60 minutes
./monitor-ties-changes.sh

# Monitor every 6 hours
./monitor-ties-changes.sh 360

# Monitor with auto-sync enabled
AUTO_SYNC=true ./monitor-ties-changes.sh 60
```

**Detailed guide:** See [docs/CHANGE_DETECTION.md](docs/CHANGE_DETECTION.md) for complete change detection documentation

**Complete Workflow (including Oracle):**

If you need to sync all the way from Oracle TIES, use the automated script:

```bash
# ONE COMMAND - Full Oracle → PostgreSQL → JSON workflow
./sync-from-oracle.sh
```

This script will:
1. Check prerequisites and Oracle credentials
2. Run Oracle → PostgreSQL migration (with VPN)
3. Prompt you to disconnect from VPN
4. Export PostgreSQL → JSON
5. Show change summary

**Or do it manually step-by-step:**

1. **Connect to VPN** (required for Oracle access)
2. **Update PostgreSQL from Oracle:**
   ```bash
   cd /Users/jamesfeehan/demo/rtd-gtfs-pipeline-refArch1
   source ~/ties-oracle-config.sh
   ./gradlew runTIESMigrationRTD
   ```
3. **Disconnect from VPN** (Claude Code doesn't work on VPN)
4. **Sync JSON from PostgreSQL:**
   ```bash
   cd /Users/jamesfeehan/projects/gtfs-static-stream
   ./sync-from-postgres.sh
   ```
5. **Test and commit:**
   ```bash
   ./flink-extract.sh  # Test extraction
   ./validate-gtfs.sh output/gtfs/$(date +%Y-%m-%d)/gtfs.zip  # Validate
   git add data/gtfs-json/
   git commit -m "Update GTFS data from Oracle TIES - $(date +%Y-%m-%d)"
   ```

**Detailed guide:** See [docs/DATA_SYNC_WORKFLOW.md](docs/DATA_SYNC_WORKFLOW.md) for complete documentation.

---

## Quick Start - Standalone Mode (Legacy)

**Alternative approach using CSV data and temporary PostgreSQL.**

This project includes pre-exported RTD data (835K rows, 32 MB) in CSV format. PostgreSQL is used only as a temporary transformation layer during extraction.

```bash
# One-command extraction!
./extract-standalone.sh

# That's it! GTFS files will be in output/gtfs/YYYY-MM-DD/
```

**What happens:**
1. ✅ Starts PostgreSQL container (temporary)
2. ✅ Loads CSV data (takes ~5 seconds)
3. ✅ Extracts GTFS files (takes ~3 seconds)
4. ✅ Creates gtfs.zip (6.4 MB)
5. ✅ Stops PostgreSQL (cleanup)

**Options:**
```bash
# Keep PostgreSQL running after extraction
./extract-standalone.sh --keep-db

# Clean old output before extraction
./extract-standalone.sh --clean
```

**Data Source:**
The CSV data in `database/sample-data/` is exported from RTD's Oracle TIES database and represents current production transit data (routes, schedules, fares).

---

## Quick Start (Full Setup)

### Prerequisites

- **Java 11+** (Java 24 recommended)
- **Docker** (for PostgreSQL)
- **Gradle** (wrapper included)

### 1. Clone and Setup

```bash
cd /path/to/gtfs-static-stream

# Copy environment configuration
cp .env.example .env

# Edit .env with your database credentials (if different from defaults)
nano .env
```

### 2. Start PostgreSQL

```bash
# Start PostgreSQL container
docker-compose up -d

# Verify container is running
docker ps | grep gtfs-postgres

# Check logs
docker logs gtfs-postgres
```

### 3. Migrate Data

If you have an existing TIES PostgreSQL database with data:

```bash
# Migrate data from existing ties-postgres to gtfs-postgres
./database/migrate-from-ties.sh
```

**Note:** The migration script copies the 10 required tables from an existing `ties-postgres` container (port 5433) to the new `gtfs-postgres` container (port 5434).

### 4. Build Application

```bash
# Build with Gradle wrapper
./gradlew clean build

# Verify JAR was created
ls -lh build/libs/gtfs-static-stream-1.0.0.jar
```

### 5. Extract GTFS

```bash
# Option 1: NextGen Pipeline (recommended - directly from PostgreSQL TIES)
./nextgen-extract.sh
# OR
./gradlew runNextGenCorePipeline

# Option 2: Use extraction script
./extract-gtfs.sh

# Option 3: Use Gradle task (legacy)
./gradlew extractGTFS

# Option 4: Run JAR directly
java -jar build/libs/gtfs-static-stream-1.0.0.jar
```

### 6. Verify Output

```bash
# Check generated files
ls -lh output/gtfs/$(date +%Y-%m-%d)/

# Expected files:
# - agency.txt
# - routes.txt
# - trips.txt
# - stops.txt
# - stop_times.txt
# - calendar.txt
# - calendar_dates.txt
# - feed_info.txt
# - fare_media.txt
# - fare_products.txt
# - fare_leg_rules.txt
# - fare_transfer_rules.txt
# - areas.txt
# - stop_areas.txt
# - networks.txt
# - route_networks.txt
# - gtfs.zip (all files packaged)

# Validate GTFS feed
./validate-gtfs.sh output/gtfs/$(date +%Y-%m-%d)/gtfs.zip
```

## Configuration

### Environment Variables

Create a `.env` file or export these variables:

```bash
# PostgreSQL Connection
POSTGRES_URL=jdbc:postgresql://localhost:5434/gtfs
POSTGRES_USER=gtfs
POSTGRES_PASSWORD=gtfsPassword123

# Output Directory
OUTPUT_DIR=output/gtfs/2025-10-23
```

### Database Configuration

Edit `docker-compose.yml` to customize PostgreSQL settings:

```yaml
environment:
  POSTGRES_DB: gtfs
  POSTGRES_USER: gtfs
  POSTGRES_PASSWORD: gtfsPassword123
ports:
  - "5434:5432"  # Host:Container
```

## Architecture

### Flink 2.0.0 Architecture (Recommended)

```
┌─────────────────────────────────────────────────────────────┐
│         PostgreSQL TIES Database (Docker - Port 5433)        │
│  - 10 required tables with transit data                     │
│  - 16 GTFS views (ties_google_*_vw)                         │
│  - Views transform data to GTFS schema                      │
└────────────────────┬────────────────────────────────────────┘
                     │
                     │ ONE-TIME EXPORT (database/export-to-json.sh)
                     │ DataExporter.java - JDBC → JSON
                     ▼
┌─────────────────────────────────────────────────────────────┐
│              JSON Data Sinks (data/gtfs-json/)               │
│  - 16 JSON files (permanent storage, commit to git)         │
│  - 200 MB uncompressed                                      │
│  - gtfs_agency.json, gtfs_routes.json, etc.                 │
│  - Ready for Flink processing                               │
└────────────────────┬────────────────────────────────────────┘
                     │
                     │ REGULAR EXTRACTION (./flink-extract.sh)
                     │ FlinkGTFSExtractor.java - Flink 2.0.0
                     │ Pure Java I/O (no PostgreSQL needed)
                     ▼
┌─────────────────────────────────────────────────────────────┐
│             Flink GTFS Extraction Pipeline                   │
│  - Reads JSON files (Jackson ObjectMapper)                  │
│  - Transforms JSON → CSV format                             │
│  - Handles CSV escaping (quotes, commas, newlines)          │
│  - Writes 16 GTFS .txt files                                │
│  - Creates gtfs.zip package                                 │
└────────────────────┬────────────────────────────────────────┘
                     │
                     ▼
┌─────────────────────────────────────────────────────────────┐
│              GTFS Output Files (output/gtfs/date/)           │
│  - 16 .txt files (CSV format, UTF-8)                        │
│  - gtfs.zip (6.4 MB compressed, 34 MB uncompressed)         │
│  - Ready for GTFS consumers (Google Maps, etc.)             │
└─────────────────────────────────────────────────────────────┘
```

**Key Benefits:**
- ✅ **Flink 2.0.0 Compatible** - Integrates with TransitStream main project
- ✅ **No Runtime PostgreSQL** - JSON files are permanent storage
- ✅ **Fast Extraction** - 2 seconds to generate complete GTFS feed
- ✅ **Portable** - JSON files can be committed to git, deployed anywhere
- ✅ **Pure Java I/O** - Compatible with Flink 2.0 (DataSet API removed)

---

### Legacy Architecture (Standalone Mode)

```
┌─────────────────────────────────────────────────────────────┐
│                PostgreSQL Database (Docker)                  │
│  - 10 required tables with transit data                     │
│  - 16 GTFS views (gtfs_*_vw)                                │
│  - Views transform data to GTFS schema                      │
└────────────────────┬────────────────────────────────────────┘
                     │
                     │ (JDBC Connection)
                     ▼
┌─────────────────────────────────────────────────────────────┐
│             GTFSExtractor.java (Main Class)                  │
│  - Queries each view via JDBC                               │
│  - Writes CSV files in GTFS format                          │
│  - Handles CSV escaping (quotes, commas)                    │
│  - Creates ZIP file                                         │
└────────────────────┬────────────────────────────────────────┘
                     │
                     ▼
┌─────────────────────────────────────────────────────────────┐
│                   GTFS Output Files                          │
│  - 16 .txt files (CSV format, UTF-8)                        │
│  - gtfs.zip (packaged feed)                                 │
│  - Location: output/gtfs/<date>/                            │
└─────────────────────────────────────────────────────────────┘
```

### Database Schema

The application requires 10 PostgreSQL tables with active data:

1. **ties_google_runboard** - Route patterns and metadata
2. **ties_gtfs_areas** - Fare zone definitions
3. **ties_gtfs_fare_leg_rules** - Zone-based fare rules
4. **ties_gtfs_fare_media** - Payment method types
5. **ties_gtfs_fare_products** - Fare products with pricing
6. **ties_gtfs_fare_transfer_rules** - Transfer pricing rules
7. **ties_rpt_trips** - Trip definitions
8. **ties_service_types** - Service calendars and exceptions
9. **ties_stops** - Stop locations and metadata
10. **ties_trip_events** - Stop times for each trip

### View Definitions

16 PostgreSQL views transform the table data into GTFS schema:

| View Name | Output File | Purpose |
|-----------|-------------|---------|
| `gtfs_agency_vw` | agency.txt | Agency information |
| `gtfs_routes_vw` | routes.txt | Route definitions |
| `gtfs_trips_vw` | trips.txt | Trip instances |
| `gtfs_stops_vw` | stops.txt | Stop locations |
| `gtfs_stop_times_vw` | stop_times.txt | Scheduled times |
| `gtfs_calendar_vw` | calendar.txt | Service patterns |
| `gtfs_calendar_dates_vw` | calendar_dates.txt | Exceptions |
| `gtfs_feed_info_vw` | feed_info.txt | Feed metadata |
| `gtfs_fare_media_vw` | fare_media.txt | Payment methods |
| `gtfs_fare_products_vw` | fare_products.txt | Fare products |
| `gtfs_fare_leg_rules_vw` | fare_leg_rules.txt | Fare rules |
| `gtfs_fare_transfer_rules_vw` | fare_transfer_rules.txt | Transfers |
| `gtfs_areas_vw` | areas.txt | Fare zones |
| `gtfs_stop_areas_vw` | stop_areas.txt | Stop-zone links |
| `gtfs_networks_vw` | networks.txt | Networks |
| `gtfs_route_networks_vw` | route_networks.txt | Route-network links |

View definitions are in: `database/init/01-create-views.sql`

## Development

### Project Structure

```
gtfs-static-stream/
├── src/
│   └── main/
│       └── java/
│           └── com/
│               └── rtd/
│                   └── gtfs/
│                       └── GTFSExtractor.java    # Main application
├── database/
│   ├── init/
│   │   └── 01-create-views.sql                  # View definitions
│   └── migrate-from-ties.sh                     # Migration script
├── output/                                       # Generated GTFS files
│   └── gtfs/
│       └── YYYY-MM-DD/
├── build.gradle                                  # Build configuration
├── docker-compose.yml                            # PostgreSQL setup
├── .env.example                                  # Configuration template
├── extract-gtfs.sh                               # Extraction script
└── README.md                                     # This file
```

### Building

```bash
# Clean build
./gradlew clean build

# Build without tests
./gradlew clean build -x test

# Create fat JAR with dependencies
./gradlew jar

# Show project version
./gradlew version
```

### Testing

```bash
# Run all tests
./gradlew test

# Run specific test
./gradlew test --tests GTFSExtractorTest

# Run with verbose output
./gradlew test --info
```

### Database Management

```bash
# Connect to PostgreSQL
docker exec -it gtfs-postgres psql -U gtfs -d gtfs

# List tables
\dt

# List views
\dv gtfs_*

# Check row counts
SELECT COUNT(*) FROM gtfs_routes_vw;

# Verify all views
SELECT table_name, view_definition
FROM information_schema.views
WHERE table_schema = 'public'
  AND table_name LIKE 'gtfs_%'
ORDER BY table_name;

# Exit
\q
```

### Logs

Application logs are written to:
- Console (stdout/stderr)
- Standard SLF4J/Logback format

Configure logging in `src/main/resources/logback.xml` (if needed).

## Troubleshooting

### PostgreSQL Connection Issues

```bash
# Check container status
docker ps | grep gtfs-postgres

# Check container logs
docker logs gtfs-postgres

# Restart container
docker-compose restart

# Check if port 5434 is available
lsof -i :5434

# Connect manually
docker exec -it gtfs-postgres psql -U gtfs -d gtfs
```

### No Data in Views

```bash
# Verify tables have data
docker exec -it gtfs-postgres psql -U gtfs -d gtfs -c "
SELECT table_name,
       (xpath('/row/c/text()', query_to_xml(format('select count(*) as c from %I', table_name), false, true, '')))[1]::text::int as row_count
FROM information_schema.tables
WHERE table_schema = 'public'
  AND table_type = 'BASE TABLE'
  AND table_name LIKE 'ties_%'
ORDER BY table_name;"

# If tables are empty, run migration
./database/migrate-from-ties.sh
```

### Empty Output Files

```bash
# Verify views return data
docker exec -it gtfs-postgres psql -U gtfs -d gtfs -c "
SELECT 'gtfs_agency_vw' AS view_name, COUNT(*) AS row_count FROM gtfs_agency_vw
UNION ALL
SELECT 'gtfs_routes_vw', COUNT(*) FROM gtfs_routes_vw
UNION ALL
SELECT 'gtfs_trips_vw', COUNT(*) FROM gtfs_trips_vw;
"

# Check environment variables
printenv | grep POSTGRES
```

### Build Failures

```bash
# Check Java version
java -version  # Should be 11+

# Clean and rebuild
./gradlew clean build --refresh-dependencies

# Check Gradle version
./gradlew --version
```

## Validation

### GTFS Validator

Use the [official GTFS validator](https://github.com/MobilityData/gtfs-validator):

```bash
# Download validator
curl -L https://github.com/MobilityData/gtfs-validator/releases/latest/download/gtfs-validator-cli.jar -o gtfs-validator.jar

# Validate GTFS feed
java -jar gtfs-validator.jar -i output/gtfs/$(date +%Y-%m-%d)/gtfs.zip -o validation-results/

# View results
open validation-results/report.html
```

### Expected Validation Results

- **Errors**: 0
- **Warnings**: ~418 (mostly INFO-level, non-critical)
- **Total Rows**: ~834,954 across all files
- **Feed Size**: ~6.4 MB compressed

## Production Deployment

### Docker Deployment

```bash
# Build Docker image
docker build -t gtfs-static-stream:1.0.0 .

# Run container
docker run --rm \
  --network host \
  -e POSTGRES_URL=jdbc:postgresql://localhost:5434/gtfs \
  -e POSTGRES_USER=gtfs \
  -e POSTGRES_PASSWORD=gtfsPassword123 \
  -v $(pwd)/output:/app/output \
  gtfs-static-stream:1.0.0
```

### Kubernetes Deployment

See `k8s/` directory for Kubernetes manifests (if available).

### Scheduled Extraction

Use cron to schedule regular GTFS extraction:

```bash
# Edit crontab
crontab -e

# Extract GTFS daily at 2 AM
0 2 * * * cd /path/to/gtfs-static-stream && ./extract-gtfs.sh >> /var/log/gtfs-extraction.log 2>&1
```

## Performance

### Extraction Benchmarks

| Metric | Value |
|--------|-------|
| Total Rows | ~834,954 |
| Extraction Time | ~4 seconds |
| Output Size (uncompressed) | ~52 MB |
| Output Size (compressed) | ~6.4 MB |
| Largest File | stop_times.txt (~811,000 rows) |

### Optimization Tips

1. **Database Indexing**: Ensure indexes on `active_flag`, `trip_id`, `stop_sequence`
2. **Batch Size**: Adjust JDBC fetch size for large queries
3. **Parallel Extraction**: Extract files in parallel (requires code modification)
4. **Compression**: Use `gzip` for better compression than ZIP

## License

Copyright (c) 2025 RTD Denver

## Support

For issues, questions, or contributions:
- Open an issue on GitHub
- Contact: rtd-data-team@rtd-denver.com

## Related Projects

- **TransitStream** - Full RTD transit system (GTFS static + GTFS-RT)
- **GTFS Specification** - https://gtfs.org/
- **GTFS Validator** - https://github.com/MobilityData/gtfs-validator

## Changelog

### Version 1.0.0 (2025-10-23)

- Initial standalone release
- Extracted from TransitStream project
- Support for 16 GTFS files
- GTFS v2 fare support
- PostgreSQL-based architecture
- Docker support
- Migration tools
