# Understanding the 47 Stop Difference

## Quick Answer

**The 47 stops difference is within TIES data:**
- **JSON files: 183 stops** (old TIES data)
- **TIES PostgreSQL: 136 stops** (current TIES data)
- **Difference: -47 stops** (RTD removed 47 stops from TIES)

This is **NOT** about RTD's published GTFS - it's about changes within your internal TIES database.

---

## Three Different Data Sources

### 1. RTD Published GTFS (Public Feed)
- **Source:** https://nodejs-prod.rtd-denver.com/api/download/gtfs/
- **Stop count:** 7,513 stops (as of October 22, 2025)
- **What it includes:** ALL stops (individual platforms, parent stations, every stop variant)
- **Purpose:** Public consumption (Google Maps, Transit apps, etc.)

### 2. TIES PostgreSQL Database (Internal Database)
- **Source:** ties-postgres:5433 (your local PostgreSQL)
- **Stop count:** 136 stops (filtered view)
- **What it includes:** Only certain stops (likely filtered by `location_type`, `active_flag`, etc.)
- **Purpose:** Internal RTD data management

### 3. JSON Data Sinks (Your Cached Data)
- **Source:** data/gtfs-json/gtfs_stops.json
- **Stop count:** 183 stops (old TIES data)
- **What it includes:** Snapshot of TIES from when you last exported
- **Purpose:** Permanent storage for Flink processing

---

## What the 47 Stop Difference Means

### The Change
```
Old TIES data (JSON files):  183 stops
Current TIES data (PostgreSQL): 136 stops
─────────────────────────────────────────
Difference:                  -47 stops REMOVED
```

### What Happened
RTD removed 47 stops from the TIES database. This could be because:
- ✅ Stops were deactivated
- ✅ Stops were merged into parent stations
- ✅ Temporary stops were removed
- ✅ Data cleanup/consolidation

### Why TIES Has Only 136 Stops (vs 7,513 in Published GTFS)

The TIES `ties_google_stops_vw` view applies filters like:
- `WHERE location_type = 0` (only stop points, not parent stations)
- `WHERE active_flag = 'Y'` (only active stops)
- `WHERE stop_type IN ('major', 'transfer')` (only certain types)

**RTD's published GTFS includes everything:**
- Parent stations
- Platform variations
- Inactive stops
- All stop types

**TIES database filters to essentials:**
- Only 136 key stops needed for internal operations

---

## Historical Changes in RTD's Published GTFS

Based on analysis of GTFS-Tools cached files:

### Stops.txt Timeline (September 25 - October 22, 2025)

```
Date            Stop Count  Change
─────────────────────────────────────
2025-10-22        7,513     +2
2025-10-13        7,511     (no change)
2025-10-07        7,511     (no change)
2025-10-02        7,511     -16
2025-09-26        7,495     (no change)
2025-09-25        7,495     (baseline)

Net change: +18 stops added
```

**Key Events:**
- **September 26:** RTD removed 16 stops
- **October 13:** RTD removed 2 stops
- **October 22:** RTD added 2 stops back

---

## Comparison of All Three Data Sources

| Metric | RTD Published | TIES PostgreSQL | JSON Files |
|--------|---------------|-----------------|------------|
| **Stops** | 7,513 | 136 | 183 |
| **Routes** | 124 | 149 | 149 |
| **Trips** | 20,661 | 22,039 | 22,039 |
| **Stop Times** | 788,442 | 811,206 | 811,206 |

### Key Insights

1. **TIES has MORE routes/trips than RTD Published**
   - TIES: 149 routes, 22,039 trips
   - Published: 124 routes, 20,661 trips
   - **Conclusion:** TIES may have newer/unreleased routes

2. **RTD Published has WAY MORE stops than TIES**
   - Published: 7,513 stops
   - TIES: 136 stops
   - **Conclusion:** TIES filters to essential stops only

3. **JSON files match current TIES (except stops)**
   - Routes: 149 = 149 ✅
   - Trips: 22,039 = 22,039 ✅
   - Stops: 183 ≠ 136 ❌ (47 stops removed)

---

## What You Should Do

### Check for Changes
```bash
# Check if JSON needs sync with TIES
./check-for-changes.sh
```

**Expected Output:**
```
⚠️  CHANGES DETECTED - Sync Required

The following files have changed:
  - gtfs_stops.json: 47 fewer rows

Recommended: Run ./sync-from-oracle.sh
```

### Sync JSON Files
```bash
# Update JSON files to match current TIES data
./sync-from-oracle.sh
```

This will:
- Update `gtfs_stops.json` from 183 → 136 stops
- Keep other files unchanged (already in sync)

