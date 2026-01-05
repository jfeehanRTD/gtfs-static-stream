# GTFS Pipeline - Complete Guide

## Two Pipeline Approaches

### Approach 1: JSON-Based Flink Mode (RECOMMENDED) ✅

**Data Flow:**
```
Oracle TIES Production (VPN)
  → PostgreSQL TIES (ties-postgres:5433)
  → JSON Data Sinks (data/gtfs-json/, committed to git)
  → Flink Extraction (no database needed)
  → GTFS Feed (gtfs.zip)
```

**Benefits:**
- ✅ No PostgreSQL dependency at runtime
- ✅ Works offline (after initial sync)
- ✅ Fast Flink processing (~2 seconds)
- ✅ JSON files version controlled in git
- ✅ Can work without VPN after initial sync

**Frequency:** Run sync a few times per year when RTD updates schedules

---

### Approach 2: Direct PostgreSQL Extraction

**Data Flow:**
```
Oracle TIES Production (VPN)
  → PostgreSQL TIES (ties-postgres:5433)
  → GTFS Extraction (direct JDBC query)
  → GTFS Feed (gtfs.zip)
```

**Benefits:**
- ✅ Fewer steps (no JSON intermediate)
- ✅ Always fresh data from PostgreSQL

**Drawbacks:**
- ❌ Requires PostgreSQL at runtime
- ❌ Slower JDBC queries
- ❌ No version control of source data

---

## Complete Workflow (Approach 1 - RECOMMENDED)

### One-Time Setup

```bash
# 1. Ensure Oracle credentials are configured
cat ~/ties-oracle-config.sh
# Should contain:
#   export ORACLE_TIES_URL="jdbc:oracle:thin:@10.1.77.23:1521/ops2p"
#   export ORACLE_TIES_USER="ties"
#   export ORACLE_TIES_PASSWORD="tiesPr0d"

# 2. Start PostgreSQL TIES container
docker-compose up -d ties-postgres

# 3. Verify container is running
docker ps | grep ties-postgres
```

### Full Pipeline Execution (Every Few Months)

#### Step 1: Connect to VPN
```bash
# Connect to RTD VPN (required for Oracle access)
# Note: Claude Code won't work while VPN is connected
```

#### Step 2: Sync from Oracle to JSON
```bash
cd /Users/jamesfeehan/projects/gtfs-static-stream

# Run complete sync workflow
./sync-from-oracle.sh

# This will:
#   1. Check prerequisites (VPN, Oracle creds, PostgreSQL)
#   2. Run Oracle → PostgreSQL migration (3-8 minutes local, 15-25 min remote)
#   3. Prompt you to disconnect VPN
#   4. Run PostgreSQL → JSON export (~10 seconds)
#   5. Show data change summary
```

**Alternative: Manual two-step process**
```bash
# If you prefer manual control:

# Step 2a: Migrate Oracle → PostgreSQL (requires VPN)
source ~/ties-oracle-config.sh
./gradlew runTIESMigrationRTD

# Step 2b: Export PostgreSQL → JSON (VPN optional, but disconnect for Claude)
./sync-from-postgres.sh
```

#### Step 3: Disconnect from VPN
```bash
# Disconnect from VPN so Claude Code can work
```

#### Step 4: Generate GTFS Feed
```bash
# Extract GTFS from JSON using Flink
./flink-extract.sh

# Output: output/gtfs/YYYY-MM-DD/gtfs.zip
```

#### Step 5: Validate GTFS
```bash
# Validate the generated feed
./validate-gtfs.sh output/gtfs/$(date +%Y-%m-%d)/gtfs.zip

# Compare with RTD's published feed
./compare-with-rtd-published.sh
```

#### Step 6: Commit Changes (Optional)
```bash
# If data has changed, commit updated JSON files
git add data/gtfs-json/
git commit -m "Update GTFS data from Oracle TIES - $(date +%Y-%m-%d)"
git push
```

---

## Daily/Regular GTFS Generation (No Sync Needed)

Once JSON data is synced (steps above), you can generate GTFS anytime **without VPN or database**:

```bash
# Quick GTFS generation (uses cached JSON data)
./flink-extract.sh

# Validate
./validate-gtfs.sh output/gtfs/$(date +%Y-%m-%d)/gtfs.zip
```

This is **fast** (~2 seconds) and works completely offline.

---

## Monitoring for Data Changes

### Check if Sync is Needed

