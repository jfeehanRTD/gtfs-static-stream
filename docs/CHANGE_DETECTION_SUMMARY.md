# Change Detection System - Quick Reference

## Problem Statement

**Oracle TIES Migration Process is Broken**

You need a way to detect when RTD updates runboard data in Oracle TIES so you know when to sync your JSON files, but the Oracle migration process is currently unavailable.

## Solution

A **3-tier change detection system** that compares PostgreSQL TIES database with your JSON files:

```
┌─────────────────────────────────────────────────────────────┐
│ 1. check-for-changes.sh - Quick check (1-2 seconds)        │
│    ✅ Simple yes/no answer: sync needed or not?            │
└─────────────────────────────────────────────────────────────┘
                          ↓
┌─────────────────────────────────────────────────────────────┐
│ 2. inspect-data-changes.sh - Detailed inspection           │
│    🔍 Shows exactly what changed and sample data           │
└─────────────────────────────────────────────────────────────┘
                          ↓
┌─────────────────────────────────────────────────────────────┐
│ 3. monitor-ties-changes.sh - Continuous monitoring         │
│    📊 Periodic checks + optional auto-sync                 │
└─────────────────────────────────────────────────────────────┘
```

---

## Quick Start Commands

### 1. Check Once (Manual)

```bash
# Check if sync is needed (exit code 0 = no changes, 1 = changes detected)
./check-for-changes.sh
```

**Example output - No changes:**
```
✅ NO CHANGES DETECTED
Your JSON files are up to date with PostgreSQL TIES database.
```

**Example output - Changes detected:**
```
⚠️  CHANGES DETECTED - Sync Required

The following files have changed:
  - gtfs_stops.json: 47 fewer rows
  - gtfs_routes.json: 1 more rows

Recommended actions:
1. Sync JSON files: ./sync-from-oracle.sh
2. Test extraction: ./flink-extract.sh
```

### 2. Inspect Changes (Detail)

```bash
# See exactly what changed
./inspect-data-changes.sh

# Inspect specific table
./inspect-data-changes.sh stops
./inspect-data-changes.sh routes
```

**Example output:**
```
═══════════════════════════════════════════════════════════════
Stops
═══════════════════════════════════════════════════════════════

Row counts:
  PostgreSQL: 136 rows
  JSON file:  183 rows
  Difference: -47 rows

Sample PostgreSQL data (first 3 rows):
 stop_id | stop_code | stop_name                  | stop_lat  | stop_lon
---------+-----------+----------------------------+-----------+-----------
 10023   | 23022     | Boulder Junction Gate S4   | 40.023324 | -105.253137
 10031   | 23025     | Boulder Junction Gate S3   | 40.023669 | -105.252523

Analysis:
  📉 47 rows removed from PostgreSQL

  Possible reasons:
    - RTD removed/deactivated routes/trips
    - Service reduction
    - Stops closed or moved

Recommended action:
  Run sync to update JSON files:
  ./sync-from-oracle.sh
```

### 3. Monitor Continuously (Automated)

```bash
# Check every 60 minutes (default)
./monitor-ties-changes.sh

# Check every 6 hours
./monitor-ties-changes.sh 360

# Check daily
./monitor-ties-changes.sh 1440

# Auto-sync when changes detected
AUTO_SYNC=true ./monitor-ties-changes.sh 60
```

**Example output:**
```
╔══════════════════════════════════════════════════════════════╗
║  GTFS TIES Change Monitoring - Starting                     ║
╚══════════════════════════════════════════════════════════════╝

Configuration:
  Check interval: 60 minutes
  Auto sync:      false
  Log file:       logs/ties-monitoring.log

──────────────────────────────────────────────────────────────
[2025-10-23 14:30:00] Running change detection...
✅ No changes detected
Next check in 60 minutes...
```

---

## Complete Workflow When Changes Detected

```bash
# 1. Check for changes
./check-for-changes.sh

# 2. If changes detected, inspect details
./inspect-data-changes.sh

# 3. Sync JSON files from PostgreSQL
./sync-from-oracle.sh

# 4. Test extraction
./flink-extract.sh

# 5. Validate GTFS
./validate-gtfs.sh output/gtfs/$(date +%Y-%m-%d)/gtfs.zip

# 6. Commit changes
git add data/gtfs-json/
git commit -m "Update GTFS data - $(date +%Y-%m-%d)

- Stops reduced from 183 to 136 (-47)
- Source: PostgreSQL TIES database
- Validated with 0 errors
"

# 7. Push (optional)
git push origin main
```

---

## Scheduled Monitoring (Cron)

Since RTD only changes data a few times per year:

```bash
# Check weekly (Monday at 3 AM)
crontab -e
```

Add this line:
```
0 3 * * 1 cd /path/to/gtfs-static-stream && ./check-for-changes.sh >> logs/weekly-check.log 2>&1 || echo "GTFS changes detected" | mail -s "RTD Data Changed" admin@example.com
```

---

## Exit Codes

All scripts use standard exit codes:

| Exit Code | Meaning | Action |
|-----------|---------|--------|
| 0 | No changes detected | No action needed |
| 1 | Changes detected | Run sync |
| 2 | Error (database unavailable) | Fix database connection |

**Use in scripts:**
```bash
if ./check-for-changes.sh; then
    echo "No changes - skipping sync"
else
    exit_code=$?
    if [ $exit_code -eq 1 ]; then
        echo "Changes detected - running sync"
        ./sync-from-oracle.sh
    else
        echo "Error checking for changes"
        exit 1
    fi
fi
```

