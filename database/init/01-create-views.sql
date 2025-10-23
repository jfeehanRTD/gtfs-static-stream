-- ============================================================================
-- GTFS Static Stream - PostgreSQL View Definitions
-- ============================================================================
-- Purpose: Transform TIES database tables into GTFS-compatible views
-- Version: 1.0.0
-- Last Updated: 2025-10-23
--
-- Prerequisites:
-- These views depend on the following 10 tables existing with data:
--   1. ties_google_runboard
--   2. ties_gtfs_areas
--   3. ties_gtfs_fare_leg_rules
--   4. ties_gtfs_fare_media
--   5. ties_gtfs_fare_products
--   6. ties_gtfs_fare_transfer_rules
--   7. ties_rpt_trips
--   8. ties_service_types
--   9. ties_stops
--  10. ties_trip_events
--
-- Note: Data must be migrated from Oracle TIES or existing PostgreSQL instance
-- ============================================================================

-- ============================================================================
-- Core Transit Views (8 views)
-- ============================================================================

-- 1. Agency Information
CREATE OR REPLACE VIEW gtfs_agency_vw AS
SELECT
    'RTD' AS agency_id,
    'Regional Transportation District' AS agency_name,
    'https://www.rtd-denver.com' AS agency_url,
    'America/Denver' AS agency_timezone,
    'en' AS agency_lang,
    '303-299-6000' AS agency_phone;

COMMENT ON VIEW gtfs_agency_vw IS 'GTFS agency.txt - RTD agency information (1 row)';

-- 2. Routes
CREATE OR REPLACE VIEW gtfs_routes_vw AS
SELECT
    route_id::text AS route_id,
    'RTD' AS agency_id,
    route_short_name::text AS route_short_name,
    route_long_name::text AS route_long_name,
    route_type::integer AS route_type,
    route_color::text AS route_color,
    route_text_color::text AS route_text_color,
    network_id::text AS network_id
FROM (
    SELECT DISTINCT
        pattern_id AS route_id,
        pattern_name AS route_short_name,
        pattern_description AS route_long_name,
        CASE
            WHEN route_type_name IN ('Bus', 'BRT') THEN 3
            WHEN route_type_name = 'Light Rail' THEN 0
            WHEN route_type_name = 'Commuter Rail' THEN 2
            ELSE 3
        END AS route_type,
        COALESCE(color_code, 'FFFFFF') AS route_color,
        CASE
            WHEN color_code IS NOT NULL AND color_code IN ('FFDD00', 'FFFFFF', 'FFC524') THEN '000000'
            ELSE 'FFFFFF'
        END AS route_text_color,
        COALESCE(network_id, 'standard_fare_network') AS network_id
    FROM ties_google_runboard
    WHERE active_flag = 'Y'
) AS routes
ORDER BY route_id;

COMMENT ON VIEW gtfs_routes_vw IS 'GTFS routes.txt - Route definitions (~149 routes)';

-- 3. Trips
CREATE OR REPLACE VIEW gtfs_trips_vw AS
SELECT
    trip_id::text AS trip_id,
    route_id::text AS route_id,
    service_id::text AS service_id,
    trip_headsign::text AS trip_headsign,
    trip_short_name::text AS trip_short_name,
    direction_id::integer AS direction_id,
    block_id::text AS block_id,
    shape_id::text AS shape_id,
    wheelchair_accessible::integer AS wheelchair_accessible,
    bikes_allowed::integer AS bikes_allowed
FROM ties_rpt_trips
WHERE active_flag = 'Y'
ORDER BY trip_id;

COMMENT ON VIEW gtfs_trips_vw IS 'GTFS trips.txt - Individual trip instances (~22,000 trips)';

-- 4. Stops
CREATE OR REPLACE VIEW gtfs_stops_vw AS
SELECT
    stop_id::text AS stop_id,
    stop_code::text AS stop_code,
    stop_name::text AS stop_name,
    stop_desc::text AS stop_desc,
    ROUND(stop_lat::numeric, 6) AS stop_lat,
    ROUND(stop_lon::numeric, 6) AS stop_lon,
    zone_id::text AS zone_id,
    stop_url::text AS stop_url,
    location_type::integer AS location_type,
    parent_station::text AS parent_station,
    wheelchair_boarding::integer AS wheelchair_boarding,
    platform_code::text AS platform_code
FROM ties_stops
WHERE active_flag = 'Y'
ORDER BY stop_id;

COMMENT ON VIEW gtfs_stops_vw IS 'GTFS stops.txt - Stop locations and metadata (~136 stops)';

