# GTFS Data Change Detection System

## Overview

Since the Oracle TIES migration process is currently broken, we've created a robust change detection system that monitors the PostgreSQL TIES database to determine when RTD has updated runboard data.

**The system compares:**
- PostgreSQL TIES database (ties-postgres:5433) ← Oracle data
- JSON data sinks (data/gtfs-json/) ← Your current data

**When differences are found, you know a sync is needed.**

---

## Quick Start

### Check for Changes (One-Time)

```bash
./check-for-changes.sh
```

**Output if no changes:**
```
╔══════════════════════════════════════════════════════════════╗
║  GTFS Static Stream - Change Detection                      ║
╚══════════════════════════════════════════════════════════════╝

✅ Connected to ties-postgres

Comparing PostgreSQL data with JSON files...

✅ gtfs_agency.json (unchanged: 1 rows)
✅ gtfs_routes.json (unchanged: 149 rows)
✅ gtfs_trips.json (unchanged: 22,039 rows)
...

═══════════════════════════════════════════════════════════════

✅ NO CHANGES DETECTED

Your JSON files are up to date with PostgreSQL TIES database.
No sync needed at this time.
```

**Output if changes detected:**
```
╔══════════════════════════════════════════════════════════════╗
║  GTFS Static Stream - Change Detection                      ║
╚══════════════════════════════════════════════════════════════╝

✅ Connected to ties-postgres

Comparing PostgreSQL data with JSON files...

📈  gtfs_routes.json
    PostgreSQL: 150 rows
    JSON file:  149 rows
    Change:     1 more rows

📈  gtfs_trips.json
    PostgreSQL: 22,450 rows
    JSON file:  22,039 rows
    Change:     411 more rows

═══════════════════════════════════════════════════════════════

⚠️  CHANGES DETECTED - Sync Required

The following files have changed:
  - gtfs_routes.json: 1 more rows
  - gtfs_trips.json: 411 more rows

RTD has updated runboard data in Oracle TIES.

Recommended actions:

1. Sync JSON files from PostgreSQL:
   ./sync-from-oracle.sh

2. Test extraction with updated data:
   ./flink-extract.sh

3. Validate generated GTFS:
   ./validate-gtfs.sh output/gtfs/$(date +%Y-%m-%d)/gtfs.zip

4. Commit changes:
   git add data/gtfs-json/
   git commit -m "Update GTFS data from Oracle TIES - $(date +%Y-%m-%d)"
```

---

## Detailed Inspection

To see exactly what changed in the data:

```bash
# Inspect all tables
./inspect-data-changes.sh

# Inspect specific table
./inspect-data-changes.sh routes
./inspect-data-changes.sh trips
./inspect-data-changes.sh stop_times
```

**Example output:**
```
═══════════════════════════════════════════════════════════════
Routes
═══════════════════════════════════════════════════════════════

Row counts:
  PostgreSQL: 150 rows
  JSON file:  149 rows
  Difference: 1 rows

Sample PostgreSQL data (first 3 rows):
 route_id | agency_id | route_short_name | route_long_name | route_type
----------+-----------+------------------+-----------------+------------
 0        | RTD       | 0                | Broadway        | 3
 0B       | RTD       | 0B               | South Broadway  | 3
 150      | RTD       | 150              | Colfax Express  | 3  ← NEW

Sample JSON data (first 3 records):
{
  "route_id": "0",
  "agency_id": "RTD",
  "route_short_name": "0",
  "route_long_name": "Broadway",
  "route_type": "3"
}
...

Analysis:
  📈 1 new rows added to PostgreSQL

  Possible reasons:
    - RTD added new routes/trips/stops
    - Schedule update added more service
    - Fare structure expanded

Recommended action:
  Run sync to update JSON files:
  ./sync-from-oracle.sh
```

---

## Continuous Monitoring

For automated periodic checking:

```bash
# Monitor every 60 minutes (default)
./monitor-ties-changes.sh

# Monitor every 30 minutes
./monitor-ties-changes.sh 30

# Monitor every 6 hours
./monitor-ties-changes.sh 360

# Monitor once per day
./monitor-ties-changes.sh 1440
```