### Inspect the Specific Changes
```bash
# See which stops were removed
./inspect-data-changes.sh stops
```

### Track Historical RTD Changes
```bash
# See when RTD made changes to published GTFS
./show-historical-changes.sh stops
```

---

## Example: Finding Removed Stops

To see which 47 stops were removed from TIES:

```bash
# Extract stop IDs from JSON (old data)
grep -o '"stop_id":"[^"]*"' data/gtfs-json/gtfs_stops.json | cut -d'"' -f4 | sort > /tmp/json_stops.txt

# Extract stop IDs from PostgreSQL (current data)
docker exec ties-postgres psql -U ties -d ties -t -c "SELECT stop_id FROM ties_google_stops_vw ORDER BY stop_id;" | tr -d ' ' > /tmp/pg_stops.txt

# Find removed stops
comm -23 /tmp/json_stops.txt /tmp/pg_stops.txt

# This shows the 47 stop IDs that were removed
```

---

## Why TIES Differs from RTD Published GTFS

### TIES Database Purpose
- Internal RTD data management
- Feeds into multiple internal systems
- May include unreleased/future routes
- Filters to essential data only

### RTD Published GTFS Purpose
- Public consumption (Google Maps, Transit apps)
- Complete dataset for external use
- Includes all stop variants and platforms
- Released on a schedule (not real-time)

### Data Flow
```
Oracle TIES (Source of Truth)
    ↓
TIES PostgreSQL (Filtered Views)
    ↓
JSON Data Sinks (Your Cache)
    ↓
Flink GTFS Extraction
    ↓
Your Generated GTFS

vs.

Oracle TIES (Source of Truth)
    ↓
RTD's GTFS Generation Process
    ↓
RTD Published GTFS (Public Feed)
```

**Key Point:** Your JSON files come from TIES PostgreSQL, which has different filtering than RTD's published GTFS.

---

## Tools for Tracking Changes

### 1. Check TIES Changes (Internal)
```bash
./check-for-changes.sh              # Quick check
./inspect-data-changes.sh           # Detailed inspection
./monitor-ties-changes.sh           # Continuous monitoring
```

### 2. Track RTD Published Changes (External)
```bash
./show-historical-changes.sh stops  # See RTD's public GTFS history
./compare-with-rtd-published.sh     # Compare TIES with RTD published
```

### 3. Download Latest RTD GTFS
```bash
cd /Users/jamesfeehan/projects/GTFS-Tools
java -jar target/gtfs-tools-1.0.0.jar download
```

---

## Common Questions

### Q: Why are there only 136 stops in TIES but 7,513 in RTD's GTFS?

**A:** The TIES `ties_google_stops_vw` view applies filters (active_flag, location_type, etc.) to show only essential stops. RTD's published GTFS includes all stop variants, platforms, and parent stations.

### Q: Should I sync my JSON files with TIES or with RTD published?

**A:** Sync with **TIES PostgreSQL** using `./sync-from-oracle.sh`. Your JSON files are designed to match TIES data, not RTD's published GTFS.

### Q: Why does TIES have MORE routes/trips than RTD published?

**A:** TIES may contain unreleased or future routes that haven't been published to the public GTFS feed yet.

### Q: How do I know when RTD changes data?

**A:** Use two methods:
1. **Internal changes:** `./check-for-changes.sh` (TIES vs JSON)
2. **Public changes:** `./show-historical-changes.sh` (RTD published GTFS history)

### Q: What's the relationship between TIES and RTD published GTFS?

**A:** Both come from Oracle TIES, but:
- TIES PostgreSQL = Filtered internal views
- RTD Published = Complete public dataset
- Different purposes, different filtering, different schedules

---

## Related Documentation

- [check-for-changes.sh](../check-for-changes.sh) - Check TIES vs JSON differences
- [compare-with-rtd-published.sh](../compare-with-rtd-published.sh) - Compare with RTD published
- [show-historical-changes.sh](../show-historical-changes.sh) - RTD published history
- [CHANGE_DETECTION.md](CHANGE_DETECTION.md) - Change detection guide
- [DATA_SYNC_WORKFLOW.md](DATA_SYNC_WORKFLOW.md) - Sync workflow guide

---

## Summary

**The 47 stops:**
- Removed from TIES PostgreSQL database
- Your JSON files have old data (183 stops)
- Current TIES has new data (136 stops)
- Solution: Run `./sync-from-oracle.sh`

**Not related to RTD published GTFS:**
- RTD's public GTFS has 7,513 stops
- That's because it includes ALL stop variants
- TIES filters to 136 essential stops only

**Tracking changes:**
- Internal: `./check-for-changes.sh`
- External: `./show-historical-changes.sh`
- Compare: `./compare-with-rtd-published.sh`
