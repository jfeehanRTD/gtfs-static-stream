# Oracle TIES Query Guide: Extracting Full Stop List

## Overview

This guide explains how to query the production TIES Oracle database to extract the complete list of active stops that should be published in GTFS (expected: ~7,500 stops).

**Problem:** Our local TIES PostgreSQL database only has 136 stops (1.8% of published data).

**Solution:** Query the production Oracle TIES database directly to get the full dataset.

## Prerequisites

### 1. VPN Connection

You **must** be connected to RTD's VPN to access the Oracle database:

```bash
# Test VPN connection
ping ep02-scan.rtd-denver.com
```

**Important:** Claude Code cannot run while VPN is connected. You'll need to:
1. Connect VPN
2. Run queries
3. Disconnect VPN
4. Resume working with Claude Code

### 2. Oracle Instant Client

Install Oracle SQL*Plus client:

```bash
# macOS
brew install --cask oracle-instantclient-sqlplus

# Verify installation
sqlplus -version
```

### 3. Oracle Credentials

Create `~/ties-oracle-config.sh` with your credentials:

```bash
export TIES_ORACLE_USER="your_username"
export TIES_ORACLE_PASSWORD="your_password"
export TIES_ORACLE_HOST="ep02-scan.rtd-denver.com"
export TIES_ORACLE_PORT="1521"
export TIES_ORACLE_SID="MMSP"
```

Then load it:

```bash
source ~/ties-oracle-config.sh
```

## Quick Start

### Option 1: Shell Script (Recommended)

```bash
# Extract production stops using TIES_GOOGLE_STOPS_VW
./query-oracle-ties-stops.sh production

# Expected output: ~7,500 stops in data/oracle-ties-exports/
```

### Option 2: Direct SQL*Plus

```bash
# Load credentials
source ~/ties-oracle-config.sh

# Run query
sqlplus -S "${TIES_ORACLE_USER}/${TIES_ORACLE_PASSWORD}@//${TIES_ORACLE_HOST}:${TIES_ORACLE_PORT}/${TIES_ORACLE_SID}" @query-ties-production-stops.sql
```

## Query Modes

### 1. Production Mode (Default)

Uses RTD's official `TIES_GOOGLE_STOPS_VW` view with all production filters.

