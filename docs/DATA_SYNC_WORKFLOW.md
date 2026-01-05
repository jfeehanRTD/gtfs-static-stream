# GTFS Data Synchronization Workflow

## Overview

This document describes how to keep the Flink JSON data sinks synchronized with changes in RTD's Oracle TIES database.

**Frequency:** A few times per year (when RTD updates runboard data, schedules, or routes)

**Architecture:**
```
Oracle TIES (VPN required)
    ↓
PostgreSQL TIES (ties-postgres:5433)
    ↓
JSON Data Sinks (data/gtfs-json/)
    ↓
Flink GTFS Extraction (./flink-extract.sh)
```

---

## When to Sync

Run the sync workflow when RTD makes changes to:

1. **Route definitions** - New routes, route changes, or route deactivations
2. **Stop locations** - New stops, stop moves, or stop closures
3. **Trip schedules** - Service changes, schedule updates
4. **Fare rules** - Fare structure changes, new fare products
5. **Service calendars** - Holiday schedules, service pattern changes

**Typical triggers:**
- Seasonal schedule changes (2-4 times/year)
- Major service updates
- Fare structure changes
- New route launches

---

## Complete Sync Workflow

### Quick Start - Automated Workflow

Use the automated script that handles the entire process:

```bash
# ONE COMMAND - Full Oracle → PostgreSQL → JSON workflow
./sync-from-oracle.sh
```

This script will:
1. Check prerequisites and Oracle credentials
2. Run Oracle → PostgreSQL migration (requires VPN)
3. Prompt you to disconnect from VPN
4. Export PostgreSQL → JSON
5. Show change summary

Then proceed to Step 4 (Test Flink Extraction) below.

---

### Manual Workflow - Step by Step

If you prefer manual control over each step:

### Step 1: Update PostgreSQL from Oracle (VPN Required)

**IMPORTANT:** You must be connected to VPN to access Oracle TIES database.

```bash
# 1. Connect to VPN first
# 2. Navigate to TransitStream project
cd /Users/jamesfeehan/demo/rtd-gtfs-pipeline-refArch1

# 3. Ensure ties-postgres is running
docker-compose up -d ties-postgres

# 4. Load Oracle credentials
source ~/ties-oracle-config.sh

# 5. Run TIES migration from Oracle to PostgreSQL
./gradlew runTIESMigrationRTD
```

**Expected output:**
```
Migrating TIES data from Oracle to PostgreSQL...
✅ ties_google_runboard: 22,039 rows
✅ ties_gtfs_areas: 81 rows
✅ ties_gtfs_fare_leg_rules: 600 rows
✅ ties_gtfs_fare_media: 40 rows
✅ ties_gtfs_fare_products: 572 rows
✅ ties_gtfs_fare_transfer_rules: 182 rows
✅ ties_rpt_trips: 22,039 rows
✅ ties_service_types: 455 rows
✅ ties_stops: 136 rows
✅ ties_trip_events: 811,206 rows
```

### Step 2: Disconnect from VPN

**IMPORTANT:** Claude Code does not work when VPN is connected. Disconnect before proceeding.

```bash
# Disconnect from VPN
# (Use your VPN client to disconnect)
```

### Step 3: Sync JSON Data from PostgreSQL

```bash
# Navigate to gtfs-static-stream project
cd /Users/jamesfeehan/projects/gtfs-static-stream

# Run PostgreSQL → JSON export
./sync-from-postgres.sh
```

**What happens:**
1. ✅ Verifies ties-postgres is accessible
2. ✅ Backs up current JSON files
3. ✅ Builds application (if needed)
4. ✅ Exports all 16 GTFS views to JSON format
5. ✅ Shows data change summary

**Expected output:**
```
╔══════════════════════════════════════════════════════════════╗
║  GTFS Static Stream - Sync from Oracle TIES                 ║
╚══════════════════════════════════════════════════════════════╝

[1/5] Verifying prerequisites...
✅ ties-postgres is running and accessible
✅ Found data in TIES database (149 routes)

[2/5] Backing up current JSON files...
✅ Backup created: data/gtfs-json-backup-20251023-114500

[3/5] Ensuring application is built...
✅ Application already built

[4/5] Exporting GTFS data to JSON...

Processing ties_google_agency_vw...
  ✅ Exported 1 rows to gtfs_agency.json

Processing ties_google_routes_vw...
  ✅ Exported 149 rows to gtfs_routes.json

Processing ties_google_trips_vw...
  ✅ Exported 22,039 rows to gtfs_trips.json

Processing ties_google_stops_vw...
  ✅ Exported 136 rows to gtfs_stops.json

Processing ties_google_stop_times_vw...
  ✅ Exported 811,206 rows to gtfs_stop_times.json
  ...

Total rows exported: 835,798
Output directory: data/gtfs-json
Total size: 200M

[5/5] Analyzing changes...

📝 JSON files have changed:

 M data/gtfs-json/gtfs_routes.json
 M data/gtfs-json/gtfs_trips.json
 M data/gtfs-json/gtfs_stop_times.json

Next steps:
1. Review changes
2. Test Flink extraction
3. Validate GTFS
4. Commit to git
```

