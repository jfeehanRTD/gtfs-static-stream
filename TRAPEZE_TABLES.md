# Trapeze Oracle Tables Reference

Complete list of Oracle Trapeze tables needed for GTFS generation and their PostgreSQL mappings.

## Overview

The Trapeze pipeline extracts **9 core tables** from Oracle Trapeze database. These tables contain all scheduling data needed for transit operations and GTFS feed generation.

## Oracle Source Tables

### Required Tables (9)

| # | Oracle Table | Rows (Est.) | Purpose | Primary Keys |
|---|-------------|-------------|---------|--------------|
| 1 | STOPS | ~2,000 | Physical stop locations | STOPID |
| 2 | STOPPATTERN | ~10,000 | Stop sequences per pattern | PATTERNID, LINEDIRID, SIGNID, SEQUENCE |
| 3 | STOPPATTERNFLAGS | ~2,000 | Stop flags (node-only, etc.) | PATTERNID, STOPNUM, STOPFLAG |
| 4 | LINESTOP | ~50,000 | Links stops to routes | LINEDIRID, SIGNID, STOPNUM |
| 5 | TRIPS | ~20,000 | Individual trip instances | TRIPID |
| 6 | LINE | ~200 | Route directions | LINEDIRID |
| 7 | MASTERLINE | ~100 | Routes/Lines | LINEID |
| 8 | MASTERPATTERN | ~500 | Pattern definitions | PATTERNID |
| 9 | SIGNUPPERIODS | ~1,000 | Runboard metadata | SIGNID |

### Table Details

#### 1. STOPS
**Purpose:** Physical stop locations with coordinates and attributes

**Key Columns:**
- `STOPID` - Internal stop identifier
- `STOPNUM` - Stop number (used in patterns)
- `STOPABBR` - Public stop abbreviation (becomes GTFS stop_id)
- `STOPNAME` - Stop name
- `LAT` / `LON` - Coordinates (stored as integers, divide by 1,000,000)
- `SITENAME` - Fare zone identifier
- `USERLONG10` - Links to parent/station stops
- `USERSTRING3` - Travel direction

**Notes:**
- Coordinates stored as integers (e.g., lat=39750000 → 39.75°)
- Station stops have `STOPNAME` starting with `{Par`
- Not all stops are active - pipeline filters to active stops only

#### 2. STOPPATTERN
**Purpose:** Defines stop sequences for each pattern (stored as segments)

**Key Columns:**
- `PATTERNID` - Pattern identifier
- `LINEDIRID` - Line direction identifier
- `SIGNID` - Runboard identifier
- `SEQUENCE` - Order in pattern (1, 2, 3...)
- `FROMSTOPNUM` - Starting stop of segment
- `TOSTOPNUM` - Ending stop of segment
- `DISTANCE` - Segment distance
- `RUNTIME` - Segment runtime

**Notes:**
- Stops stored as segments (from/to) not individual stops
- First segment (SEQUENCE=1) uses FROMSTOPNUM
- All segments use TOSTOPNUM
- Pipeline reconstructs full stop list from segments

#### 3. STOPPATTERNFLAGS
**Purpose:** Flags for stops on patterns (e.g., node-only stops)

**Key Columns:**
- `PATTERNID` - Pattern identifier
- `STOPNUM` - Stop number
- `STOPFLAG` - Flag value

**Flag Values:**
- `3` = Node-only stop (not for passengers) - **EXCLUDED by pipeline**
- Other values = Various operational flags

**Notes:**
- Not all stops have flags (sparse table)
- Pipeline uses `NOT EXISTS` to exclude stopflag=3

#### 4. LINESTOP
**Purpose:** Links stops to routes/lines, maps stopnum to stopid

**Key Columns:**
- `LINEDIRID` - Line direction identifier
- `SIGNID` - Runboard identifier
- `STOPNUM` - Stop number (internal reference)
- `STOPID` - Stop ID (links to STOPS table)
- `SEQUENCE` - Order on line

**Notes:**
- Critical mapping table: STOPNUM → STOPID
- Filtered by runboard (SIGNID)

#### 5. TRIPS
**Purpose:** Individual trip instances

**Key Columns:**
- `TRIPID` - Unique trip identifier
- `LINEDIRID` - Line direction
- `PATTERNID` - Pattern used
- `SIGNID` - Runboard identifier
- `SERVICETYPEID` - Service calendar reference
- `BLOCKID` - Block identifier
- `STARTTIME` - Trip start (seconds since midnight)
- `ENDTIME` - Trip end (seconds since midnight)

**Notes:**
- Links LINE, PATTERN, and SIGNUPPERIOD
- Filtered by runboard and active patterns

#### 6. LINE
**Purpose:** Route directions (e.g., Route 15 Northbound)

**Key Columns:**
- `LINEDIRID` - Unique line direction identifier
- `LINEID` - Parent line reference (to MASTERLINE)
- `DIRECTIONCODE` - Direction code (N, S, E, W, etc.)
- `DIRECTIONNAME` - Direction name