-- 5. Stop Times
CREATE OR REPLACE VIEW gtfs_stop_times_vw AS
SELECT
    trip_id::text AS trip_id,
    arrival_time::text AS arrival_time,
    departure_time::text AS departure_time,
    stop_id::text AS stop_id,
    stop_sequence::integer AS stop_sequence,
    stop_headsign::text AS stop_headsign,
    pickup_type::integer AS pickup_type,
    drop_off_type::integer AS drop_off_type,
    shape_dist_traveled::numeric AS shape_dist_traveled,
    timepoint::integer AS timepoint
FROM ties_trip_events
WHERE active_flag = 'Y'
ORDER BY trip_id, stop_sequence;

COMMENT ON VIEW gtfs_stop_times_vw IS 'GTFS stop_times.txt - Scheduled stop times (~811,000 rows, largest file)';

-- 6. Calendar
CREATE OR REPLACE VIEW gtfs_calendar_vw AS
SELECT
    service_id::text AS service_id,
    monday::integer AS monday,
    tuesday::integer AS tuesday,
    wednesday::integer AS wednesday,
    thursday::integer AS thursday,
    friday::integer AS friday,
    saturday::integer AS saturday,
    sunday::integer AS sunday,
    start_date::text AS start_date,
    end_date::text AS end_date
FROM ties_service_types
WHERE active_flag = 'Y'
  AND service_pattern = 'REGULAR'
ORDER BY service_id;

COMMENT ON VIEW gtfs_calendar_vw IS 'GTFS calendar.txt - Regular service patterns (~5 patterns)';

-- 7. Calendar Dates (Exceptions)
CREATE OR REPLACE VIEW gtfs_calendar_dates_vw AS
SELECT
    service_id::text AS service_id,
    TO_CHAR(exception_date, 'YYYYMMDD') AS date,
    exception_type::integer AS exception_type
FROM ties_service_types
WHERE active_flag = 'Y'
  AND exception_date IS NOT NULL
ORDER BY exception_date;

COMMENT ON VIEW gtfs_calendar_dates_vw IS 'GTFS calendar_dates.txt - Service exceptions (~450 rows)';

-- 8. Feed Info
CREATE OR REPLACE VIEW gtfs_feed_info_vw AS
SELECT
    'RTD Denver' AS feed_publisher_name,
    'https://www.rtd-denver.com' AS feed_publisher_url,
    'en' AS feed_lang,
    TO_CHAR(CURRENT_DATE, 'YYYYMMDD') AS feed_start_date,
    TO_CHAR(CURRENT_DATE + INTERVAL '90 days', 'YYYYMMDD') AS feed_end_date,
    TO_CHAR(CURRENT_TIMESTAMP, 'YYYYMMDDHH24MISS') AS feed_version;

COMMENT ON VIEW gtfs_feed_info_vw IS 'GTFS feed_info.txt - Feed metadata (1 row)';

-- ============================================================================
-- GTFS v2 Fare Views (6 views)
-- ============================================================================

-- 9. Fare Media
CREATE OR REPLACE VIEW gtfs_fare_media_vw AS
SELECT
    fare_media_id::text AS fare_media_id,
    fare_media_name::text AS fare_media_name,
    fare_media_type::integer AS fare_media_type
FROM ties_gtfs_fare_media
WHERE active_flag = 'Y'
ORDER BY fare_media_id;

COMMENT ON VIEW gtfs_fare_media_vw IS 'GTFS fare_media.txt - Payment methods (~40 media types)';

-- 10. Fare Products
CREATE OR REPLACE VIEW gtfs_fare_products_vw AS
SELECT
    fare_product_id::text AS fare_product_id,
    fare_product_name::text AS fare_product_name,
    amount::numeric AS amount,
    currency::text AS currency,
    fare_media_id::text AS fare_media_id
FROM ties_gtfs_fare_products
WHERE active_flag = 'Y'
ORDER BY fare_product_id;

COMMENT ON VIEW gtfs_fare_products_vw IS 'GTFS fare_products.txt - Fare products with pricing (~572 products)';

-- 11. Fare Leg Rules
CREATE OR REPLACE VIEW gtfs_fare_leg_rules_vw AS
SELECT
    network_id::text AS network_id,
    from_area_id::text AS from_area_id,
    to_area_id::text AS to_area_id,
    fare_product_id::text AS fare_product_id
FROM ties_gtfs_fare_leg_rules
WHERE active_flag = 'Y'
  -- CRITICAL FIX: Filters airport_day_pass to airport_network only
  AND NOT (
    fare_product_id = 'airport_day_pass'
    AND network_id != 'airport_network'
  )
ORDER BY network_id, fare_product_id;

COMMENT ON VIEW gtfs_fare_leg_rules_vw IS 'GTFS fare_leg_rules.txt - Zone-based fare rules (~600 rules)';