**What it does:**
- Checks for changes at specified intervals
- Logs all checks to `logs/ties-monitoring.log`
- Shows desktop notifications (macOS) when changes detected
- Optionally auto-syncs when changes found (set `AUTO_SYNC=true`)

**Example output:**
```
╔══════════════════════════════════════════════════════════════╗
║  GTFS TIES Change Monitoring - Starting                     ║
╚══════════════════════════════════════════════════════════════╝

Configuration:
  Check interval: 60 minutes
  Auto sync:      false
  Log file:       logs/ties-monitoring.log

Press Ctrl+C to stop monitoring

──────────────────────────────────────────────────────────────
[2025-10-23 14:30:00] Running change detection...
✅ No changes detected
Next check in 60 minutes...

──────────────────────────────────────────────────────────────
[2025-10-23 15:30:00] Running change detection...
⚠️  CHANGES DETECTED!
  - gtfs_routes.json: 1 more rows
  - gtfs_trips.json: 411 more rows

Manual sync required. Run:
  ./sync-from-oracle.sh

Next check in 60 minutes...
```

### Enable Auto-Sync

For fully automated workflow:

```bash
# Enable automatic sync when changes detected
AUTO_SYNC=true ./monitor-ties-changes.sh 60
```

**When changes are detected, it will automatically:**
1. Run `./sync-from-oracle.sh` to update JSON files
2. Run `./flink-extract.sh` to test extraction
3. Commit changes to git with descriptive message
4. Log all actions to `logs/ties-monitoring.log`

---

## Scheduled Monitoring (Cron)

Since RTD only changes data a few times per year, you can schedule periodic checks:

```bash
# Edit crontab
crontab -e

# Check daily at 3 AM
0 3 * * * cd /path/to/gtfs-static-stream && ./check-for-changes.sh >> logs/daily-check.log 2>&1

# Check weekly (Monday at 3 AM)
0 3 * * 1 cd /path/to/gtfs-static-stream && ./check-for-changes.sh >> logs/weekly-check.log 2>&1

# Check monthly (1st of month at 3 AM)
0 3 1 * * cd /path/to/gtfs-static-stream && ./check-for-changes.sh >> logs/monthly-check.log 2>&1
```

**With email notification:**
```bash
# Check daily and email if changes detected
0 3 * * * cd /path/to/gtfs-static-stream && ./check-for-changes.sh || echo "GTFS data changes detected" | mail -s "RTD TIES Data Changed" admin@example.com
```

---

## Integration with CI/CD

### GitHub Actions Example

```yaml
# .github/workflows/check-gtfs-changes.yml
name: Check GTFS Data Changes

on:
  schedule:
    # Run daily at 3 AM UTC
    - cron: '0 3 * * *'
  workflow_dispatch:  # Manual trigger

jobs:
  check-changes:
    runs-on: ubuntu-latest

    steps:
      - uses: actions/checkout@v3

      - name: Start PostgreSQL TIES
        run: |
          docker-compose up -d ties-postgres
          sleep 10

      - name: Check for changes
        id: check
        continue-on-error: true
        run: ./check-for-changes.sh

      - name: Sync if changes detected
        if: steps.check.outcome == 'failure'
        run: |
          ./sync-from-oracle.sh
          ./flink-extract.sh
          ./validate-gtfs.sh output/gtfs/$(date +%Y-%m-%d)/gtfs.zip

      - name: Commit changes
        if: steps.check.outcome == 'failure'
        run: |
          git config user.name "GitHub Actions"
          git config user.email "actions@github.com"
          git add data/gtfs-json/
          git commit -m "Update GTFS data from Oracle TIES - $(date +%Y-%m-%d)"
          git push

      - name: Create issue if changes detected
        if: steps.check.outcome == 'failure'
        uses: actions/github-script@v6
        with:
          script: |
            github.rest.issues.create({
              owner: context.repo.owner,
              repo: context.repo.repo,
              title: 'GTFS Data Updated - ' + new Date().toISOString().split('T')[0],
              body: 'RTD TIES data has changed and JSON files have been automatically updated.'
            })
```

---

## How It Works

### Change Detection Logic