**Notes:**
- LINE = MASTERLINE + DIRECTION
- Each MASTERLINE typically has 2 LINEs (inbound/outbound)

#### 7. MASTERLINE
**Purpose:** Routes/Lines (e.g., Route 15, Route AB)

**Key Columns:**
- `LINEID` - Unique line identifier
- `LINEABBR` - Route abbreviation (15, AB, FF1, etc.)
- `LINENAME` - Route name
- `ROUTETYPE` - GTFS route type

**Notes:**
- Pipeline **EXCLUDES** Bustang routes: WEST, NRTH, SOUT, PEGA, bert, SHUZ
- Parent of LINE (one-to-many relationship)

#### 8. MASTERPATTERN
**Purpose:** Pattern definitions (route variants)

**Key Columns:**
- `PATTERNID` - Unique pattern identifier
- `LINEID` - Parent line reference
- `PATTERNNAME` - Pattern name
- `PATTERNDESC` - Pattern description

**Notes:**
- One LINE can have multiple PATTERNs
- Patterns define different stop sequences for same route

#### 9. SIGNUPPERIODS
**Purpose:** Runboard metadata (e.g., Aug25, Oct25)

**Key Columns:**
- `SIGNID` - Unique signup identifier
- `SIGNUPNAME` - Runboard name (Aug25, Oct25, etc.)
- `SIGNUPTYPE` - Type (PRODUCTION, TEST, etc.)
- `STARTDATE` - Effective start date
- `ENDDATE` - Effective end date

**Notes:**
- Pipeline can auto-detect latest PRODUCTION runboard
- Format: MonthYY (e.g., Aug25 = August 2025)

## Oracle to PostgreSQL Mapping

| Oracle Table | PostgreSQL Table | Transformation |
|-------------|------------------|----------------|
| STOPS | trapeze_active_stops | ✏️ **Filtered & Transformed** via complex query |
| STOPPATTERN | trapeze_stop_pattern | ✓ Direct export (filtered by runboard) |
| STOPPATTERNFLAGS | trapeze_stop_pattern_flags | ✓ Direct export (filtered by patterns in use) |
| LINESTOP | trapeze_line_stops | ✓ Direct export (filtered by runboard) |
| TRIPS | trapeze_trips | ✓ Direct export (filtered by runboard) |
| LINE | trapeze_lines | ✓ Direct export (filtered by runboard + active routes) |
| MASTERLINE | trapeze_master_lines | ✏️ **Filtered** (excludes Bustang routes) |
| MASTERPATTERN | trapeze_master_patterns | ✓ Direct export (filtered by runboard) |
| SIGNUPPERIODS | trapeze_signup_periods | ✓ Direct export (specific runboard or latest) |

### Legend
- ✓ = Direct table export with WHERE filters
- ✏️ = Complex query or significant transformation

## Data Flow Diagram

```
Oracle Trapeze Database
├─ SIGNUPPERIODS (Runboard: Aug25)
│  └─ signid = 12345
│
├─ MASTERLINE (Routes)
│  ├─ lineid=1, lineabbr='15'  ✓ Included
│  └─ lineid=99, lineabbr='WEST' ✗ Excluded (Bustang)
│
├─ LINE (Route Directions)
│  ├─ linedirid=10, lineid=1, direction='N'
│  └─ linedirid=11, lineid=1, direction='S'
│
├─ MASTERPATTERN (Variants)
│  ├─ patternid=100, lineid=1
│  └─ patternid=101, lineid=1
│
├─ TRIPS (Trip Instances)
│  └─ tripid=5000, linedirid=10, patternid=100, signid=12345
│
├─ STOPPATTERN (Stop Sequences)
│  ├─ patternid=100, sequence=1, fromstopnum=1, tostopnum=2
│  └─ patternid=100, sequence=2, fromstopnum=2, tostopnum=3
│
├─ STOPPATTERNFLAGS (Flags)
│  └─ patternid=100, stopnum=2, stopflag=3 ✗ Excluded (node-only)
│
├─ LINESTOP (Stop-Route Links)
│  └─ linedirid=10, stopnum=1, stopid=1001, signid=12345
│
└─ STOPS (Physical Stops)
   ├─ stopid=1001, stopnum=1, stopabbr='16TH', lat=39750000
   └─ stopid=1002, stopnum=2, stopabbr='CIVIC'
      ↓
   [Complex Active Stops Query]
      ↓
PostgreSQL: trapeze_active_stops
   └─ Only stops with trips, not node-only, in current runboard
```

## Active Stops Query Logic

The `trapeze_active_stops` table is **NOT** a direct export of the STOPS table. Instead, it's the result of a complex query that:

### Joins These Tables:
1. STOPPATTERN → Get stop sequences
2. SIGNUPPERIODS → Filter by runboard
3. TRIPS → Require at least one trip
4. LINE → Join to routes
5. MASTERLINE → Filter out Bustang routes
6. LINESTOP → Map stopnum to stopid
7. STOPS → Get stop details
8. STOPPATTERNFLAGS → Exclude node-only stops