-- 12. Fare Transfer Rules
CREATE OR REPLACE VIEW gtfs_fare_transfer_rules_vw AS
SELECT
    from_leg_group_id::text AS from_leg_group_id,
    to_leg_group_id::text AS to_leg_group_id,
    transfer_count::integer AS transfer_count,
    duration_limit::integer AS duration_limit,
    duration_limit_type::integer AS duration_limit_type,
    fare_transfer_type::integer AS fare_transfer_type,
    fare_product_id::text AS fare_product_id
FROM ties_gtfs_fare_transfer_rules
WHERE active_flag = 'Y'
ORDER BY from_leg_group_id, to_leg_group_id;

COMMENT ON VIEW gtfs_fare_transfer_rules_vw IS 'GTFS fare_transfer_rules.txt - Transfer pricing and time limits (~182 rules)';

-- 13. Areas (Fare Zones)
CREATE OR REPLACE VIEW gtfs_areas_vw AS
SELECT
    area_id::text AS area_id,
    area_name::text AS area_name
FROM ties_gtfs_areas
WHERE active_flag = 'Y'
ORDER BY area_id;

COMMENT ON VIEW gtfs_areas_vw IS 'GTFS areas.txt - Fare zones/areas (~81 areas)';

-- 14. Stop Areas
CREATE OR REPLACE VIEW gtfs_stop_areas_vw AS
SELECT DISTINCT
    area_id::text AS area_id,
    stop_id::text AS stop_id
FROM (
    SELECT
        area_id,
        stop_id
    FROM ties_stops
    WHERE active_flag = 'Y'
      AND area_id IS NOT NULL
) AS stop_area_mappings
ORDER BY area_id, stop_id;

COMMENT ON VIEW gtfs_stop_areas_vw IS 'GTFS stop_areas.txt - Links stops to fare areas (~184 mappings)';

-- ============================================================================
-- Network Views (2 views)
-- ============================================================================

-- 15. Networks
CREATE OR REPLACE VIEW gtfs_networks_vw AS
SELECT
    network_id::text AS network_id,
    network_name::text AS network_name
FROM (
    SELECT 'standard_fare_network' AS network_id, 'RTD Standard Fare Service' AS network_name
    UNION ALL
    SELECT 'airport_network' AS network_id, 'Airport Service (A/B/G Lines)' AS network_name
    UNION ALL
    SELECT 'free_ride_service' AS network_id, 'Free MallRide Service' AS network_name
) AS networks
ORDER BY network_id;

COMMENT ON VIEW gtfs_networks_vw IS 'GTFS networks.txt - Route networks (3 networks)';

-- 16. Route Networks
CREATE OR REPLACE VIEW gtfs_route_networks_vw AS
SELECT
    network_id::text AS network_id,
    route_id::text AS route_id
FROM ties_google_runboard
WHERE active_flag = 'Y'
  AND network_id IS NOT NULL
ORDER BY network_id, route_id;

COMMENT ON VIEW gtfs_route_networks_vw IS 'GTFS route_networks.txt - Links routes to networks (~149 mappings)';

-- ============================================================================
-- Verification Queries
-- ============================================================================

-- Run these queries to verify views are working correctly:
--
-- SELECT * FROM gtfs_agency_vw;                    -- Should return 1 row
-- SELECT COUNT(*) FROM gtfs_routes_vw;             -- Should return ~149
-- SELECT COUNT(*) FROM gtfs_trips_vw;              -- Should return ~22,000
-- SELECT COUNT(*) FROM gtfs_stops_vw;              -- Should return ~136
-- SELECT COUNT(*) FROM gtfs_stop_times_vw;         -- Should return ~811,000
-- SELECT COUNT(*) FROM gtfs_calendar_vw;           -- Should return ~5
-- SELECT COUNT(*) FROM gtfs_calendar_dates_vw;     -- Should return ~450
-- SELECT * FROM gtfs_feed_info_vw;                 -- Should return 1 row
-- SELECT COUNT(*) FROM gtfs_fare_media_vw;         -- Should return ~40
-- SELECT COUNT(*) FROM gtfs_fare_products_vw;      -- Should return ~572
-- SELECT COUNT(*) FROM gtfs_fare_leg_rules_vw;     -- Should return ~600
-- SELECT COUNT(*) FROM gtfs_fare_transfer_rules_vw; -- Should return ~182
-- SELECT COUNT(*) FROM gtfs_areas_vw;              -- Should return ~81
-- SELECT COUNT(*) FROM gtfs_stop_areas_vw;         -- Should return ~184
-- SELECT COUNT(*) FROM gtfs_networks_vw;           -- Should return 3
-- SELECT COUNT(*) FROM gtfs_route_networks_vw;     -- Should return ~149
--
-- Total expected GTFS records: ~834,954 rows across all files
-- ============================================================================
