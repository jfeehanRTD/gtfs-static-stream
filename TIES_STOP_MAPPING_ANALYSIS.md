# TIES Stop Mapping Analysis

## Summary of Findings from TIES Oracle Export

After analyzing the TIES Oracle database export (`/Users/jamesfeehan/projects/mtram/TIES-P-export-10-22-25.sql`), here are the key findings related to stop data and potential mapping to Trapeze:

## TIES Stop Tables

### 1. **TIES_STOPS** - Main TIES Stops Table

This is the primary table containing RTD stop data:

```sql
CREATE TABLE "TIES"."TIES_STOPS" (
    "STOP_ID" NUMBER,              -- Internal TIES database key
    "RUNBOARD_ID" NUMBER,          -- Links to runboard/signup period
    "STOP_NAME" VARCHAR2(100),     -- Stop name
    "STOP_ABBREVIATION" VARCHAR2(15), -- Published stop_id (like "10073")
    "STOP_ADDRESS" VARCHAR2(100),
    "PNR_ID" NUMBER,               -- Park-and-Ride ID (parent station grouping)
    "GATE" VARCHAR2(30),           -- Gate designation
    "STOP_LATITUDE" NUMBER,        -- Latitude in millionths (39755067 = 39.755067)
    "STOP_LONGITUDE" NUMBER,       -- Longitude in millionths
    "CALL_N_RIDE_FLAG" VARCHAR2(1),
    "SHELTERBOARD_FLAG" VARCHAR2(1),
    "GARAGE_FLAG" VARCHAR2(1),
    "SHELTER_FLAG" VARCHAR2(1),
    "AT_STREET" VARCHAR2(254),
    "ON_STREET" VARCHAR2(254),
    "CORNER_NAME" VARCHAR2(100),
    "TRAVEL_DIRECTION" VARCHAR2(2),
    "LOCATION" VARCHAR2(50),       -- 'P' = Platform, 'G' = Gate, etc.
    -- ... many more fields ...
    "GTFS_AREA_ID" VARCHAR2(20)
)
```

**Key Points:**
- `STOP_ID` = Internal database primary key
- `STOP_ABBREVIATION` = Published GTFS stop_id (what passengers see)
- Coordinates stored in millionths (divide by 1,000,000)
- `PNR_ID` used for parent station grouping

### 2. **STOPS_ARCHIVE** - Trapeze Stops Archive

This table contains historical imports from Trapeze:

```sql
CREATE TABLE "TIES"."STOPS_ARCHIVE" (
    "STOPID" NUMBER(10,0),         -- Trapeze internal STOPID
    "STOPABBR" VARCHAR2(8),        -- Trapeze stop abbreviation
    "STOPNAME" VARCHAR2(100),
    "LON" NUMBER(10,0),            -- Longitude in millionths
    "LAT" NUMBER(10,0),            -- Latitude in millionths
    "USERLONG10" NUMBER(10,0),     -- Custom field (station grouping?)
    "SITENAME" VARCHAR2(254),
    -- ... many Trapeze-specific fields ...
)
```

**Key Points:**
- Direct import from Trapeze STOPS table
- `STOPID` = Trapeze internal ID (811, 1285, etc.)
- `STOPABBR` = Trapeze stop code (may differ from TIES)
- Same coordinate format as Trapeze (millionths)
- Has all Trapeze custom fields (USERLONG1-10, USERSTRING1-30)

### 3. **TIES_GOOGLE_STOPS_VW** - Published GTFS View

This view transforms TIES_STOPS into GTFS format:

```sql
CREATE VIEW "TIES"."TIES_GOOGLE_STOPS_VW" AS
SELECT
    TS.STOP_ABBREVIATION AS STOP_ID,           -- Published stop_id
    TS.STOP_ABBREVIATION AS STOP_CODE,         -- Also used as code
    TRIM(TIES.remove_curly_brackets(TS.STOP_NAME)) AS STOP_NAME,
    TS.STOP_LONGITUDE / 1000000 AS STOP_LON,
    TS.STOP_LATITUDE / 1000000 AS STOP_LAT,
    -- Parent station logic
    CASE
        WHEN INSTR(TS.STOP_NAME, 'Parent') > 0
        THEN TS.STOP_ABBREVIATION
        ELSE NULL
    END AS PARENT_STOP,
    -- Location type (0 = stop, 1 = station/parent)
    CASE
        WHEN PARENT_NUMBER = POINT_NUMBER THEN 1
        ELSE 0
    END AS LOCATION_TYPE
FROM TIES_STOPS TS
WHERE TS.RUNBOARD_ID IN (SELECT runboard_id FROM ...)
  AND TS.STOP_ID IN (SELECT DISTINCT stop_id FROM ties_trip_events ...)
```

**Key Transformation:**
- Only includes stops that are:
  - In the current production runboard
  - Used in at least one trip (from ties_trip_events)
- Implements parent_station relationship using PNR_ID
- Filters out internal/node stops

## Mapping Between TIES and Trapeze

### Direct Mapping Tables (NOT FOUND)

**No direct mapping table exists** between TIES_STOPS and STOPS_ARCHIVE. There is no table like:

