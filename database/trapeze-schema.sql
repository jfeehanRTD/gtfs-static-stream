-- PostgreSQL Schema for Trapeze Data
-- This schema mirrors the structure of data extracted from Oracle Trapeze database
--
-- Usage:
--   docker exec -i trapeze-postgres psql -U trapeze -d trapeze < database/trapeze-schema.sql
--
-- Note: Column types are inferred from typical Trapeze data.
-- Adjust as needed based on your actual Oracle schema.

-- Drop existing tables if they exist
DROP TABLE IF EXISTS trapeze_active_stops CASCADE;
DROP TABLE IF EXISTS trapeze_stop_pattern CASCADE;
DROP TABLE IF EXISTS trapeze_stop_pattern_flags CASCADE;
DROP TABLE IF EXISTS trapeze_line_stops CASCADE;
DROP TABLE IF EXISTS trapeze_trips CASCADE;
DROP TABLE IF EXISTS trapeze_lines CASCADE;
DROP TABLE IF EXISTS trapeze_master_lines CASCADE;
DROP TABLE IF EXISTS trapeze_master_patterns CASCADE;
DROP TABLE IF EXISTS trapeze_signup_periods CASCADE;

-- ========================================
-- 1. Active Stops (Result of Complex Query)
-- ========================================
-- This is not a direct table export, but the result of the improved active stops query
-- Includes only stops that are:
--   - Assigned to a pattern with at least one trip
--   - In the current production runboard
--   - Not node-only stops (stopflag <> 3)

CREATE TABLE trapeze_active_stops (
    -- GTFS identifiers
    stop_id VARCHAR(50) PRIMARY KEY,
    stop_name VARCHAR(255),
    stop_lon DOUBLE PRECISION,
    stop_lat DOUBLE PRECISION,
    fare_zone VARCHAR(50),

    -- Station/parent stop references
    station_stop VARCHAR(50),
    station_stop_name VARCHAR(255),

    -- Additional attributes
    stop_address VARCHAR(255),
    travel_direction VARCHAR(50),

    -- Trapeze internal IDs
    stopid INTEGER,
    stopnum INTEGER,
    userlong10 INTEGER
);

CREATE INDEX idx_active_stops_stopnum ON trapeze_active_stops(stopnum);
CREATE INDEX idx_active_stops_stopid ON trapeze_active_stops(stopid);
CREATE INDEX idx_active_stops_fare_zone ON trapeze_active_stops(fare_zone);

COMMENT ON TABLE trapeze_active_stops IS 'Active stops from current production runboard (result of improved query)';

-- ========================================
-- 2. Stop Pattern (STOPPATTERN)
-- ========================================
-- Defines the sequence of stops for each pattern
-- Trapeze stores stops as segments (from/to) rather than individual stops

CREATE TABLE trapeze_stop_pattern (
    -- Pattern identification
    patternid INTEGER NOT NULL,
    linedirid INTEGER NOT NULL,
    signid INTEGER NOT NULL,

    -- Stop sequence
    sequence INTEGER NOT NULL,
    fromstopnum INTEGER,
    tostopnum INTEGER,

    -- Timing and distance
    distance DECIMAL(10, 2),
    runtime INTEGER,

    -- Additional attributes (adjust based on your schema)
    segmentid INTEGER,

    PRIMARY KEY (patternid, linedirid, signid, sequence)
);

CREATE INDEX idx_stoppattern_pattern ON trapeze_stop_pattern(patternid);
CREATE INDEX idx_stoppattern_linedir ON trapeze_stop_pattern(linedirid);
CREATE INDEX idx_stoppattern_signid ON trapeze_stop_pattern(signid);
CREATE INDEX idx_stoppattern_fromstop ON trapeze_stop_pattern(fromstopnum);
CREATE INDEX idx_stoppattern_tostop ON trapeze_stop_pattern(tostopnum);

COMMENT ON TABLE trapeze_stop_pattern IS 'Stop sequences for each pattern (stored as from/to segments)';

-- ========================================
-- 3. Stop Pattern Flags (STOPPATTERNFLAGS)
-- ========================================
-- Flags for stops on patterns (e.g., node-only stops)
-- stopflag = 3 indicates node-only stops (not for passengers)

CREATE TABLE trapeze_stop_pattern_flags (
    patternid INTEGER NOT NULL,
    stopnum INTEGER NOT NULL,
    stopflag INTEGER NOT NULL,

    -- Additional attributes
    notes VARCHAR(500),

    PRIMARY KEY (patternid, stopnum, stopflag)
);

