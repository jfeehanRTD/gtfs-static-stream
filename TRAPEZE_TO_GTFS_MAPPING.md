# Trapeze → GTFS Transformation Mapping

## Overview

This document defines how to transform Trapeze scheduling data into GTFS format.

**Data Inventory (Aug25 - signid 3716):**
- 22,039 trips (matches Oct 23 GTFS!)
- 9,950 active stops
- 266 line directions (route + direction combinations)
- 646 patterns
- 28,252 stop pattern segments

## Transformation Mappings

### 1. agency.txt
**Source:** Static/Hardcoded
```
agency_id: RTD
agency_name: Regional Transportation District
agency_url: http://www.rtd-denver.com
agency_timezone: America/Denver
agency_lang: en
agency_phone: 303-299-6000
```

### 2. routes.txt
**Source:** `trapeze_master_lines` + `trapeze_lines`

**Mapping:**
```sql
SELECT DISTINCT
    CAST(ml.usershort1 AS TEXT) as route_id,        -- Route number (e.g., '15', '104')
    'RTD' as agency_id,
    CAST(ml.usershort1 AS TEXT) as route_short_name,
    ml.linename as route_long_name,                  -- "Highlands Ranch Parkway"
    CASE
        WHEN ml.linetype = 'LRT' THEN 0              -- Light Rail
        WHEN ml.linetype = 'CMT' THEN 2              -- Commuter Rail
        WHEN ml.linetype IN ('LX', 'RX', 'SX') THEN 702  -- Express Bus (extended GTFS)
        ELSE 3                                        -- Regular Bus
    END as route_type,
    'http://www.rtd-denver.com' as route_url,
    NULL as route_color,
    'FFFFFF' as route_text_color
FROM trapeze_master_lines ml
JOIN trapeze_lines l ON ml.lineid = l.lineid
WHERE l.signid = 3716  -- Aug25
AND ml.usershort1 IS NOT NULL
```

**Key Fields:**
- `usershort1` / `usershort2`: Route numbers (e.g., 15, 104, AB)
- `linetype`: Route type code
- `linename`: Route long name

### 3. trips.txt
**Source:** `trapeze_trips` + `trapeze_lines` + `trapeze_master_lines`

**Mapping:**
```sql
SELECT
    CAST(t.tripid AS TEXT) as trip_id,
    CAST(ml.usershort1 AS TEXT) as route_id,
    'WD' as service_id,                              -- Weekday (needs calendar logic)
    CAST(t.tripid AS TEXT) as trip_short_name,
    l.dirnum as direction_id,                        -- 0 or 1
    CAST(t.blocknum AS TEXT) as block_id
FROM trapeze_trips t
JOIN trapeze_lines l ON t.linedirid = l.linedirid
JOIN trapeze_master_lines ml ON l.lineid = ml.lineid
WHERE t.signid = 3716  -- Aug25
AND t.revenue = 1      -- Only revenue trips
```

**Key Fields:**
- `tripid`: Unique trip identifier
- `linedirid`: Links to trapeze_lines (route + direction)
- `blocknum`: Block assignment
- `fromtime`/`totime`: Trip start/end times (seconds since midnight)

### 4. stops.txt
**Source:** `trapeze_active_stops` (already in GTFS format!)

**Mapping:**
```sql
SELECT
    stop_id,
    stop_name,
    stop_lat,
    stop_lon,
    fare_zone as zone_id,
    station_stop as parent_station
FROM trapeze_active_stops
```

**Notes:**
- This table is already in GTFS format
- Contains 9,950 stops
- Includes lat/lon, fare zones

### 5. stop_times.txt (COMPLEX!)
**Source:** `trapeze_trips` + `trapeze_stop_pattern` + `trapeze_line_stops`

**Challenge:** Trapeze stores stops as segments (fromstopnum → tostopnum), not individual stops.

