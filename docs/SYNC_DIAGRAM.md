# GTFS Data Synchronization - Visual Guide

## High-Level Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                   Oracle TIES Database                       │
│  - Production runboard data (routes, schedules, fares)      │
│  - VPN access required                                      │
│  - Changes a few times per year                             │
└────────────────────┬────────────────────────────────────────┘
                     │
                     │ MIGRATION (when RTD changes data)
                     │ Requires VPN connection
                     │ ./gradlew runTIESMigrationRTD
                     ▼
┌─────────────────────────────────────────────────────────────┐
│         PostgreSQL TIES Database (ties-postgres:5433)        │
│  - Local copy of Oracle data                                │
│  - 10 tables + 16 GTFS views                                │
│  - No VPN required to access                                │
└────────────────────┬────────────────────────────────────────┘
                     │
                     │ EXPORT (when data changes)
                     │ No VPN required
                     │ ./sync-from-oracle.sh
                     ▼
┌─────────────────────────────────────────────────────────────┐
│              JSON Data Sinks (data/gtfs-json/)               │
│  - Permanent storage (200 MB)                               │
│  - 16 JSON files (commit to git)                            │
│  - Portable, no database needed                             │
└────────────────────┬────────────────────────────────────────┘
                     │
                     │ EXTRACTION (daily/hourly)
                     │ Pure Flink 2.0.0
                     │ ./flink-extract.sh
                     ▼
┌─────────────────────────────────────────────────────────────┐
│              GTFS Output (output/gtfs/date/)                 │
│  - gtfs.zip (6.4 MB)                                        │
│  - 16 GTFS files (agency.txt, routes.txt, etc.)            │
│  - Ready for Google Transit, etc.                           │
└─────────────────────────────────────────────────────────────┘
```

---

## Sync Workflow Timeline

### One-Time Setup (Already Complete)
```
PostgreSQL TIES → ./database/export-to-json.sh → data/gtfs-json/ → git commit
                                                  (200 MB)
```

### Regular GTFS Generation (Daily/Hourly)
```
data/gtfs-json/ → ./flink-extract.sh → output/gtfs/date/gtfs.zip
(permanent)       (2 seconds)          (6.4 MB)
```

### Data Sync (Few Times Per Year - When RTD Updates Runboard)
```
┌──────────────────────────────────────────────────────────────┐
│ ON VPN (Oracle Access Required)                              │
├──────────────────────────────────────────────────────────────┤
│ 1. Oracle TIES → ./gradlew runTIESMigrationRTD →            │
│                   PostgreSQL TIES (ties-postgres:5433)       │
└──────────────────────────────────────────────────────────────┘
                             ↓
                    Disconnect from VPN
                             ↓
┌──────────────────────────────────────────────────────────────┐
│ OFF VPN (Claude Code Works)                                  │
├──────────────────────────────────────────────────────────────┤
│ 2. PostgreSQL TIES → ./sync-from-oracle.sh →                │
│                      data/gtfs-json/ (updated)               │
│                                                              │
│ 3. Test: ./flink-extract.sh → output/gtfs/date/gtfs.zip     │
│                                                              │
│ 4. Validate: ./validate-gtfs.sh output/gtfs/.../gtfs.zip    │
│                                                              │
│ 5. Commit: git add data/gtfs-json/                          │
│            git commit -m "Update GTFS data - 2025-10-23"    │
│            git push                                          │
└──────────────────────────────────────────────────────────────┘
```

---

## Frequency by Operation

| Operation | Frequency | Command | Database Required |
|-----------|-----------|---------|-------------------|
| **GTFS Generation** | Daily/Hourly | `./flink-extract.sh` | None (uses JSON) |
| **JSON Sync from PostgreSQL** | Few times/year | `./sync-from-oracle.sh` | PostgreSQL TIES |
| **PostgreSQL from Oracle** | Few times/year | `./gradlew runTIESMigrationRTD` | Oracle + PostgreSQL + VPN |

---

## Data Flow Comparison

### Before Sync (Initial State)
```
data/gtfs-json/
├── gtfs_routes.json (149 routes)
├── gtfs_trips.json (22,039 trips)
├── gtfs_stop_times.json (811,206 rows)
└── ... (13 more files)