1. **Connects to PostgreSQL TIES** (ties-postgres:5433)
2. **Counts rows** in each GTFS view:
   - `ties_google_agency_vw`
   - `ties_google_routes_vw`
   - `ties_google_trips_vw`
   - ... (16 total views)

3. **Counts JSON records** in each file:
   - `data/gtfs-json/gtfs_agency.json`
   - `data/gtfs-json/gtfs_routes.json`
   - `data/gtfs-json/gtfs_trips.json`
   - ... (16 total files)

4. **Compares counts** and reports differences

5. **Exit codes:**
   - `0` = No changes (all counts match)
   - `1` = Changes detected (sync needed)
   - `2` = Error (database not accessible)

### Data Flow

```
Oracle TIES (changes a few times/year)
    ↓
PostgreSQL TIES (ties-postgres:5433)
    ↓
[check-for-changes.sh] ← Compares row counts
    ↓
JSON Data Sinks (data/gtfs-json/)
    ↓
If different → sync needed
If identical → no action needed
```

---

## Workaround for Broken Oracle Migration

Since the Oracle migration process is currently broken, use this workflow:

### Option 1: Manual Oracle Update (When Available)

When someone on your team successfully updates PostgreSQL from Oracle:

```bash
# After Oracle → PostgreSQL migration is complete
cd /path/to/gtfs-static-stream

# Check if sync is needed
./check-for-changes.sh

# If changes detected, sync JSON
./sync-from-oracle.sh

# Test and commit
./flink-extract.sh
git add data/gtfs-json/
git commit -m "Update GTFS data - $(date +%Y-%m-%d)"
```

### Option 2: Direct PostgreSQL Updates

If your team updates PostgreSQL TIES directly (without Oracle):

```bash
# After PostgreSQL TIES is updated
./check-for-changes.sh

# Sync if needed
./sync-from-oracle.sh
```

### Option 3: Monitor Continuously

Run continuous monitoring and let it alert you:

```bash
# Start monitoring (keeps running)
./monitor-ties-changes.sh 360  # Check every 6 hours

# Or run in background
nohup ./monitor-ties-changes.sh 360 > logs/monitor.log 2>&1 &
```

---

## Troubleshooting

### "ties-postgres container not running"

```bash
cd /Users/jamesfeehan/demo/rtd-gtfs-pipeline-refArch1
docker-compose up -d ties-postgres

# Verify
docker ps | grep ties-postgres
```

### "Cannot connect to ties-postgres database"

```bash
# Check container logs
docker logs ties-postgres

# Restart container
docker-compose restart ties-postgres

# Wait for startup
sleep 10

# Try again
./check-for-changes.sh
```

### "No JSON files found"

```bash
# Run initial export first
./database/export-to-json.sh
```

### False Positives (Changes reported but data is identical)

This can happen if:
- JSON files have formatting differences
- Data was added then removed
- Database views have been recreated

**Solution:** Inspect the data:
```bash
./inspect-data-changes.sh routes
```

Compare the actual data samples to verify if there are real changes.

---

## Best Practices

1. **Check before major deployments**
   ```bash
   ./check-for-changes.sh
   ```

2. **Inspect changes in detail**
   ```bash
   ./inspect-data-changes.sh
   ```

3. **Monitor logs for patterns**
   ```bash
   tail -f logs/ties-monitoring.log
   ```

4. **Test after sync**
   ```bash
   ./flink-extract.sh
   ./validate-gtfs.sh output/gtfs/$(date +%Y-%m-%d)/gtfs.zip
   ```

5. **Document changes in commits**
   ```bash
   git commit -m "Update GTFS data - New route 150 added, trips updated"
   ```

---

## Related Documentation

- [README.md](../README.md) - Main documentation
- [DATA_SYNC_WORKFLOW.md](DATA_SYNC_WORKFLOW.md) - Detailed sync workflow
- [SYNC_DIAGRAM.md](SYNC_DIAGRAM.md) - Visual diagrams
- [TransitStream CLAUDE.md](../../rtd-gtfs-pipeline-refArch1/CLAUDE.md) - Oracle migration (when fixed)

---

## Support

For issues with change detection:
1. Check troubleshooting section above
2. Review logs: `cat logs/ties-monitoring.log`
3. Run inspection: `./inspect-data-changes.sh`
4. Open an issue on GitHub