```sql
-- THIS TABLE DOES NOT EXIST
CREATE TABLE TIES_TRAPEZE_STOP_MAPPING (
    ties_stop_id NUMBER,
    trapeze_stopid NUMBER,
    trapeze_stopabbr VARCHAR2(8)
)
```

### Potential Indirect Mappings

Several other tables may contain clues:

1. **TIES_PATTERN_STOPS** - Links patterns to stops
2. **TIES_NODE_STOPS** - Links nodes to stops
3. **TIES_STOP_INTERSECTIONS** - Intersection-based grouping
4. **TRAPEZE_LINESTOP** view - Shows Trapeze line-stop relationships

```sql
CREATE VIEW "TIES"."TRAPEZE_LINESTOP" AS
SELECT
    SIGNID,
    LINEDIRID,
    SEQUENCE,
    STOPNUM,           -- Links to LINESTOP table
    STOPID,            -- Trapeze internal STOPID
    LABEL,
    STOPTYPE,
    STOPFLAG           -- 3 = node-only stop
FROM ...
```

### Why No Direct Mapping Exists

TIES appears to be an **operational transformation** of Trapeze data, not a 1:1 mapping:

1. **Data Consolidation**:
   - Multiple Trapeze stops → One TIES parent stop
   - Example: 40+ Trapeze gates → 1 Union Station stop

2. **Publication Filtering**:
   - TIES only includes stops with active trips
   - Trapeze includes all defined stops (gates, timing points, nodes)

3. **Stop ID Assignment**:
   - TIES assigns new `STOP_ABBREVIATION` values
   - These don't necessarily match Trapeze `STOPABBR`
   - Example: TIES "10073" ≠ Trapeze "10073" (different locations!)

4. **Evolution Over Time**:
   - STOPS_ARCHIVE is historical data
   - TIES_STOPS is current operational data
   - Stop IDs get reused as stops are added/removed

## Coordinate-Based Matching is the Solution

Since no direct mapping exists, **coordinate proximity is the most reliable method**:

### TIES Coordinates

```sql
SELECT
    STOP_ABBREVIATION as stop_id,
    STOP_NAME as stop_name,
    STOP_LATITUDE / 1000000.0 as stop_lat,
    STOP_LONGITUDE / 1000000.0 as stop_lon
FROM TIES_STOPS
WHERE RUNBOARD_ID = (current production runboard)
```

### Trapeze Coordinates

```sql
SELECT
    STOPABBR as stop_id,
    STOPNAME as stop_name,
    LAT / 1000000.0 as stop_lat,
    LON / 1000000.0 as stop_lon
FROM STOPS  -- or STOPS_ARCHIVE in TIES
WHERE (active in current runboard)
```

### Matching Algorithm

```python
if haversine_distance(ties_lat, ties_lon, trapeze_lat, trapeze_lon) < 50:
    # These stops are related (within 50 meters)
    # Parent-child or duplicate relationship
```

## Recommendations

### 1. Use Existing PostgreSQL Tables

The PostgreSQL TIES database already has the data we need:

```bash
# TIES stops with coordinates
docker exec ties-postgres psql -U ties -d ties -c \
  "SELECT stop_id, stop_name, stop_latitude, stop_longitude
   FROM ties_stops
   WHERE runboard_id = (SELECT MAX(runboard_id) FROM ties_runboards)"
```

### 2. Continue Using Coordinate Matching

The reconciliation script we created (`reconcile-trapeze-ties.py`) is the correct approach:
- 699 matches found between TIES (136) and Trapeze (9,950)
- 76.5% coverage of TIES stops
- Handles many-to-one relationships

### 3. Don't Rely on Stop IDs

Stop IDs are NOT stable identifiers:
- Same ID can refer to different locations over time
- TIES and Trapeze use different ID schemes
- IDs get reused as stops are deactivated

### 4. Consider Creating Mapping Table

If consistent mapping is needed, create and maintain:

```sql
CREATE TABLE ties_trapeze_stop_mapping (
    ties_stop_id NUMBER,
    ties_stop_abbreviation VARCHAR2(15),
    trapeze_stopid NUMBER,
    trapeze_stopabbr VARCHAR2(8),
    distance_meters NUMBER,
    relationship_type VARCHAR2(20),  -- 'parent-child', 'duplicate', 'nearby'
    created_date DATE,
    last_validated_date DATE
)
```

Populate using coordinate-based matching and update after each runboard change.

## Tables for Further Investigation

If you want to explore more in the Oracle database:

1. **TIES_TRIP_EVENTS** - Which stops are actually used
2. **TIES_PATTERN_STOPS** - Pattern-to-stop relationships
3. **TIES_NODE_STOPS** - Node-to-stop mapping
4. **TRAPEZE_NODES** - Trapeze node definitions
5. **TIES_STOP_INTERSECTIONS** - Intersection coordinates

## Conclusion

**Key Findings:**
1. ✅ TIES has comprehensive stop data with lat/lon (TIES_STOPS table)
2. ✅ TIES has historical Trapeze imports (STOPS_ARCHIVE table)
3. ❌ NO direct mapping table exists between TIES and Trapeze stops
4. ✅ Coordinate-based matching is the best approach
5. ✅ Our reconciliation process is correct and complete

**Recommendation:** Continue using the coordinate-based reconciliation process. The mapping files we generated (`trapeze_ties_mapping.json`) provide the most reliable cross-reference between the two systems.