Total: 835,798 rows, 200 MB
```

### After RTD Updates Runboard (Oracle Changed)
```
Oracle TIES has new data:
- Route 150 added
- Route 75 schedule changed
- New fare products
```

### After Sync (Updated State)
```
data/gtfs-json/
├── gtfs_routes.json (150 routes) ← changed
├── gtfs_trips.json (22,450 trips) ← changed
├── gtfs_stop_times.json (825,000 rows) ← changed
├── gtfs_fare_products.json (580 rows) ← changed
└── ... (12 unchanged files)

Total: 847,530 rows, 205 MB

Git shows:
M data/gtfs-json/gtfs_routes.json
M data/gtfs-json/gtfs_trips.json
M data/gtfs-json/gtfs_stop_times.json
M data/gtfs-json/gtfs_fare_products.json
```

---

## Quick Reference Commands

### Check if Sync is Needed
```bash
# Compare local JSON with PostgreSQL
docker exec ties-postgres psql -U ties -d ties -c "SELECT COUNT(*) FROM ties_google_routes_vw;"
# Compare with: cat data/gtfs-json/gtfs_routes.json | jq 'length'
```

### Run Sync
```bash
# Full sync (from Oracle)
# Step 1: On VPN
cd /Users/jamesfeehan/demo/rtd-gtfs-pipeline-refArch1
./gradlew runTIESMigrationRTD

# Step 2: Off VPN
cd /Users/jamesfeehan/demo/gtfs-static-stream
./sync-from-oracle.sh
```

### Verify Sync
```bash
# Test extraction
./flink-extract.sh

# Validate GTFS
./validate-gtfs.sh output/gtfs/$(date +%Y-%m-%d)/gtfs.zip

# Check git changes
git status --short data/gtfs-json/
git diff data/gtfs-json/gtfs_routes.json | head -50
```

### Commit Changes
```bash
# Commit updated JSON
git add data/gtfs-json/
git commit -m "Update GTFS data from Oracle TIES - $(date +%Y-%m-%d)"
git push origin main
```

---

## Backup Strategy

### Automatic Backups (created by sync script)
```
data/gtfs-json-backup-20251023-114500/
data/gtfs-json-backup-20251101-090000/
data/gtfs-json-backup-20251215-140000/
```

### Git History (permanent backup)
```bash
# View all sync commits
git log --oneline --all -- data/gtfs-json/

# Compare with previous version
git diff HEAD~1 data/gtfs-json/gtfs_routes.json

# Rollback if needed
git checkout HEAD~1 -- data/gtfs-json/
```

---

## Troubleshooting Decision Tree

```
Need to generate GTFS files?
│
├─ YES → Run ./flink-extract.sh
│        (uses existing JSON data)
│
└─ JSON data out of date?
   │
   ├─ NO → You're done!
   │
   └─ YES → RTD changed runboard data?
      │
      ├─ PostgreSQL TIES already updated?
      │  │
      │  ├─ YES → Run ./sync-from-oracle.sh
      │  │        (sync JSON from PostgreSQL)
      │  │
      │  └─ NO → Need to update from Oracle?
      │     │
      │     ├─ YES → 1. Connect to VPN
      │     │        2. Run Oracle migration
      │     │        3. Disconnect VPN
      │     │        4. Run ./sync-from-oracle.sh
      │     │
      │     └─ NO → Data is current, no action needed
```

---

## Related Documentation

- [README.md](../README.md) - Main documentation
- [DATA_SYNC_WORKFLOW.md](DATA_SYNC_WORKFLOW.md) - Detailed sync workflow
- [TransitStream CLAUDE.md](../../rtd-gtfs-pipeline-refArch1/CLAUDE.md) - Oracle migration guide