CREATE INDEX idx_stopflags_pattern ON trapeze_stop_pattern_flags(patternid);
CREATE INDEX idx_stopflags_stopnum ON trapeze_stop_pattern_flags(stopnum);
CREATE INDEX idx_stopflags_flag ON trapeze_stop_pattern_flags(stopflag);

COMMENT ON TABLE trapeze_stop_pattern_flags IS 'Stop flags including node-only indicators (stopflag=3)';
COMMENT ON COLUMN trapeze_stop_pattern_flags.stopflag IS 'Flag values: 3=node-only (not for passengers)';

-- ========================================
-- 4. Line Stops (LINESTOP)
-- ========================================
-- Links stops to lines/routes
-- Maps stopnum (internal) to stopid (public identifier)

CREATE TABLE trapeze_line_stops (
    linedirid INTEGER NOT NULL,
    signid INTEGER NOT NULL,
    stopnum INTEGER NOT NULL,
    stopid INTEGER NOT NULL,

    -- Sequence and timing
    sequence INTEGER,

    PRIMARY KEY (linedirid, signid, stopnum)
);

CREATE INDEX idx_linestop_linedir ON trapeze_line_stops(linedirid);
CREATE INDEX idx_linestop_stopnum ON trapeze_line_stops(stopnum);
CREATE INDEX idx_linestop_stopid ON trapeze_line_stops(stopid);
CREATE INDEX idx_linestop_signid ON trapeze_line_stops(signid);

COMMENT ON TABLE trapeze_line_stops IS 'Links stops to routes/lines (maps stopnum to stopid)';

-- ========================================
-- 5. Trips (TRIPS)
-- ========================================
-- Individual trip instances

CREATE TABLE trapeze_trips (
    -- Trip identification
    tripid INTEGER PRIMARY KEY,
    linedirid INTEGER NOT NULL,
    patternid INTEGER NOT NULL,
    signid INTEGER NOT NULL,

    -- Service and scheduling
    servicetypeid INTEGER,
    blockid INTEGER,

    -- Timing
    starttime INTEGER,  -- Seconds since midnight
    endtime INTEGER,

    -- Additional attributes
    tripdirection VARCHAR(50),
    triptype VARCHAR(50),

    -- Vehicle and operator
    vehicleid VARCHAR(50),
    operatorid VARCHAR(50)
);

CREATE INDEX idx_trips_linedir ON trapeze_trips(linedirid);
CREATE INDEX idx_trips_pattern ON trapeze_trips(patternid);
CREATE INDEX idx_trips_signid ON trapeze_trips(signid);
CREATE INDEX idx_trips_service ON trapeze_trips(servicetypeid);
CREATE INDEX idx_trips_block ON trapeze_trips(blockid);

COMMENT ON TABLE trapeze_trips IS 'Individual trip instances from runboard';

-- ========================================
-- 6. Lines (LINE)
-- ========================================
-- Route directions (e.g., Route 15 Northbound, Route 15 Southbound)

CREATE TABLE trapeze_lines (
    linedirid INTEGER PRIMARY KEY,
    lineid INTEGER NOT NULL,

    -- Direction
    directioncode VARCHAR(10),
    directionname VARCHAR(100),

    -- Additional attributes
    lineabbr VARCHAR(50),
    linename VARCHAR(255),

    -- Status
    active BOOLEAN DEFAULT true
);

CREATE INDEX idx_lines_lineid ON trapeze_lines(lineid);
CREATE INDEX idx_lines_direction ON trapeze_lines(directioncode);

COMMENT ON TABLE trapeze_lines IS 'Route directions (line + direction = linedir)';

-- ========================================
-- 7. Master Lines (MASTERLINE)
-- ========================================
-- Routes (e.g., Route 15, Route AB, etc.)
-- Excludes Bustang routes: WEST, NRTH, SOUT, PEGA, bert, SHUZ

CREATE TABLE trapeze_master_lines (
    lineid INTEGER PRIMARY KEY,

    -- Route identification
    lineabbr VARCHAR(50) NOT NULL,
    linename VARCHAR(255),

    -- Route attributes
    routetype INTEGER,
    color VARCHAR(10),

    -- Status
    active BOOLEAN DEFAULT true,

    -- Additional attributes
    description TEXT
);

