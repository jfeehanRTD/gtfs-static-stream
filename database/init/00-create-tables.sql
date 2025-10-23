-- ============================================================================
-- GTFS Static Stream - Table Schema Definitions
-- ============================================================================
-- Purpose: Create the 10 required tables for GTFS extraction
-- Version: 1.0.0
-- Last Updated: 2025-10-23
--
-- Note: This script creates empty table schemas. You must either:
--   1. Migrate data from existing database: ./database/migrate-from-ties.sh
--   2. Import data from backup: psql -U gtfs -d gtfs < backup.sql
--   3. Load sample data: psql -U gtfs -d gtfs < database/sample-data/load.sql
--
-- These tables must be populated before GTFS extraction will work.
-- ============================================================================

-- ============================================================================
-- Table 1: Route Patterns (ties_google_runboard)
-- ============================================================================
CREATE TABLE IF NOT EXISTS ties_google_runboard (
    id SERIAL PRIMARY KEY,
    pattern_id VARCHAR(50) NOT NULL,
    pattern_name VARCHAR(100),
    pattern_description VARCHAR(255),
    route_type_name VARCHAR(50),
    color_code VARCHAR(6),
    network_id VARCHAR(100),
    active_flag CHAR(1) DEFAULT 'Y',
    created_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    modified_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(pattern_id)
);

CREATE INDEX idx_runboard_active ON ties_google_runboard(active_flag);
CREATE INDEX idx_runboard_pattern ON ties_google_runboard(pattern_id);

COMMENT ON TABLE ties_google_runboard IS 'Route patterns and metadata (~149 routes)';

-- ============================================================================
-- Table 2: Fare Areas/Zones (ties_gtfs_areas)
-- ============================================================================
CREATE TABLE IF NOT EXISTS ties_gtfs_areas (
    id SERIAL PRIMARY KEY,
    area_id VARCHAR(50) NOT NULL,
    area_name VARCHAR(255) NOT NULL,
    active_flag CHAR(1) DEFAULT 'Y',
    created_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    modified_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(area_id)
);

CREATE INDEX idx_areas_active ON ties_gtfs_areas(active_flag);

COMMENT ON TABLE ties_gtfs_areas IS 'Fare zones and areas (~81 areas)';