### Step 4: Test Flink Extraction

Verify that the updated JSON data produces valid GTFS files:

```bash
# Run Flink extraction
./flink-extract.sh

# Expected output
╔══════════════════════════════════════════════════════════════╗
║  GTFS Static Stream - Flink Extraction                      ║
╚══════════════════════════════════════════════════════════════╝

[1/3] Checking JSON data files...
✅ Found 16 JSON files (200M)

[2/3] Building Flink application...
✅ JAR already built

[3/3] Running Flink GTFS extraction...
✅ Successfully created: output/gtfs/2025-10-23/gtfs.zip
```

### Step 5: Validate Generated GTFS

```bash
# Validate with official GTFS validator
./validate-gtfs.sh output/gtfs/$(date +%Y-%m-%d)/gtfs.zip

# Expected: 0 errors
```

### Step 6: Review Changes

```bash
# Show file-level changes
git status --short data/gtfs-json/

# Review specific file changes
git diff data/gtfs-json/gtfs_routes.json | head -50
git diff data/gtfs-json/gtfs_trips.json | head -50
git diff data/gtfs-json/gtfs_stop_times.json | head -50

# Compare row counts
echo "Before:"
cat data/gtfs-json-backup-*/gtfs_routes.json | jq 'length'
echo "After:"
cat data/gtfs-json/gtfs_routes.json | jq 'length'
```

### Step 7: Commit Updated JSON Files

```bash
# Add changed JSON files
git add data/gtfs-json/

# Create descriptive commit message
git commit -m "Update GTFS data from Oracle TIES - $(date +%Y-%m-%d)

- Updated route definitions
- Updated trip schedules
- Updated stop times
- Source: Oracle TIES database
- Exported via ties-postgres:5433
"

# Review commit
git show --stat

# Push to remote (optional)
git push origin main
```

### Step 8: Deploy to Production (if applicable)

```bash
# If you have a production deployment, update the JSON files there
# Example: Copy to production server
scp -r data/gtfs-json/ user@production-server:/path/to/gtfs-static-stream/data/

# Or: Deploy via CI/CD pipeline (git push triggers deployment)
```

---

## Quick Reference

### Full Sync Command Sequence

**Option 1: Automated (Recommended)**
```bash
# ONE COMMAND - handles VPN prompts and full workflow
cd /Users/jamesfeehan/projects/gtfs-static-stream
./sync-from-oracle.sh

# Then test and commit
./flink-extract.sh
./validate-gtfs.sh output/gtfs/$(date +%Y-%m-%d)/gtfs.zip
git add data/gtfs-json/
git commit -m "Update GTFS data from Oracle TIES - $(date +%Y-%m-%d)"
git push origin main
```

**Option 2: Manual Steps**

**On VPN (Oracle access required):**
```bash
# 1. Connect to VPN
# 2. Update PostgreSQL from Oracle
cd /Users/jamesfeehan/demo/rtd-gtfs-pipeline-refArch1
source ~/ties-oracle-config.sh
./gradlew runTIESMigrationRTD
```

**Off VPN (Claude Code works):**
```bash
# 3. Disconnect from VPN
# 4. Sync JSON from PostgreSQL
cd /Users/jamesfeehan/projects/gtfs-static-stream
./sync-from-postgres.sh

# 5. Test extraction
./flink-extract.sh

# 6. Validate output
./validate-gtfs.sh output/gtfs/$(date +%Y-%m-%d)/gtfs.zip

# 7. Commit changes
git add data/gtfs-json/
git commit -m "Update GTFS data from Oracle TIES - $(date +%Y-%m-%d)"
git push origin main
```

---

## Troubleshooting

### Issue: "ties-postgres not running"

