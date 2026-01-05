-- ============================================================================
-- TIES All Active Stops Query (Less Aggressive Filtering)
-- ============================================================================
-- Purpose: Extract ALL stops from current production runboard
-- Target: Production TIES Oracle Database (requires VPN)
-- Expected Result: All stops defined in TIES (possibly 10,000+)
--
-- This query applies MINIMAL filtering to see all available stops
-- Use this if the main view (TIES_GOOGLE_STOPS_VW) returns too few stops
--
-- Usage:
--   sqlplus TIES_USER/PASSWORD@TIES_PROD @query-ties-all-stops.sql
-- ============================================================================

SET PAGESIZE 0
SET FEEDBACK OFF
SET HEADING ON
SET LINESIZE 32000
SET TRIMSPOOL ON
SET COLSEP ','
SET ECHO OFF
SET VERIFY OFF
SET TERMOUT ON

ALTER SESSION SET NLS_DATE_FORMAT='YYYYMMDD';
ALTER SESSION SET NLS_NUMERIC_CHARACTERS='.,';

-- SPOOL ties_all_stops.csv

PROMPT stop_id,stop_code,stop_name,stop_desc,stop_lat,stop_lon,zone_id,location_type,parent_station,wheelchair_boarding

-- ============================================================================
-- QUERY: All Stops in Current Production Runboard
-- ============================================================================
-- This extracts all stops from TIES_STOPS without trip filtering
-- Useful for understanding what data is available
-- ============================================================================

WITH production_runboards AS (
    -- Get current production runboard(s)
    SELECT runboard_id, runboard_name
    FROM TIES.TIES_GOOGLE_RUNBOARD tgr
    JOIN TIES.TIES_RUNBOARDS rb ON rb.runboard_id = tgr.runboard_id
),
latest_stops AS (
    -- Get latest version of each stop (by stop_abbreviation)
    SELECT
        ts.stop_abbreviation,
        ts.stop_name,
        ts.stop_latitude,
        ts.stop_longitude,
        ts.travel_direction,
        ts.gate,
        ts.stop_address,
        ts.pnr_id,
        ts.location,
        ts.gtfs_area_id,
        ROW_NUMBER() OVER (
            PARTITION BY ts.stop_abbreviation
            ORDER BY ts.runboard_id DESC
        ) as rn
    FROM TIES.TIES_STOPS ts
    WHERE ts.runboard_id IN (SELECT runboard_id FROM production_runboards)
      AND ts.stop_latitude IS NOT NULL
      AND ts.stop_longitude IS NOT NULL
      AND ts.stop_latitude <> 0
      AND ts.stop_longitude <> 0
)
SELECT
    stop_abbreviation AS stop_id,
    stop_abbreviation AS stop_code,
    REGEXP_REPLACE(stop_name, '[{}]', '') AS stop_name,
    CASE
        WHEN LENGTH(TRIM(travel_direction)) > 0
        THEN 'Vehicles Travelling ' ||
             CASE travel_direction
                 WHEN 'N' THEN 'North'
                 WHEN 'S' THEN 'South'
                 WHEN 'E' THEN 'East'
                 WHEN 'W' THEN 'West'
                 WHEN 'NE' THEN 'Northeast'
                 WHEN 'NW' THEN 'Northwest'
                 WHEN 'SE' THEN 'Southeast'
                 WHEN 'SW' THEN 'Southwest'
                 ELSE ''
             END
        ELSE ''
    END AS stop_desc,
    ROUND(stop_latitude / 1000000, 6) AS stop_lat,
    ROUND(stop_longitude / 1000000, 6) AS stop_lon,
    gtfs_area_id AS zone_id,
    CASE
        WHEN pnr_id > 0 AND INSTR(stop_name, 'Parent') > 0 THEN 1
        ELSE 0
    END AS location_type,
    CASE
        WHEN pnr_id > 0 AND INSTR(stop_name, 'Parent') = 0
        THEN (
            SELECT DISTINCT stop_abbreviation
            FROM TIES.TIES_STOPS parent
            WHERE parent.pnr_id = latest_stops.pnr_id
              AND INSTR(parent.stop_name, 'Parent') > 0
              AND ROWNUM = 1
        )
        ELSE NULL
    END AS parent_station,
    CASE
        WHEN pnr_id > 0 AND INSTR(stop_name, 'Parent') > 0 THEN 0
        ELSE 1
    END AS wheelchair_boarding
FROM latest_stops
WHERE rn = 1
ORDER BY stop_id;

-- SPOOL OFF

-- ============================================================================
-- ALTERNATIVE QUERY: Filter by Route Categories
-- ============================================================================
-- If above returns too many stops, use this to filter by route category
-- Uncomment and run separately if needed
-- ============================================================================

/*
PROMPT
PROMPT === Alternative: Stops Filtered by Public Route Categories ===

WITH production_runboards AS (
    SELECT runboard_id FROM TIES.TIES_GOOGLE_RUNBOARD
),
public_trips AS (
    SELECT DISTINCT tt.trip_id
    FROM TIES.TIES_RPT_TRIPS tt
    JOIN TIES.TIES_ROUTE_TYPE_CATEGORIES_VW cat
        ON cat.runboard_id = tt.runboard_id
        AND cat.route_type = tt.route_type
    WHERE tt.runboard_id IN (SELECT runboard_id FROM production_runboards)
      AND cat.route_category IN (
          'PUBLIC_BUS',
          'PUBLIC_RAIL',
          'PUBLIC_LIGHT_RAIL',
          'PUBLIC_COMMUTER_RAIL',
          'DOWNTOWN_SHUTTLES'
      )
      AND tt.route_type <> '0'
),
stops_with_trips AS (
    SELECT DISTINCT ts.stop_abbreviation
    FROM TIES.TIES_STOPS ts
    WHERE ts.stop_id IN (
        SELECT DISTINCT tte.stop_id
        FROM TIES.TIES_TRIP_EVENTS tte
        WHERE tte.trip_id IN (SELECT trip_id FROM public_trips)
          AND tte.event_type_id = 1
    )
)
SELECT
    stop_abbreviation AS stop_id,
    stop_abbreviation AS stop_code,
    REGEXP_REPLACE(stop_name, '[{}]', '') AS stop_name,
    CASE
        WHEN LENGTH(TRIM(travel_direction)) > 0
        THEN 'Vehicles Travelling ' ||
             DECODE(travel_direction,
                    'N', 'North', 'S', 'South',
                    'E', 'East', 'W', 'West',
                    'NE', 'Northeast', 'NW', 'Northwest',
                    'SE', 'Southeast', 'SW', 'Southwest', '')
        ELSE ''
    END AS stop_desc,
    ROUND(stop_latitude / 1000000, 6) AS stop_lat,
    ROUND(stop_longitude / 1000000, 6) AS stop_lon,
    gtfs_area_id AS zone_id,
    0 AS location_type,
    NULL AS parent_station,
    1 AS wheelchair_boarding
FROM TIES.TIES_STOPS ts
WHERE ts.stop_abbreviation IN (SELECT stop_abbreviation FROM stops_with_trips)
  AND ts.runboard_id IN (SELECT runboard_id FROM production_runboards)
  AND ROW_NUMBER() OVER (
      PARTITION BY ts.stop_abbreviation
      ORDER BY ts.runboard_id DESC
  ) = 1
ORDER BY stop_id;
*/

EXIT;