-- ============================================================================
-- Table 3: Fare Leg Rules (ties_gtfs_fare_leg_rules)
-- ============================================================================
CREATE TABLE IF NOT EXISTS ties_gtfs_fare_leg_rules (
    id SERIAL PRIMARY KEY,
    network_id VARCHAR(100),
    from_area_id VARCHAR(50),
    to_area_id VARCHAR(50),
    fare_product_id VARCHAR(100) NOT NULL,
    active_flag CHAR(1) DEFAULT 'Y',
    created_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    modified_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_fare_leg_rules_active ON ties_gtfs_fare_leg_rules(active_flag);
CREATE INDEX idx_fare_leg_rules_network ON ties_gtfs_fare_leg_rules(network_id);
CREATE INDEX idx_fare_leg_rules_product ON ties_gtfs_fare_leg_rules(fare_product_id);

COMMENT ON TABLE ties_gtfs_fare_leg_rules IS 'Zone-based fare rules (~600 rules)';

-- ============================================================================
-- Table 4: Fare Media (ties_gtfs_fare_media)
-- ============================================================================
CREATE TABLE IF NOT EXISTS ties_gtfs_fare_media (
    id SERIAL PRIMARY KEY,
    fare_media_id VARCHAR(50) NOT NULL,
    fare_media_name VARCHAR(255) NOT NULL,
    fare_media_type INTEGER NOT NULL,
    active_flag CHAR(1) DEFAULT 'Y',
    created_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    modified_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(fare_media_id)
);

CREATE INDEX idx_fare_media_active ON ties_gtfs_fare_media(active_flag);

COMMENT ON TABLE ties_gtfs_fare_media IS 'Payment methods and fare media (~40 media types)';

-- ============================================================================
-- Table 5: Fare Products (ties_gtfs_fare_products)
-- ============================================================================
CREATE TABLE IF NOT EXISTS ties_gtfs_fare_products (
    id SERIAL PRIMARY KEY,
    fare_product_id VARCHAR(100) NOT NULL,
    fare_product_name VARCHAR(255) NOT NULL,
    amount NUMERIC(10, 2),
    currency VARCHAR(3) DEFAULT 'USD',
    fare_media_id VARCHAR(50),
    active_flag CHAR(1) DEFAULT 'Y',
    created_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    modified_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(fare_product_id)
);

CREATE INDEX idx_fare_products_active ON ties_gtfs_fare_products(active_flag);
CREATE INDEX idx_fare_products_media ON ties_gtfs_fare_products(fare_media_id);

COMMENT ON TABLE ties_gtfs_fare_products IS 'Fare products with pricing (~572 products)';

-- ============================================================================
-- Table 6: Fare Transfer Rules (ties_gtfs_fare_transfer_rules)
-- ============================================================================
CREATE TABLE IF NOT EXISTS ties_gtfs_fare_transfer_rules (
    id SERIAL PRIMARY KEY,
    from_leg_group_id VARCHAR(100),
    to_leg_group_id VARCHAR(100),
    transfer_count INTEGER,
    duration_limit INTEGER,
    duration_limit_type INTEGER,
    fare_transfer_type INTEGER,
    fare_product_id VARCHAR(100),
    active_flag CHAR(1) DEFAULT 'Y',
    created_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    modified_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_fare_transfer_rules_active ON ties_gtfs_fare_transfer_rules(active_flag);
CREATE INDEX idx_fare_transfer_rules_from ON ties_gtfs_fare_transfer_rules(from_leg_group_id);
CREATE INDEX idx_fare_transfer_rules_to ON ties_gtfs_fare_transfer_rules(to_leg_group_id);

COMMENT ON TABLE ties_gtfs_fare_transfer_rules IS 'Transfer pricing and time limits (~182 rules)';

-- ============================================================================
-- Table 7: Trips (ties_rpt_trips)
-- ============================================================================
CREATE TABLE IF NOT EXISTS ties_rpt_trips (
    id SERIAL PRIMARY KEY,
    trip_id VARCHAR(100) NOT NULL,
    route_id VARCHAR(50) NOT NULL,
    service_id VARCHAR(50) NOT NULL,
    trip_headsign VARCHAR(255),
    trip_short_name VARCHAR(50),
    direction_id INTEGER DEFAULT 0,
    block_id VARCHAR(50),
    shape_id VARCHAR(50),
    wheelchair_accessible INTEGER DEFAULT 0,
    bikes_allowed INTEGER DEFAULT 0,
    active_flag CHAR(1) DEFAULT 'Y',
    created_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    modified_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(trip_id)
);

CREATE INDEX idx_trips_active ON ties_rpt_trips(active_flag);
CREATE INDEX idx_trips_route ON ties_rpt_trips(route_id);
CREATE INDEX idx_trips_service ON ties_rpt_trips(service_id);

COMMENT ON TABLE ties_rpt_trips IS 'Individual trip instances (~22,000 trips)';

-- ============================================================================
-- Table 8: Service Types/Calendar (ties_service_types)
-- ============================================================================
CREATE TABLE IF NOT EXISTS ties_service_types (
    id SERIAL PRIMARY KEY,
    service_id VARCHAR(50) NOT NULL,
    monday INTEGER DEFAULT 0,
    tuesday INTEGER DEFAULT 0,
    wednesday INTEGER DEFAULT 0,
    thursday INTEGER DEFAULT 0,
    friday INTEGER DEFAULT 0,
    saturday INTEGER DEFAULT 0,
    sunday INTEGER DEFAULT 0,
    start_date VARCHAR(8),
    end_date VARCHAR(8),
    service_pattern VARCHAR(20) DEFAULT 'REGULAR',
    exception_date DATE,
    exception_type INTEGER,
    active_flag CHAR(1) DEFAULT 'Y',
    created_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    modified_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_service_types_active ON ties_service_types(active_flag);
CREATE INDEX idx_service_types_service ON ties_service_types(service_id);
CREATE INDEX idx_service_types_exception ON ties_service_types(exception_date);

COMMENT ON TABLE ties_service_types IS 'Service calendars and exceptions (~5 patterns + ~450 exceptions)';

-- ============================================================================
-- Table 9: Stops (ties_stops)
-- ============================================================================
CREATE TABLE IF NOT EXISTS ties_stops (
    id SERIAL PRIMARY KEY,
    stop_id VARCHAR(50) NOT NULL,
    stop_code VARCHAR(50),
    stop_name VARCHAR(255) NOT NULL,
    stop_desc TEXT,
    stop_lat NUMERIC(10, 6) NOT NULL,
    stop_lon NUMERIC(10, 6) NOT NULL,
    zone_id VARCHAR(50),
    stop_url VARCHAR(500),
    location_type INTEGER DEFAULT 0,
    parent_station VARCHAR(50),
    wheelchair_boarding INTEGER DEFAULT 0,
    platform_code VARCHAR(50),
    area_id VARCHAR(50),
    active_flag CHAR(1) DEFAULT 'Y',
    created_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    modified_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(stop_id)
);

CREATE INDEX idx_stops_active ON ties_stops(active_flag);
CREATE INDEX idx_stops_location ON ties_stops(stop_lat, stop_lon);
CREATE INDEX idx_stops_area ON ties_stops(area_id);

COMMENT ON TABLE ties_stops IS 'Stop locations and metadata (~136 stops)';

-- ============================================================================
-- Table 10: Trip Events/Stop Times (ties_trip_events)
-- ============================================================================
CREATE TABLE IF NOT EXISTS ties_trip_events (
    id SERIAL PRIMARY KEY,
    trip_id VARCHAR(100) NOT NULL,
    arrival_time VARCHAR(8) NOT NULL,
    departure_time VARCHAR(8) NOT NULL,
    stop_id VARCHAR(50) NOT NULL,
    stop_sequence INTEGER NOT NULL,
    stop_headsign VARCHAR(255),
    pickup_type INTEGER DEFAULT 0,
    drop_off_type INTEGER DEFAULT 0,
    shape_dist_traveled NUMERIC(10, 2),
    timepoint INTEGER DEFAULT 1,
    active_flag CHAR(1) DEFAULT 'Y',
    created_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    modified_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_trip_events_active ON ties_trip_events(active_flag);
CREATE INDEX idx_trip_events_trip ON ties_trip_events(trip_id);
CREATE INDEX idx_trip_events_stop ON ties_trip_events(stop_id);
CREATE INDEX idx_trip_events_sequence ON ties_trip_events(trip_id, stop_sequence);

COMMENT ON TABLE ties_trip_events IS 'Scheduled stop times for all trips (~811,000 rows, largest table)';

-- ============================================================================
-- Verification Queries
-- ============================================================================

-- Run these queries to verify tables were created:
--
-- SELECT table_name FROM information_schema.tables
-- WHERE table_schema = 'public' AND table_type = 'BASE TABLE'
-- AND table_name LIKE 'ties_%'
-- ORDER BY table_name;
--
-- Expected result: 10 tables
-- ============================================================================

-- ============================================================================
-- Next Steps
-- ============================================================================
-- 1. Verify tables exist: \dt ties_*
-- 2. Load data using one of these methods:
--    a. Migrate from existing database: ./database/migrate-from-ties.sh
--    b. Import backup: psql -U gtfs -d gtfs < backup.sql
--    c. Load sample data: psql -U gtfs -d gtfs < database/sample-data/load.sql
-- 3. Create views: psql -U gtfs -d gtfs < database/init/01-create-views.sql
-- 4. Run extraction: ./extract-gtfs.sh
-- ============================================================================