```bash
# Start the container
cd /Users/jamesfeehan/demo/rtd-gtfs-pipeline-refArch1
docker-compose up -d ties-postgres

# Verify it's running
docker ps | grep ties-postgres
```

### Issue: "No data found in TIES database"

```bash
# Check if Oracle migration was successful
docker exec ties-postgres psql -U ties -d ties -c "
SELECT table_name,
       (xpath('/row/c/text()', query_to_xml(format('select count(*) as c from %I', table_name), false, true, '')))[1]::text::int as row_count
FROM information_schema.tables
WHERE table_schema = 'public'
  AND table_type = 'BASE TABLE'
  AND table_name LIKE 'ties_%'
ORDER BY table_name;"

# If tables are empty, re-run Oracle migration (requires VPN)
```

### Issue: "JSON files unchanged"

This is normal if Oracle data hasn't changed since last sync. The script will report:

```
✅ No changes detected - JSON data is already up to date
```

### Issue: "Cannot connect to PostgreSQL"

```bash
# Check container status
docker ps | grep ties-postgres

# Check container logs
docker logs ties-postgres

# Restart container
cd /Users/jamesfeehan/demo/rtd-gtfs-pipeline-refArch1
docker-compose restart ties-postgres
```

---

## Data Change Detection

The sync script automatically detects changes using git:

```bash
# Modified files
M data/gtfs-json/gtfs_routes.json
M data/gtfs-json/gtfs_trips.json

# New files
A data/gtfs-json/gtfs_new_file.json

# Deleted files
D data/gtfs-json/gtfs_old_file.json
```

Review changes before committing to ensure data quality.

---

## Backup Strategy

### Automatic Backups

The sync script automatically creates timestamped backups:

```
data/gtfs-json-backup-20251023-114500/
```

### Manual Backup

```bash
# Create manual backup before sync
cp -r data/gtfs-json data/gtfs-json-backup-manual

# Restore from backup if needed
rm -rf data/gtfs-json
cp -r data/gtfs-json-backup-20251023-114500 data/gtfs-json
```

### Git History

All JSON files are version-controlled in git:

```bash
# View file history
git log --oneline -- data/gtfs-json/gtfs_routes.json

# Compare with previous version
git diff HEAD~1 data/gtfs-json/gtfs_routes.json

# Restore previous version
git checkout HEAD~1 -- data/gtfs-json/
```

---

## Automation Options

### Manual Trigger (Recommended)

Since RTD only changes runboard data a few times per year, manual sync is recommended:

```bash
# When RTD announces schedule changes, run:
./sync-from-oracle.sh
```

### Scheduled Sync (Optional)

If you want automated periodic checks:

```bash
# Edit crontab
crontab -e

# Run sync monthly (1st of each month at 3 AM)
0 3 1 * * cd /path/to/gtfs-static-stream && ./sync-from-oracle.sh >> /var/log/gtfs-sync.log 2>&1
```

### CI/CD Integration (Optional)

Trigger sync via GitHub Actions or Jenkins:

```yaml
# .github/workflows/sync-gtfs-data.yml
name: Sync GTFS Data
on:
  workflow_dispatch:  # Manual trigger only

jobs:
  sync:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      - name: Sync from Oracle
        run: ./sync-from-oracle.sh
      - name: Commit changes
        run: |
          git config user.name "GitHub Actions"
          git config user.email "actions@github.com"
          git add data/gtfs-json/
          git commit -m "Update GTFS data from Oracle - $(date +%Y-%m-%d)" || true
          git push
```

---

## Best Practices

1. **Document Changes:** Include detailed commit messages explaining what changed
2. **Test Before Commit:** Always test Flink extraction and validate GTFS before committing
3. **Keep Backups:** The script creates automatic backups, but keep manual backups for major changes
4. **Monitor File Sizes:** Large changes in file size may indicate data issues
5. **Coordinate with RTD:** Sync after RTD announces schedule changes
6. **Version Control:** Always commit JSON files to git for traceability

---

## Related Documentation

- [README.md](../README.md) - Main project documentation
- [Flink Architecture](../README.md#architecture) - Architecture overview
- [TIES Migration Guide](../../rtd-gtfs-pipeline-refArch1/docs/TIES_MIGRATION.md) - Oracle migration details

---

## Support

For issues with the sync workflow:
1. Check troubleshooting section above
2. Review sync script logs: `./sync-from-oracle.sh 2>&1 | tee sync.log`
3. Open an issue on GitHub