**Expected Result:** ~7,500 stops (matching RTD's published GTFS)

```bash
./query-oracle-ties-stops.sh production
```

**What this queries:**
- Stops from current production runboard(s)
- Filtered to stops used in public trips
- Excludes internal/node stops
- Applies route category filters (PUBLIC_BUS, PUBLIC_RAIL, etc.)

**Output:** `data/oracle-ties-exports/ties_production_stops_YYYYMMDD-HHMMSS.csv`

### 2. All Stops Mode

Extracts ALL stops from current production runboard with minimal filtering.

**Expected Result:** 10,000+ stops (includes internal stops)

```bash
./query-oracle-ties-stops.sh all
```

**What this queries:**
- All stops in TIES_STOPS table
- From current production runboard
- Only requires valid coordinates
- No trip/route filtering

**Use this if:** Production mode returns too few stops and you want to see what's available.

**Output:** `data/oracle-ties-exports/ties_all_stops_YYYYMMDD-HHMMSS.csv`

### 3. Diagnostics Mode

Runs diagnostic queries to troubleshoot filtering issues.

```bash
./query-oracle-ties-stops.sh diagnostics
```

**Shows:**
1. Current production runboard(s) configured
2. Stop counts by runboard
3. Stops at different filter levels
4. Route categories in production
5. Comparison of filter impacts

**Use this if:** Stop counts don't match expectations.

## Understanding TIES_GOOGLE_STOPS_VW

This view is RTD's official production GTFS stop filter. Here's how it works:

### Filtering Logic

```sql
-- 1. Start with current production runboard(s)
FROM TIES_GOOGLE_RUNBOARD  -- Which runboard(s) to publish

-- 2. Get stops from those runboards
FROM TIES_STOPS
WHERE runboard_id IN (production runboards)

-- 3. Filter to stops used in trips
AND stop_id IN (
    SELECT DISTINCT stop_id
    FROM TIES_TRIP_EVENTS
    WHERE event_type_id = 1  -- Actual stop events
)

-- 4. Filter trips by route category
AND trip_id IN (
    SELECT trip_id
    FROM TIES_RPT_TRIPS
    WHERE route_category IN (
        'PUBLIC_BUS',
        'PUBLIC_RAIL',
        'PUBLIC_LIGHT_RAIL',
        'PUBLIC_COMMUTER_RAIL',
        'DOWNTOWN_SHUTTLES'
    )
    AND route_type <> '0'  -- Exclude type 0
)

-- 5. Deduplicate and format
SELECT DISTINCT stop_abbreviation as stop_id, ...
```

### Key Filters Explained

**Filter 1: Production Runboards**
- Only includes runboards in `TIES_GOOGLE_RUNBOARD` table
- This controls which signup periods are published
- **Issue:** If this table is empty or outdated, you get 0 stops

**Filter 2: Stops with Trip Events**
- Only stops that appear in `TIES_TRIP_EVENTS`
- Ensures stop is actually served by at least one trip
- **Issue:** If trips aren't loaded, you get 0 stops

**Filter 3: Route Categories**
- Filters to public-facing routes only
- Excludes internal/training/special routes
- **Issue:** If route categorization is wrong, stops may be excluded

**Filter 4: Deduplication**
- Takes latest version if stop appears in multiple runboards
- Uses `DISTINCT` to prevent duplicates

## Troubleshooting

### Problem: Query Returns 0 Stops

**Likely Cause:** `TIES_GOOGLE_RUNBOARD` table is empty or incorrect.

**Diagnosis:**
```bash
./query-oracle-ties-stops.sh diagnostics
```

Look for "Current Production Runboards" section. If empty, the table needs to be populated.

**Solution:** Ask RTD data team to verify `TIES_GOOGLE_RUNBOARD` table contains current production runboard ID.

### Problem: Query Returns Only 136 Stops

**Likely Cause:** Your local PostgreSQL database issue (expected behavior).

**This is why we're querying Oracle production!**

Run the production query against Oracle:
```bash
./query-oracle-ties-stops.sh production
```

If Oracle also returns 136, then:
1. Check which runboard is configured (diagnostics mode)
2. Verify route categories (diagnostics mode)
3. Check if all trips were migrated

### Problem: Query Returns 10,000+ Stops

**Likely Cause:** You ran "all stops" mode, which includes internal stops.

**This is normal.** Filter them down:
1. Use production mode instead
2. Or apply post-processing to filter to public stops only

### Problem: VPN Connection Issues

**Error:** "Cannot reach ep02-scan.rtd-denver.com"

**Solution:**
1. Connect to RTD VPN
2. Verify: `ping ep02-scan.rtd-denver.com`
3. Check firewall settings
4. Try from RTD office network

### Problem: Oracle Authentication Failed

**Error:** "ORA-01017: invalid username/password"

**Solution:**
1. Verify credentials in `~/ties-oracle-config.sh`
2. Check if password contains special characters (escape them)
3. Confirm account has TIES database access
4. Try connecting with SQL Developer first

## Expected Results

### Successful Production Query

```
╔══════════════════════════════════════════════════════════════╗
║  Query Complete                                              ║
╚══════════════════════════════════════════════════════════════╝

✅ Success! Extracted 7,512 stops

Output: data/oracle-ties-exports/ties_production_stops_20251027-143022.csv

Sample (first 5 stops):
stop_id,stop_code,stop_name,stop_desc,stop_lat,stop_lon,...
10437,10437,W 1st Ave & Harlan St,Vehicles Travelling West,39.718635,-105.062317,...
26199,26199,Nine Mile Station Gate J,Vehicles Travelling Southwest,39.657746,-104.846604,...
```

### Successful Diagnostics

```
============================================
Current Production Runboards
============================================
RUNBOARD_ID  RUNBOARD_NAME  RUNBOARD_TYPE  RUNBOARD_STATUS  EFFECTIVE_DATE  TERMINATION_DATE
-----------  -------------  -------------  ---------------  --------------  ----------------
      35573  Aug25          PRODUCTION     PRODUCTION       2025-08-25      2025-12-20

============================================
Stop Counts by Runboard
============================================
RUNBOARD_ID  RUNBOARD_NAME  UNIQUE_STOPS  TOTAL_RECORDS
-----------  -------------  ------------  -------------
      35573  Aug25                 7,512         15,234

============================================
Stops in Production GTFS View
============================================
UNIQUE_STOPS  TOTAL_RECORDS
------------  -------------
       7,512          7,512

✅ This means the view is working correctly!
```

## Post-Query Workflow

Once you have the full stop list:

### 1. Review the Data

```bash
# Count stops
wc -l data/oracle-ties-exports/ties_production_stops_*.csv

# View sample
head -20 data/oracle-ties-exports/ties_production_stops_*.csv

# Check for issues
grep -c "NULL" data/oracle-ties-exports/ties_production_stops_*.csv
```

### 2. Compare with RTD Published

```bash
# Download current RTD GTFS
curl -L -o /tmp/rtd_gtfs.zip "https://www.rtd-denver.com/files/gtfs/google_transit.zip"
unzip /tmp/rtd_gtfs.zip -d /tmp/rtd_gtfs

# Compare stop IDs
cut -d',' -f1 data/oracle-ties-exports/ties_production_stops_*.csv | sort > /tmp/oracle_stops.txt
cut -d',' -f1 /tmp/rtd_gtfs/stops.txt | tail -n +2 | sort > /tmp/rtd_stops.txt

# Find differences
comm -12 /tmp/oracle_stops.txt /tmp/rtd_stops.txt | wc -l  # Matching stops
comm -23 /tmp/oracle_stops.txt /tmp/rtd_stops.txt | wc -l  # Only in Oracle
comm -13 /tmp/oracle_stops.txt /tmp/rtd_stops.txt | wc -l  # Only in RTD
```

**Expected Result:** High match rate (95%+) with RTD published stops.

### 3. Convert to JSON

```bash
# Convert CSV to JSON for Flink pipeline
python3 <<EOF
import csv
import json

stops = []
with open('data/oracle-ties-exports/ties_production_stops_*.csv', 'r') as f:
    reader = csv.DictReader(f)
    for row in reader:
        stops.append(row)

with open('data/gtfs-json/gtfs_stops.json', 'w') as f:
    json.dump(stops, f, indent=2)

print(f"✓ Converted {len(stops)} stops to JSON")
EOF
```

### 4. Update TIES PostgreSQL (Optional)

If you want to update your local TIES database:

```bash
# Load new stops into PostgreSQL
docker exec -i ties-postgres psql -U ties -d ties <<EOF
TRUNCATE ties_stops;

COPY ties_stops (
    stop_abbreviation, stop_name, stop_latitude, stop_longitude, ...
)
FROM STDIN WITH CSV HEADER;
$(cat data/oracle-ties-exports/ties_production_stops_*.csv)
\.
EOF
```

### 5. Regenerate GTFS

```bash
# Re-export to JSON
./database/export-to-json.sh

# Run Flink extraction
./flink-extract.sh

# Validate output
./validate-gtfs.sh output/gtfs/$(date +%Y-%m-%d)/gtfs.zip
```

## SQL Query Files

### query-ties-production-stops.sql

**Purpose:** Extract production stops using official TIES_GOOGLE_STOPS_VW

**Usage:**
```bash
sqlplus user/pass@host @query-ties-production-stops.sql
```

**Key Features:**
- Uses RTD's production view
- Includes all GTFS stop fields
- Diagnostic queries included
- CSV output format

### query-ties-all-stops.sql

**Purpose:** Extract all stops with minimal filtering

**Usage:**
```bash
sqlplus user/pass@host @query-ties-all-stops.sql
```

**Key Features:**
- Direct TIES_STOPS query
- Only coordinate validation
- No trip/route filtering
- Useful for debugging

### query-oracle-ties-stops.sh

**Purpose:** Shell wrapper for easy execution

**Usage:**
```bash
./query-oracle-ties-stops.sh [production|all|diagnostics]
```

**Key Features:**
- Automatic credential loading
- VPN connection check
- Output management
- Error handling
- Sample data display

## Common Issues

### Issue: "ORA-00942: table or view does not exist"

**Cause:** View TIES_GOOGLE_STOPS_VW doesn't exist in Oracle.

**Solution:**
1. Check if you're connecting to correct database
2. Verify your user has SELECT privileges
3. Try querying TIES_STOPS directly (all stops mode)

### Issue: "ORA-12154: TNS:could not resolve the connect identifier"

**Cause:** Oracle connection string is malformed.

**Solution:**
```bash
# Verify format
echo $TIES_ORACLE_HOST  # Should be: ep02-scan.rtd-denver.com
echo $TIES_ORACLE_PORT  # Should be: 1521
echo $TIES_ORACLE_SID   # Should be: MMSP

# Test connection
sqlplus "${TIES_ORACLE_USER}/${TIES_ORACLE_PASSWORD}@//${TIES_ORACLE_HOST}:${TIES_ORACLE_PORT}/${TIES_ORACLE_SID}"
```

### Issue: Query is Very Slow

**Cause:** Large dataset, complex view, or network latency.

**Solutions:**
1. Add WHERE clause to limit by runboard
2. Use simpler query (all stops mode)
3. Run during off-peak hours
4. Export to file with SPOOL instead of screen output

## Security Notes

**Credentials:**
- Never commit `~/ties-oracle-config.sh` to git
- Use environment variables for credentials
- Don't share credentials in code or documentation

**VPN:**
- Always disconnect VPN when not querying Oracle
- Claude Code requires VPN to be disconnected
- Use separate terminal session for Oracle queries

**Data:**
- Production stop data is not sensitive
- But don't expose Oracle credentials
- Keep exports in gitignored directories

## Next Steps

1. **Connect VPN** and run production query
2. **Review results** - verify ~7,500 stops
3. **Compare with RTD published** - confirm alignment
4. **Convert to JSON** - integrate with Flink pipeline
5. **Regenerate GTFS** - test with full stop list
6. **Validate output** - ensure 7,500 stops in final GTFS

## Resources

- **Oracle TIES Export:** `~/projects/mtram/TIES-P-export-10-22-25.sql`
- **Stop Comparison Report:** `STOP_COUNT_COMPARISON.md`
- **TIES Migration Guide:** `TIES_MIGRATION_GUIDE.md`
- **Oracle VPN Setup:** `ORACLE_VPN_SETUP.md`

## Support

For issues with:
- **VPN access:** Contact RTD IT
- **Oracle credentials:** Contact RTD data team
- **Query results:** Review diagnostics mode output
- **Data discrepancies:** Compare with RTD published GTFS
