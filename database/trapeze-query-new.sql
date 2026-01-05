-- Improved query - save results for comparison
-- Run this when connected to VPN
-- Usage: sqlplus user/pass@trapeze @trapeze-query-new.sql > new_results.txt

SET PAGESIZE 50000
SET LINESIZE 300
SET FEEDBACK OFF
SET HEADING ON
SET TRIMSPOOL ON
SET COLSEP '|'

COLUMN stop_id FORMAT A10
COLUMN stop_name FORMAT A50
COLUMN stop_lon FORMAT 999.999999
COLUMN stop_lat FORMAT 999.999999
COLUMN fare_zone FORMAT A20
COLUMN station_stop FORMAT A10
COLUMN station_stop_name FORMAT A50
COLUMN travel_direction FORMAT A20

SPOOL new_results.txt

-- Active stops: stops assigned to patterns with at least one trip in current production runboard
-- Jonathan Wade, 10/24/2025
-- Optimized version

WITH
-- Reconstruct full stop sequence from pattern segments
pattern_stops AS (
    SELECT DISTINCT
        sp.linedirid,
        sp.signid,
        sp.patternid,
        sp.fromstopnum AS stopnum
    FROM stoppattern sp
    INNER JOIN signupperiods sup ON sup.signid = sp.signid
    WHERE sp.sequence = 1
        AND sup.signupname = 'Aug25'

    UNION

    SELECT DISTINCT
        sp.linedirid,
        sp.signid,
        sp.patternid,
        sp.tostopnum AS stopnum
    FROM stoppattern sp
    INNER JOIN signupperiods sup ON sup.signid = sp.signid
    WHERE sup.signupname = 'Aug25'
),

-- Parent/station stops
station_stops AS (
    SELECT
        userlong10,
        stopabbr,
        stopname
    FROM stops
    WHERE stopname LIKE '{Par%'
),

-- Active patterns with trips (pre-filter to reduce join size)
active_patterns AS (
    SELECT DISTINCT
        t.signid,
        t.linedirid,
        t.patternid
    FROM trips t
    INNER JOIN signupperiods sup ON sup.signid = t.signid
    INNER JOIN line l ON t.linedirid = l.linedirid
    INNER JOIN masterline ml ON l.lineid = ml.lineid
    WHERE sup.signupname = 'Aug25'
        AND ml.lineabbr NOT IN ('WEST', 'NRTH', 'SOUT', 'PEGA', 'bert', 'SHUZ')
)

SELECT DISTINCT
    s.stopabbr AS stop_id,
    s.stopname AS stop_name,
    s.lon / 1000000.0 AS stop_lon,
    s.lat / 1000000.0 AS stop_lat,
    CASE
        WHEN s.sitename IS NULL THEN 'local_fare_zone'
        WHEN s.sitename = 'denver_bustang' THEN 'local_fare_zone'
        ELSE s.sitename
    END AS fare_zone,
    station.stopabbr AS station_stop,
    station.stopname AS station_stop_name,
    '' AS stop_address,
    s.userstring3 AS travel_direction
FROM pattern_stops ps
INNER JOIN active_patterns ap
    ON ps.signid = ap.signid
    AND ps.linedirid = ap.linedirid
    AND ps.patternid = ap.patternid
INNER JOIN linestop ls
    ON ps.stopnum = ls.stopnum
    AND ps.signid = ls.signid
    AND ps.linedirid = ls.linedirid
INNER JOIN stops s
    ON ls.stopid = s.stopid
LEFT JOIN station_stops station
    ON s.userlong10 = station.userlong10
-- Exclude node-only stops (stopflag = 3)
WHERE NOT EXISTS (
    SELECT 1
    FROM stoppatternflags spf
    WHERE spf.patternid = ps.patternid
        AND spf.stopnum = ps.stopnum
        AND spf.stopflag = 3
)
ORDER BY stop_id;

SELECT '--- SUMMARY ---' FROM DUAL;
SELECT COUNT(*) as total_stops FROM (
    WITH
    pattern_stops AS (
        SELECT DISTINCT sp.linedirid, sp.signid, sp.patternid, sp.fromstopnum AS stopnum
        FROM stoppattern sp
        INNER JOIN signupperiods sup ON sup.signid = sp.signid
        WHERE sp.sequence = 1 AND sup.signupname = 'Aug25'
        UNION
        SELECT DISTINCT sp.linedirid, sp.signid, sp.patternid, sp.tostopnum AS stopnum
        FROM stoppattern sp
        INNER JOIN signupperiods sup ON sup.signid = sp.signid
        WHERE sup.signupname = 'Aug25'
    ),
    station_stops AS (
        SELECT userlong10, stopabbr, stopname
        FROM stops WHERE stopname LIKE '{Par%'
    ),
    active_patterns AS (
        SELECT DISTINCT t.signid, t.linedirid, t.patternid
        FROM trips t
        INNER JOIN signupperiods sup ON sup.signid = t.signid
        INNER JOIN line l ON t.linedirid = l.linedirid
        INNER JOIN masterline ml ON l.lineid = ml.lineid
        WHERE sup.signupname = 'Aug25'
            AND ml.lineabbr NOT IN ('WEST', 'NRTH', 'SOUT', 'PEGA', 'bert', 'SHUZ')
    )
    SELECT DISTINCT s.stopabbr
    FROM pattern_stops ps
    INNER JOIN active_patterns ap
        ON ps.signid = ap.signid AND ps.linedirid = ap.linedirid AND ps.patternid = ap.patternid
    INNER JOIN linestop ls
        ON ps.stopnum = ls.stopnum AND ps.signid = ls.signid AND ps.linedirid = ls.linedirid
    INNER JOIN stops s ON ls.stopid = s.stopid
    LEFT JOIN station_stops station ON s.userlong10 = station.userlong10
    WHERE NOT EXISTS (
        SELECT 1 FROM stoppatternflags spf
        WHERE spf.patternid = ps.patternid AND spf.stopnum = ps.stopnum AND spf.stopflag = 3
    )
);

SPOOL OFF
EXIT;
