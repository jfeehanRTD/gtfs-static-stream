-- ============================================================================
-- TIES Production Stop Query for GTFS Generation
-- ============================================================================
-- Purpose: Extract all active stops that should be published in GTFS
-- Target: Production TIES Oracle Database (requires VPN)
-- Expected Result: ~7,500 stops (matching RTD published GTFS)
--
-- Usage:
--   sqlplus TIES_USER/PASSWORD@TIES_PROD @query-ties-production-stops.sql
--
-- Output: CSV format suitable for GTFS stops.txt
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

-- Set CSV output format
ALTER SESSION SET NLS_DATE_FORMAT='YYYYMMDD';
ALTER SESSION SET NLS_NUMERIC_CHARACTERS='.,';

-- Output to file (optional - comment out for screen output)
-- SPOOL ties_production_stops.csv

PROMPT stop_id,stop_code,stop_name,stop_desc,stop_lat,stop_lon,zone_id,stop_url,location_type,parent_station,stop_timezone,wheelchair_boarding

-- ============================================================================
-- QUERY 1: Production GTFS Stops (Using Existing View)
-- ============================================================================
-- This uses TIES_GOOGLE_STOPS_VW which applies RTD's production filters
-- Expected: Should return ~7,500 stops if view is correctly configured
-- ============================================================================

SELECT
    stop_id,
    stop_code,
    stop_name,
    stop_desc,
    stop_lat,
    stop_lon,
    zone_id,
    stop_url,
    location_type,
    parent_station,
    stop_timezone,
    wheelchair_boarding
FROM TIES.TIES_GOOGLE_STOPS_VW
ORDER BY stop_id;

-- SPOOL OFF

-- ============================================================================
-- DIAGNOSTIC QUERIES
-- ============================================================================
-- Run these separately to troubleshoot if main query returns too few stops
-- ============================================================================

-- Check which runboards are being used
PROMPT
PROMPT === Diagnostic: Current Production Runboards ===
SELECT
    rb.runboard_id,
    rb.runboard_name,
    rb.runboard_type,
    rb.runboard_status,
    rb.effective_timestamp,
    rb.termination_timestamp
FROM TIES.TIES_GOOGLE_RUNBOARD tgr
JOIN TIES.TIES_RUNBOARDS rb ON rb.runboard_id = tgr.runboard_id
ORDER BY rb.runboard_id;

-- Count stops in current production runboard(s)
PROMPT
PROMPT === Diagnostic: Stop Counts by Runboard ===
SELECT
    ts.runboard_id,
    rb.runboard_name,
    COUNT(DISTINCT ts.stop_abbreviation) as unique_stops,
    COUNT(*) as total_stop_records
FROM TIES.TIES_STOPS ts
JOIN TIES.TIES_RUNBOARDS rb ON rb.runboard_id = ts.runboard_id
WHERE ts.runboard_id IN (SELECT runboard_id FROM TIES.TIES_GOOGLE_RUNBOARD)
GROUP BY ts.runboard_id, rb.runboard_name
ORDER BY ts.runboard_id;

-- Check route categories being filtered
PROMPT
PROMPT === Diagnostic: Route Categories in Production ===
SELECT
    cat.route_category,
    COUNT(DISTINCT tt.route_abbr) as route_count,
    COUNT(DISTINCT tt.trip_id) as trip_count
FROM TIES.TIES_RPT_TRIPS tt
JOIN TIES.TIES_ROUTE_TYPE_CATEGORIES_VW cat
    ON cat.runboard_id = tt.runboard_id
    AND cat.route_type = tt.route_type
WHERE tt.runboard_id IN (SELECT runboard_id FROM TIES.TIES_GOOGLE_RUNBOARD)
GROUP BY cat.route_category
ORDER BY trip_count DESC;

-- Count stops with actual trip events
PROMPT
PROMPT === Diagnostic: Stops Used in Trips ===
SELECT
    'Stops in TIES_STOPS' as category,
    COUNT(DISTINCT ts.stop_abbreviation) as stop_count
FROM TIES.TIES_STOPS ts
WHERE ts.runboard_id IN (SELECT runboard_id FROM TIES.TIES_GOOGLE_RUNBOARD)
UNION ALL
SELECT
    'Stops with trip events' as category,
    COUNT(DISTINCT ts.stop_abbreviation) as stop_count
FROM TIES.TIES_STOPS ts
WHERE ts.runboard_id IN (SELECT runboard_id FROM TIES.TIES_GOOGLE_RUNBOARD)
  AND ts.stop_id IN (
    SELECT DISTINCT tte.stop_id
    FROM TIES.TIES_TRIP_EVENTS tte
    WHERE tte.runboard_id IN (SELECT runboard_id FROM TIES.TIES_GOOGLE_RUNBOARD)
      AND tte.event_type_id = 1
  )
UNION ALL
SELECT
    'Stops in GOOGLE view' as category,
    COUNT(DISTINCT stop_id) as stop_count
FROM TIES.TIES_GOOGLE_STOPS_VW;

EXIT;
