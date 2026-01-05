-- Original query - save results for comparison
-- Run this when connected to VPN
-- Usage: sqlplus user/pass@trapeze @trapeze-query-old.sql > old_results.txt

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

SPOOL old_results.txt

--For this query, I will define an active stop as a stop that is assigned to a pattern where at least one trip on that pattern exists in the current production runboard.
--Jonathan Wade, 10/24/2025
WITH table_a AS (
-- this is needed because stops are stored at the begging and ends of segments in trapeze, so this gets the first stopnum, called the fromstopnum for the first record in the sequende
--and then gets the tostopnum for all other segments to get the full set of stops used on a pattern. Rearranging this stoppattern data for this query makes everything else much simpler
SELECT
    sp.linedirid,
    sp.signid,
    sp.patternid,
    sp.fromstopnum stopnum,
    sp.sequence
FROM
    stoppattern sp,
    signupperiods sup
WHERE
    sup.signid = sp.signid
    AND sp.SEQUENCE = 1
UNION
SELECT
    linedirid,
    sp.signid,
    sp.patternid,
    sp.tostopnum stopnum,
    sp.sequence
FROM
    stoppattern sp,
    signupperiods sup
WHERE
    sup.signid = sp.signid
),
--table b gets the data for the parent stops which are the station stops
table_b AS (
SELECT
    userlong10,
    stopabbr,
    stopname
FROM
    stops
WHERE
    stopname LIKE '{Par%'
),
--this query is needed as stops with stopflags = 3 are 'node only' stops and not for passengers so this will allow us to exclude them
table_c AS (
SELECT
    patternid,
    stopnum
FROM
    stoppatternflags
WHERE
    stopflag <> 3)


SELECT
    DISTINCT s.stopabbr AS stop_id,
    s.stopname AS stop_name,
    s.lon / 1000000 stop_lon,
    s.lat / 1000000 stop_lat,
    CASE
        WHEN s.sitename IS NULL THEN 'local_fare_zone'
        WHEN s.sitename = 'denver_bustang' THEN 'local_fare_zone'
        ELSE s.sitename
    END fare_zone,
    --Note that for the RTD export, there shouldn't be any stops wtih 'denver_bustang' as the fare zone, so these are converted to "local_fare_zone' for this export."
    b.stopabbr station_stop,
    b.stopname station_stop_name,
    '' stop_address,
    s.userstring3 travel_direction
FROM
    signupperiods sup,
    stops s,
    linestop ls,
    line l,
    masterline ml,
    trips t,
    masterpattern mp,
    table_a a,
    table_b b,
    table_c c
WHERE
    sup.signupname LIKE 'Aug25'
    --Above is the one variable you need to enter and that is the name of the runboard. For production runboards the format is almost always the abbreviation for the start month of the runboard
    --in proper case, ffollowed by the year and always 5 total characters.
    AND sup.signid = t.signid
    --I link to the trips table because we want to only gets stops on patterns that have trips assigned
    AND t.linedirid = l.linedirid
    AND l.lineid = ml.lineid
    AND t.patternid = mp.patternid
    --This is where the stop pattern data gets matched up with the trips on the runboard
    AND sup.signid = a.signid
    AND t.linedirid = a.LINEDIRID
    AND t.patternid = a.patternid
    --the 3 connections above are links up data to get stopnum (not stopid) from the stop pattern data
    AND a.patternid = c.patternid (+)
    AND a.stopnum = c.stopnum (+)
    --the links avoe attach the stoppattern flag data for stops that are not node only
    AND a.stopnum = ls.stopnum
    AND a.signid = ls.signid
    AND a.linedirid = ls.linedirid
    AND ls.stopid = s.stopid
    -- The stopnum, linedir and signid are needed links in order to link through the linestop table in order to get the actual stop number used
    AND s.userlong10 = b.userlong10 (+)
    -- userlong10 links the parent stops to the regular stops
    AND ml.lineabbr NOT IN ('WEST', 'NRTH', 'SOUT', 'PEGA', 'bert', 'SHUZ')
    --This eliminated the Bustang routes also stored in Trapeze FX
    -- The bert and SHUZ route should be included once Customer Care indicates they are ready to handle issues from those routes as they are not Bustang routes
ORDER BY
    1;

SELECT '--- SUMMARY ---' FROM DUAL;
SELECT COUNT(*) as total_stops FROM (
    -- Same query as above, wrapped
    WITH table_a AS (
        SELECT sp.linedirid, sp.signid, sp.patternid, sp.fromstopnum stopnum, sp.sequence
        FROM stoppattern sp, signupperiods sup
        WHERE sup.signid = sp.signid AND sp.SEQUENCE = 1
        UNION
        SELECT linedirid, sp.signid, sp.patternid, sp.tostopnum stopnum, sp.sequence
        FROM stoppattern sp, signupperiods sup
        WHERE sup.signid = sp.signid
    ),
    table_b AS (
        SELECT userlong10, stopabbr, stopname
        FROM stops WHERE stopname LIKE '{Par%'
    ),
    table_c AS (
        SELECT patternid, stopnum
        FROM stoppatternflags WHERE stopflag <> 3
    )
    SELECT DISTINCT s.stopabbr
    FROM signupperiods sup, stops s, linestop ls, line l, masterline ml,
         trips t, masterpattern mp, table_a a, table_b b, table_c c
    WHERE sup.signupname LIKE 'Aug25'
        AND sup.signid = t.signid
        AND t.linedirid = l.linedirid
        AND l.lineid = ml.lineid
        AND t.patternid = mp.patternid
        AND sup.signid = a.signid
        AND t.linedirid = a.LINEDIRID
        AND t.patternid = a.patternid
        AND a.patternid = c.patternid (+)
        AND a.stopnum = c.stopnum (+)
        AND a.stopnum = ls.stopnum
        AND a.signid = ls.signid
        AND a.linedirid = ls.linedirid
        AND ls.stopid = s.stopid
        AND s.userlong10 = b.userlong10 (+)
        AND ml.lineabbr NOT IN ('WEST', 'NRTH', 'SOUT', 'PEGA', 'bert', 'SHUZ')
);

SPOOL OFF
EXIT;