---

## Files Created

| File | Purpose |
|------|---------|
| `check-for-changes.sh` | Quick change detection (yes/no) |
| `inspect-data-changes.sh` | Detailed inspection with samples |
| `monitor-ties-changes.sh` | Continuous monitoring |
| `sync-from-oracle.sh` | Sync JSON from PostgreSQL |
| `logs/ties-monitoring.log` | Monitoring history |

---

## How It Works

### Data Comparison Logic

```
PostgreSQL TIES Database (ties-postgres:5433)
    ↓
Query: SELECT COUNT(*) FROM ties_google_routes_vw
Result: 150 rows
    ↓
Compare with
    ↓
JSON File (data/gtfs-json/gtfs_routes.json)
Count: grep -c '{' gtfs_routes.json
Result: 149 rows
    ↓
Difference: 150 - 149 = 1 row
    ↓
⚠️  CHANGES DETECTED
```

### What It Checks

Compares row counts for all 16 GTFS tables:
- ✅ gtfs_agency.json
- ✅ gtfs_routes.json
- ✅ gtfs_trips.json
- ✅ gtfs_stops.json
- ✅ gtfs_stop_times.json
- ✅ gtfs_calendar.json
- ✅ gtfs_calendar_dates.json
- ✅ gtfs_feed_info.json
- ✅ gtfs_fare_media.json
- ✅ gtfs_fare_products.json
- ✅ gtfs_fare_leg_rules.json
- ✅ gtfs_fare_transfer_rules.json
- ✅ gtfs_areas.json
- ✅ gtfs_stop_areas.json
- ✅ gtfs_networks.json
- ✅ gtfs_route_networks.json

---

## Workaround for Broken Oracle Migration

Since Oracle migration is broken, use this workflow:

### If PostgreSQL TIES is Already Updated

Someone on your team manually updated PostgreSQL from Oracle (or directly):

```bash
# Check if JSON needs sync
./check-for-changes.sh

# If changes detected
./sync-from-oracle.sh
./flink-extract.sh
git add data/gtfs-json/
git commit -m "Update GTFS data - $(date +%Y-%m-%d)"
```

### If PostgreSQL TIES is Not Updated

Wait for Oracle migration to be fixed, OR:

1. Ask your team to manually update PostgreSQL TIES
2. Once updated, run change detection
3. Sync JSON files

### Monitor for Changes

Run continuous monitoring to be notified when PostgreSQL TIES is updated:

```bash
# Start monitoring (runs in background)
nohup ./monitor-ties-changes.sh 360 > logs/monitor.log 2>&1 &

# Check monitoring log
tail -f logs/monitor.log
```

---

## Troubleshooting

### Database Connection Issues

```bash
# Check if ties-postgres is running
docker ps | grep ties-postgres

# Start if not running
cd /Users/jamesfeehan/demo/rtd-gtfs-pipeline-refArch1
docker-compose up -d ties-postgres

# Wait for startup
sleep 10

# Try again
./check-for-changes.sh
```

### No JSON Files

```bash
# Initial export needed
./database/export-to-json.sh
```

### Permission Denied

```bash
# Make scripts executable
chmod +x check-for-changes.sh
chmod +x inspect-data-changes.sh
chmod +x monitor-ties-changes.sh
chmod +x sync-from-oracle.sh
```

---

## Real Example from Today

**Current Status (October 23, 2025):**

```bash
$ ./check-for-changes.sh

⚠️  CHANGES DETECTED - Sync Required

The following files have changed:
  - gtfs_stops.json: 47 fewer rows

PostgreSQL: 136 stops
JSON file:  183 stops
Difference: -47 stops

Recommendation: Run ./sync-from-oracle.sh
```

**What This Means:**
- RTD removed 47 stops from the database
- JSON files have old data (183 stops)
- PostgreSQL has current data (136 stops)
- Need to sync JSON to match PostgreSQL

**Action:**
```bash
./sync-from-oracle.sh  # Update JSON files
./flink-extract.sh      # Test extraction
git add data/gtfs-json/
git commit -m "Update GTFS data - removed 47 deactivated stops"
```

---

## Benefits of This System

✅ **Works without Oracle** - Uses local PostgreSQL TIES database
✅ **No VPN required** - All checks run locally
✅ **Fast detection** - 1-2 seconds to check all 16 tables
✅ **Detailed inspection** - See exactly what changed
✅ **Automated monitoring** - Run periodically and get notified
✅ **Auto-sync option** - Fully automated workflow if desired
✅ **Standard exit codes** - Easy to integrate with scripts/CI/CD
✅ **Logging** - Complete audit trail in logs/

---

## Related Documentation

- [README.md](../README.md) - Main documentation
- [CHANGE_DETECTION.md](CHANGE_DETECTION.md) - Detailed change detection guide
- [DATA_SYNC_WORKFLOW.md](DATA_SYNC_WORKFLOW.md) - Complete sync workflow
- [SYNC_DIAGRAM.md](SYNC_DIAGRAM.md) - Visual diagrams

---

## Support

Questions? Check:
1. [CHANGE_DETECTION.md](CHANGE_DETECTION.md) - Full documentation
2. Logs: `cat logs/ties-monitoring.log`
3. GitHub Issues

**Key Point:** This system replaces the broken Oracle change detection by comparing PostgreSQL with your JSON files. As long as someone on your team can update PostgreSQL from Oracle (even manually), you can detect and sync changes.