**Mapping Strategy:**
```sql
-- Step 1: Get all stop sequences for each trip
WITH trip_patterns AS (
    SELECT
        t.tripid,
        t.patternid,
        t.fromtime as trip_start_time,
        sp.sequence,
        sp.fromstopnum,
        sp.tostopnum,
        sp.distance
    FROM trapeze_trips t
    JOIN trapeze_stop_pattern sp
        ON t.patternid = sp.patternid
        AND t.linedirid = sp.linedirid
        AND t.signid = sp.signid
    WHERE t.signid = 3716
),
-- Step 2: Convert segments to individual stops
stop_sequences AS (
    SELECT
        tripid,
        sequence,
        fromstopnum as stopnum,
        distance,
        trip_start_time
    FROM trip_patterns
    UNION
    SELECT
        tripid,
        sequence + 0.5,  -- Between sequences
        tostopnum as stopnum,
        distance,
        trip_start_time
    FROM trip_patterns
)
-- Step 3: Join with stop mappings
SELECT
    CAST(ss.tripid AS TEXT) as trip_id,
    ss.sequence as stop_sequence,
    a.stop_id,
    -- Calculate arrival/departure times
    -- (need runtime calculations)
    NULL as arrival_time,
    NULL as departure_time,
    0 as pickup_type,
    0 as drop_off_type
FROM stop_sequences ss
JOIN trapeze_line_stops ls ON ss.stopnum = ls.stopnum
JOIN trapeze_active_stops a ON ls.stopid = a.stopid
ORDER BY ss.tripid, ss.sequence
```

**TODO:** Need to calculate actual arrival/departure times based on:
- `trip_start_time` (fromtime)
- Pattern runtime/distance
- Stop sequence position

### 6. calendar.txt
**Source:** Derived from trip patterns

**Strategy:**
- Analyze `trapeze_trips.fromtime` to detect weekday/weekend/Saturday patterns
- Create service_id for each pattern
- Use signup period dates for start_date/end_date

**Example:**
```sql
SELECT
    'WD' as service_id,
    1 as monday,
    1 as tuesday,
    1 as wednesday,
    1 as thursday,
    1 as friday,
    0 as saturday,
    0 as sunday,
    '20250831' as start_date,  -- From trapeze_signup_periods.fromdate
    '20260103' as end_date      -- From trapeze_signup_periods.todate
```

### 7. calendar_dates.txt
**Source:** Exceptions (if any)

**Note:** May not be needed if no service exceptions

### 8. feed_info.txt
**Source:** Static + `trapeze_signup_periods`

```sql
SELECT
    'Regional Transportation District' as feed_publisher_name,
    'http://www.rtd-denver.com' as feed_publisher_url,
    'en' as feed_lang,
    '20250831' as feed_start_date,
    '20260103' as feed_end_date,
    'Aug25' as feed_version
FROM trapeze_signup_periods
WHERE signid = 3716
```

## Implementation Plan

### Phase 1: Basic Transformation (Routes, Trips, Stops)
1. Load Trapeze JSON into PostgreSQL
2. Create SQL views for agency, routes, trips, stops, feed_info
3. Export to TIES-format JSON
4. Test with Flink extractor

### Phase 2: Stop Times (Complex)
1. Implement segment-to-stop conversion
2. Calculate arrival/departure times
3. Validate stop sequences

### Phase 3: Calendar/Service
1. Analyze trip patterns
2. Generate service_id assignments
3. Create calendar.txt

### Phase 4: Integration
1. Add fare tables (already have from TIES)
2. Full end-to-end test
3. Validation

## Key Challenges

1. **Stop Pattern Segments** - Trapeze uses from/to segments, GTFS needs individual stops
2. **Time Calculations** - Need to calculate stop times from pattern runtimes
3. **Service ID Detection** - Need to infer weekday/weekend/Saturday patterns
4. **Route Number Extraction** - usershort1/usershort2 mapping needs validation

## Next Steps

1. Create `load-trapeze-json.py` to load JSON into PostgreSQL
2. Create `trapeze-gtfs-views.sql` with transformation views
3. Create `TrapezeGTFSTransformer.java` to export transformed data
4. Test with Aug25 data