CREATE INDEX idx_masterline_abbr ON trapeze_master_lines(lineabbr);
CREATE INDEX idx_masterline_type ON trapeze_master_lines(routetype);

COMMENT ON TABLE trapeze_master_lines IS 'Route definitions (excludes Bustang routes)';
COMMENT ON COLUMN trapeze_master_lines.lineabbr IS 'Route abbreviation (e.g., 15, AB, FF1)';

-- ========================================
-- 8. Master Patterns (MASTERPATTERN)
-- ========================================
-- Pattern definitions (route variants)

CREATE TABLE trapeze_master_patterns (
    patternid INTEGER PRIMARY KEY,
    lineid INTEGER NOT NULL,

    -- Pattern identification
    patternname VARCHAR(255),
    patterndesc TEXT,

    -- Status
    active BOOLEAN DEFAULT true
);

CREATE INDEX idx_masterpattern_lineid ON trapeze_master_patterns(lineid);

COMMENT ON TABLE trapeze_master_patterns IS 'Pattern definitions (route variants)';

-- ========================================
-- 9. Signup Periods (SIGNUPPERIODS)
-- ========================================
-- Runboard metadata (e.g., Aug25, Oct25)

CREATE TABLE trapeze_signup_periods (
    signid INTEGER PRIMARY KEY,

    -- Runboard identification
    signupname VARCHAR(50) NOT NULL,
    signuptype VARCHAR(50),

    -- Date range
    startdate DATE,
    enddate DATE,

    -- Status
    active BOOLEAN DEFAULT true,

    -- Description
    description TEXT
);

CREATE INDEX idx_signup_name ON trapeze_signup_periods(signupname);
CREATE INDEX idx_signup_type ON trapeze_signup_periods(signuptype);
CREATE INDEX idx_signup_dates ON trapeze_signup_periods(startdate, enddate);

COMMENT ON TABLE trapeze_signup_periods IS 'Runboard metadata (signup periods)';
COMMENT ON COLUMN trapeze_signup_periods.signupname IS 'Runboard name (e.g., Aug25, Oct25)';
COMMENT ON COLUMN trapeze_signup_periods.signuptype IS 'Runboard type (e.g., PRODUCTION, TEST)';

-- ========================================
-- Foreign Key Constraints (Optional)
-- ========================================
-- Uncomment if you want referential integrity
-- Note: May slow down bulk inserts

-- ALTER TABLE trapeze_stop_pattern
--     ADD CONSTRAINT fk_stoppattern_pattern
--     FOREIGN KEY (patternid) REFERENCES trapeze_master_patterns(patternid);

-- ALTER TABLE trapeze_stop_pattern
--     ADD CONSTRAINT fk_stoppattern_signup
--     FOREIGN KEY (signid) REFERENCES trapeze_signup_periods(signid);

-- ALTER TABLE trapeze_line_stops
--     ADD CONSTRAINT fk_linestop_signup
--     FOREIGN KEY (signid) REFERENCES trapeze_signup_periods(signid);

-- ALTER TABLE trapeze_trips
--     ADD CONSTRAINT fk_trips_linedir
--     FOREIGN KEY (linedirid) REFERENCES trapeze_lines(linedirid);

-- ALTER TABLE trapeze_trips
--     ADD CONSTRAINT fk_trips_pattern
--     FOREIGN KEY (patternid) REFERENCES trapeze_master_patterns(patternid);

-- ALTER TABLE trapeze_trips
--     ADD CONSTRAINT fk_trips_signup
--     FOREIGN KEY (signid) REFERENCES trapeze_signup_periods(signid);

-- ALTER TABLE trapeze_lines
--     ADD CONSTRAINT fk_lines_masterline
--     FOREIGN KEY (lineid) REFERENCES trapeze_master_lines(lineid);

-- ALTER TABLE trapeze_master_patterns
--     ADD CONSTRAINT fk_pattern_masterline
--     FOREIGN KEY (lineid) REFERENCES trapeze_master_lines(lineid);

-- ========================================
-- Grant Permissions
-- ========================================

GRANT ALL ON ALL TABLES IN SCHEMA public TO trapeze;

-- ========================================
-- Summary
-- ========================================

-- View all tables
SELECT
    schemaname,
    tablename,
    pg_size_pretty(pg_total_relation_size(schemaname||'.'||tablename)) AS size
FROM pg_tables
WHERE tablename LIKE 'trapeze_%'
ORDER BY tablename;

-- Ready to load data!
-- Run: ./trapeze-migrate.sh Aug25