### Filters Applied:
- ✓ Stop is in a pattern that has trips
- ✓ Pattern is for specified runboard (e.g., Aug25)
- ✓ Route is NOT a Bustang route
- ✗ Stop is NOT flagged as node-only (stopflag=3)

### Result:
Only **active passenger stops** for current runboard (~500 stops instead of 2,000 total stops)

**Query Location:** `TrapezeSourceConnector.buildActiveStopsQuery()` in src/main/java/com/rtd/gtfs/trapeze/TrapezeSourceConnector.java:255

## Export Methods

### Method 1: Using Pipeline (Recommended)
```bash
# Extract all tables to JSON
./trapeze-extract.sh Aug25

# Or to PostgreSQL
./trapeze-migrate.sh Aug25
```

### Method 2: Direct Oracle Export (Manual)
```sql
-- Example: Export MASTERLINE table
SELECT *
FROM MASTERLINE
WHERE lineabbr NOT IN ('WEST', 'NRTH', 'SOUT', 'PEGA', 'bert', 'SHUZ');

-- Export TRIPS for specific runboard
SELECT *
FROM TRIPS
WHERE signid = (
    SELECT signid FROM SIGNUPPERIODS
    WHERE signupname = 'Aug25'
);
```

### Method 3: Oracle Data Pump
```bash
# Export specific tables
expdp trapeze_user/password \
  tables=STOPS,STOPPATTERN,TRIPS,MASTERLINE \
  directory=DATA_PUMP_DIR \
  dumpfile=trapeze_export.dmp
```

## PostgreSQL Schema Setup

### Create Tables
```bash
# Create empty schema
docker exec -i trapeze-postgres psql -U trapeze -d trapeze < database/trapeze-schema.sql
```

### Load Data
```bash
# Option 1: Use pipeline (recommended)
./trapeze-migrate.sh Aug25

# Option 2: Manual load from CSV
docker exec -i trapeze-postgres psql -U trapeze -d trapeze << EOF
\copy trapeze_master_lines FROM 'masterline.csv' CSV HEADER;
\copy trapeze_trips FROM 'trips.csv' CSV HEADER;
EOF
```

## Verification Queries

### Check Row Counts
```sql
-- PostgreSQL
SELECT
    'trapeze_active_stops' as table_name,
    COUNT(*) as row_count
FROM trapeze_active_stops
UNION ALL
SELECT 'trapeze_trips', COUNT(*) FROM trapeze_trips
UNION ALL
SELECT 'trapeze_stop_pattern', COUNT(*) FROM trapeze_stop_pattern
ORDER BY 1;
```

### Compare with Oracle
```sql
-- Oracle: Count trips for Aug25
SELECT COUNT(*)
FROM TRIPS t
JOIN SIGNUPPERIODS sp ON t.signid = sp.signid
WHERE sp.signupname = 'Aug25';

-- PostgreSQL: Count trips
SELECT COUNT(*) FROM trapeze_trips;

-- Should match!
```

## Typical Row Counts

Based on RTD's typical data volume for one runboard:

| Table | Oracle (All) | PostgreSQL (One Runboard) |
|-------|-------------|---------------------------|
| STOPS | ~2,000 | ~500 (active only) |
| STOPPATTERN | ~500,000 | ~10,000 |
| STOPPATTERNFLAGS | ~50,000 | ~2,000 |
| LINESTOP | ~2,000,000 | ~50,000 |
| TRIPS | ~1,000,000 | ~20,000 |
| LINE | ~1,000 | ~200 |
| MASTERLINE | ~150 | ~100 (excludes Bustang) |
| MASTERPATTERN | ~5,000 | ~500 |
| SIGNUPPERIODS | ~1,000 | ~1 (or ~10 if recent) |
| **Total** | **~3.5M rows** | **~83K rows** |

**Note:** Oracle contains historical data for all runboards. PostgreSQL export is filtered to one runboard.

## Next Steps

1. **Create Schema:**
   ```bash
   docker exec -i trapeze-postgres psql -U trapeze -d trapeze < database/trapeze-schema.sql
   ```

2. **Run Migration:**
   ```bash
   # Connect VPN first
   ./trapeze-migrate.sh Aug25
   ```

3. **Verify Data:**
   ```bash
   docker exec trapeze-postgres psql -U trapeze -d trapeze -c "
   SELECT tablename, pg_size_pretty(pg_total_relation_size('public.'||tablename))
   FROM pg_tables
   WHERE tablename LIKE 'trapeze_%';"
   ```

## Related Documentation

- **PostgreSQL Schema:** `database/trapeze-schema.sql`
- **Pipeline Guide:** `TRAPEZE_PIPELINE.md`
- **Query Testing:** `database/TRAPEZE_QUERY_TESTING.md`
- **Source Code:** `src/main/java/com/rtd/gtfs/trapeze/TrapezeSourceConnector.java`