```bash
# Check if Oracle TIES data has changed
./check-for-changes.sh

# This compares:
#   - PostgreSQL TIES (current state)
#   - JSON files (cached state)
#   - RTD published GTFS (official feed)
```

### Continuous Monitoring

```bash
# Monitor for changes every 60 minutes
./monitor-ties-changes.sh 60

# Auto-sync when changes detected
AUTO_SYNC=true ./monitor-ties-changes.sh 60
```

### Manual Data Inspection

```bash
# Inspect specific entity changes
./inspect-data-changes.sh stops
./inspect-data-changes.sh routes
./inspect-data-changes.sh trips
```

---

## Alternative: Direct PostgreSQL Extraction (Approach 2)

If you prefer direct database extraction without JSON intermediate:

```bash
# One-command: Oracle → PostgreSQL → GTFS
./run-full-pipeline.sh RTD

# Or agency-specific:
./run-full-pipeline.sh CDOT  # Bustang only
./run-full-pipeline.sh ALL   # RTD + CDOT

# This will:
#   1. Migrate Oracle → PostgreSQL
#   2. Extract GTFS directly from PostgreSQL (JDBC)
#   3. Validate GTFS feed
```

**Note:** This approach requires PostgreSQL running and is slower than Flink JSON mode.

---

## Summary: Recommended Workflow

### Initial Setup (Once)
1. Ensure TransitStream project exists
2. Configure Oracle credentials
3. Start PostgreSQL TIES container

### Data Sync (Every few months when RTD updates schedules)
1. **Connect VPN**
2. **Run:** `./sync-from-oracle.sh` (Oracle → PostgreSQL → JSON)
3. **Disconnect VPN**
4. **Commit:** `git add data/gtfs-json/ && git commit -m "Update GTFS data"`

### Daily GTFS Generation (Anytime, no VPN needed)
1. **Run:** `./flink-extract.sh` (JSON → GTFS)
2. **Validate:** `./validate-gtfs.sh output/gtfs/$(date +%Y-%m-%d)/gtfs.zip`
3. **Deploy:** Upload to Google Transit, publish feed, etc.

---

## Key Files and Locations

| Purpose | Location | Description |
|---------|----------|-------------|
| Oracle Config | `~/ties-oracle-config.sh` | Oracle TIES credentials |
| JSON Data Sinks | `data/gtfs-json/` | 16 JSON files, 200MB, version controlled |
| GTFS Output | `output/gtfs/YYYY-MM-DD/` | Generated GTFS files + gtfs.zip |
| TransitStream | `/Users/jamesfeehan/demo/rtd-gtfs-pipeline-refArch1` | Main project with Oracle migration |

---

## Troubleshooting

### "Cannot connect to Oracle"
- Ensure VPN is connected
- Check credentials: `source ~/ties-oracle-config.sh && echo $ORACLE_TIES_URL`
- Test connection: `ping 10.1.77.23`

### "ties-postgres not running"
```bash
cd /Users/jamesfeehan/demo/rtd-gtfs-pipeline-refArch1
docker-compose up -d ties-postgres
```

### "Claude Code not working"
- Disconnect from VPN (Claude Code doesn't work with VPN)
- VPN is only needed for Oracle sync, not for Flink extraction

### "JSON files out of date"
```bash
# Check what changed
./check-for-changes.sh

# Sync from Oracle (requires VPN)
./sync-from-oracle.sh

# Or sync from PostgreSQL only (no VPN)
./sync-from-postgres.sh
```

### "GTFS validation errors"
- Check specific error messages
- Common issues:
  - Airport fare violations ($10.00 on non-airport routes)
  - Cumulative fare issues ($12.75 total problem)
  - Missing required files
  - Invalid coordinates or duplicate IDs

---

## Data Freshness

| Data Source | Update Frequency | How to Update |
|-------------|------------------|---------------|
| Oracle TIES Production | A few times per year | RTD updates (manual) |
| PostgreSQL TIES | As needed | `./sync-from-oracle.sh` or TransitStream migration |
| JSON Data Sinks | As needed | `./sync-from-postgres.sh` |
| GTFS Output | Anytime | `./flink-extract.sh` (2 seconds) |
| RTD Published | A few times per year | RTD publishes (reference only) |

**Best Practice:**
- Sync JSON data when RTD announces schedule changes
- Generate GTFS daily/weekly for testing or as needed
- JSON files serve as stable, version-controlled source of truth
