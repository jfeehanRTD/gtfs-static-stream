# GTFS Static Stream - Quick Start Guide

## Complete End-to-End Workflow

### Option 1: Single Command (Automated)

```bash
# Prerequisites: VPN connected + Oracle credentials loaded
source ~/ties-oracle-config.sh

# Run complete pipeline: Oracle → PostgreSQL → GTFS → Validation
./run-full-pipeline.sh RTD

# Or for all agencies
./run-full-pipeline.sh ALL
```

### Option 2: Step-by-Step (Manual)

```bash
# ============================================
# STEP 1: Oracle TIES → PostgreSQL TIES
# ============================================

# Prerequisites: VPN + Oracle credentials
source ~/ties-oracle-config.sh

# Ensure PostgreSQL TIES is running
docker ps | grep ties-postgres

# Run migration (choose one)
./gradlew runTIESMigrationRTD     # RTD only (~2-5 min)
./gradlew runTIESMigrationCDOT    # CDOT only (~1-3 min)
./gradlew runTIESMigrationALL     # Both (~3-8 min)

# ============================================
# STEP 2: PostgreSQL TIES → GTFS Files
# ============================================

# Extract GTFS from PostgreSQL
./nextgen-extract.sh

# Or use Gradle directly
./gradlew runNextGenCorePipeline

# ============================================
# STEP 3: Validate GTFS Feed
# ============================================

# Validate generated GTFS
./validate-gtfs.sh output/gtfs/$(date +%Y-%m-%d)/gtfs.zip

# Compare with RTD published feed
./compare-with-rtd-published.sh
```

## What Gets Generated

**14 Tables Migrated (Step 1)**:
- 4 fare tables (fare_media, fare_products, fare_leg_rules, fare_transfer_rules)
- 1 areas table (81 fare zones)
- 9 core GTFS tables (stops, trips, patterns, service_types, etc.)

**16 GTFS Files Generated (Step 2)**:
- Core: agency.txt, routes.txt, trips.txt, stops.txt, stop_times.txt
- Calendars: calendar.txt, calendar_dates.txt
- Fares: fare_products.txt, fare_leg_rules.txt, fare_transfer_rules.txt, fare_media.txt
- Zones: areas.txt, stop_areas.txt
- Networks: networks.txt, route_networks.txt
- Metadata: feed_info.txt

**Final Output**: `output/gtfs/YYYY-MM-DD/gtfs.zip` (6.4 MB, 835K rows)

## Prerequisites

### 1. Oracle Connection (Step 1 only)
```bash
# Create Oracle config file (one-time setup)
cat > ~/ties-oracle-config.sh <<'EOF'
#!/bin/bash

# Oracle TIES Connection (via VPN)
export ORACLE_TIES_URL="jdbc:oracle:thin:@<hostname>:1521/<service>"
export ORACLE_TIES_USER="TIES"
export ORACLE_TIES_PASSWORD="<password>"

# PostgreSQL TIES Connection (local)
export POSTGRES_TIES_URL="jdbc:postgresql://localhost:5433/ties"
export POSTGRES_TIES_USER="ties"
export POSTGRES_TIES_PASSWORD="<password>"

echo "✓ Oracle TIES configured"
EOF

chmod 600 ~/ties-oracle-config.sh
```

### 2. PostgreSQL TIES Database
```bash
# Start PostgreSQL TIES container (if not running)
cd /Users/jamesfeehan/demo/rtd-gtfs-pipeline-refArch1
docker-compose up -d ties-postgres

# Or if using local docker-compose.yml
docker-compose up -d

# Verify running
docker ps | grep ties-postgres
```

### 3. VPN Connection (Step 1 only)
- Required: For Oracle TIES database access
- Not required: For Steps 2-3 (PostgreSQL is local)

## Quick Commands Reference

```bash
# Complete automated pipeline
./run-full-pipeline.sh RTD

# Just migration (Step 1)
./gradlew runTIESMigrationRTD

# Just extraction (Step 2)
./nextgen-extract.sh

# Just validation (Step 3)
./validate-gtfs.sh output/gtfs/$(date +%Y-%m-%d)/gtfs.zip

# Check PostgreSQL data
docker exec ties-postgres psql -U ties -d ties -c \
  "SELECT COUNT(*) FROM ties_gtfs_fare_products WHERE agency_id='RTD';"

# View migration logs
./gradlew runTIESMigrationRTD 2>&1 | tee migration.log
```

## Typical Timeline

| Step | Duration | Description |
|------|----------|-------------|
| 1. Migration | 2-5 min | Oracle → PostgreSQL (50K rows) |
| 2. Extraction | 5-10 sec | PostgreSQL → GTFS files |
| 3. Validation | 10-30 sec | GTFS feed validation |
| **Total** | **3-7 min** | Complete end-to-end |

## Output Locations

```
output/gtfs/YYYY-MM-DD/
├── agency.txt
├── routes.txt
├── trips.txt
├── stops.txt
├── stop_times.txt (largest: 811K rows)
├── calendar.txt
├── calendar_dates.txt
├── fare_products.txt
├── fare_leg_rules.txt
├── fare_transfer_rules.txt
├── fare_media.txt
├── areas.txt
├── stop_areas.txt
├── networks.txt
├── route_networks.txt
├── feed_info.txt
└── gtfs.zip (6.4 MB - ready for distribution)
```

## Troubleshooting

### Migration fails with "Connection refused"
**Problem**: VPN not connected or Oracle not accessible
```bash
# Solution: Connect VPN and verify Oracle connection
ping <oracle-hostname>
nc -zv <oracle-hostname> 1521
```

### Extraction fails with "ties-postgres not running"
**Problem**: PostgreSQL TIES container not started
```bash
# Solution: Start PostgreSQL
docker-compose up -d ties-postgres
docker ps | grep ties-postgres
```

### Validation shows errors
**Problem**: GTFS feed has data issues
```bash
# Solution: Review validation output and check source data
./validate-gtfs.sh output/gtfs/$(date +%Y-%m-%d)/gtfs.zip 2>&1 | less
```

### "No data extracted from Oracle"
**Problem**: Agency filter incorrect or no data in Oracle
```bash
# Solution: Verify Oracle has data
docker exec ties-postgres psql -U ties -d ties -c \
  "SELECT COUNT(*) FROM ties_gtfs_fare_products;"
```

## Documentation

For detailed information:
- **TIES_MIGRATION_GUIDE.md** - Complete migration workflow (17 pages)
- **ORACLE_VPN_SETUP.md** - Oracle connection setup guide
- **CLAUDE.md** - Project overview and all commands
- **README.md** - Full project documentation

## Next Steps After Generation

1. **Validate**: Run `./validate-gtfs.sh` (should show 0 errors)
2. **Compare**: Run `./compare-with-rtd-published.sh` to compare with RTD's published feed
3. **Review**: Check output files for correctness
4. **Deploy**: Upload to Google Transit Partner Dashboard or production server
5. **Monitor**: Set up automated daily/weekly runs if needed

## Automated Scheduling (Optional)

```bash
# Add to crontab for daily 2 AM execution
0 2 * * * cd /Users/jamesfeehan/projects/gtfs-static-stream && source ~/ties-oracle-config.sh && ./run-full-pipeline.sh RTD >> logs/pipeline.log 2>&1
```

## Help

```bash
# Show all pipeline tasks
./gradlew tasks --group gtfs-pipelines

# Get help for specific task
./gradlew help --task runTIESMigrationRTD

# Show script help
./run-full-pipeline.sh
```
