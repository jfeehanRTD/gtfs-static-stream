-- ============================================================================
-- GTFS Views for Oracle TIES Schema
-- ============================================================================
-- These views transform the Oracle TIES tables to GTFS format
-- ============================================================================

-- 1. Agency (static)
CREATE OR REPLACE VIEW ties_google_agency_vw AS
SELECT
    'RTD' AS agency_id,
    'Regional Transportation District' AS agency_name,
    'https://www.rtd-denver.com' AS agency_url,
    'America/Denver' AS agency_timezone,
    'en' AS agency_lang,
    '303-299-6000' AS agency_phone;

-- 2. Routes (from patterns)
CREATE OR REPLACE VIEW ties_google_routes_vw AS
SELECT DISTINCT
    p.pattern_name AS route_id,
    'RTD' AS agency_id,
    p.pattern_name AS route_short_name,
    p.pattern_name AS route_long_name,
    3 AS route_type,  -- Bus by default
    'FFFFFF' AS route_color,
    '000000' AS route_text_color,
    'standard_fare_network' AS network_id
FROM ties_patterns p
ORDER BY route_id;

-- 3. Trips
CREATE OR REPLACE VIEW ties_google_trips_vw AS
SELECT DISTINCT
    t.trip_id,
    t.pattern_name AS route_id,
    t.service_type_id AS service_id,
    COALESCE(t.destination_headsign_code, t.pattern_name) AS trip_headsign,
    t.trip_id AS trip_short_name,
    0 AS direction_id,
    t.driver_block_number AS block_id,
    NULL AS shape_id,
    0 AS wheelchair_accessible,
    0 AS bikes_allowed
FROM ties_rpt_trips t
ORDER BY trip_id;

-- 4. Stops (deduplicated by stop_id)
CREATE OR REPLACE VIEW ties_google_stops_vw AS
SELECT DISTINCT ON (s.stop_id)
    s.stop_id,
    s.stop_id AS stop_code,
    s.stop_name,
    NULL AS stop_desc,
    CAST(s.stop_latitude AS NUMERIC) / 1000000.0 AS stop_lat,
    CAST(s.stop_longitude AS NUMERIC) / 1000000.0 AS stop_lon,
    s.gtfs_area_id AS zone_id,
    NULL AS stop_url,
    0 AS location_type,
    NULL AS parent_station,
    0 AS wheelchair_boarding,
    NULL AS platform_code,
    s.gtfs_area_id AS area_id
FROM ties_stops s
WHERE s.stop_id IS NOT NULL
ORDER BY s.stop_id, s.stop_name;

-- 5. Stop Times
CREATE OR REPLACE VIEW ties_google_stop_times_vw AS
SELECT
    e.trip_id,
    LPAD(FLOOR(CAST(e.event_time AS INTEGER) / 3600)::TEXT, 2, '0') || ':' ||
    LPAD(FLOOR((CAST(e.event_time AS INTEGER) % 3600) / 60)::TEXT, 2, '0') || ':' ||
    LPAD((CAST(e.event_time AS INTEGER) % 60)::TEXT, 2, '0') AS arrival_time,
    LPAD(FLOOR(CAST(e.event_time AS INTEGER) / 3600)::TEXT, 2, '0') || ':' ||
    LPAD(FLOOR((CAST(e.event_time AS INTEGER) % 3600) / 60)::TEXT, 2, '0') || ':' ||
    LPAD((CAST(e.event_time AS INTEGER) % 60)::TEXT, 2, '0') AS departure_time,
    e.stop_id,
    CAST(e.trip_sequence AS INTEGER) AS stop_sequence,
    NULL AS stop_headsign,
    0 AS pickup_type,
    0 AS drop_off_type,
    NULL AS shape_dist_traveled,
    1 AS timepoint
FROM ties_trip_events e
WHERE e.event_type_id = '1'
ORDER BY e.trip_id, stop_sequence;

-- 6. Calendar
CREATE OR REPLACE VIEW ties_google_calendar_vw AS
SELECT DISTINCT
    st.service_type_id AS service_id,
    CASE WHEN st.monday_flag = 'Y' THEN 1 ELSE 0 END AS monday,
    CASE WHEN st.tuesday_flag = 'Y' THEN 1 ELSE 0 END AS tuesday,
    CASE WHEN st.wednesday_flag = 'Y' THEN 1 ELSE 0 END AS wednesday,
    CASE WHEN st.thursday_flag = 'Y' THEN 1 ELSE 0 END AS thursday,
    CASE WHEN st.friday_flag = 'Y' THEN 1 ELSE 0 END AS friday,
    CASE WHEN st.saturday_flag = 'Y' THEN 1 ELSE 0 END AS saturday,
    CASE WHEN st.sunday_flag = 'Y' THEN 1 ELSE 0 END AS sunday,
    TO_CHAR(CURRENT_DATE, 'YYYYMMDD') AS start_date,
    TO_CHAR(CURRENT_DATE + INTERVAL '1 year', 'YYYYMMDD') AS end_date
FROM ties_service_types st
ORDER BY service_id;

-- 7. Calendar Dates (empty for now)
CREATE OR REPLACE VIEW ties_google_calendar_dates_vw AS
SELECT
    NULL::TEXT AS service_id,
    NULL::TEXT AS date,
    NULL::INTEGER AS exception_type
WHERE FALSE;

-- 8. Feed Info
CREATE OR REPLACE VIEW ties_google_feed_info_vw AS
SELECT
    'RTD' AS feed_publisher_name,
    'https://www.rtd-denver.com' AS feed_publisher_url,
    'en' AS feed_lang,
    TO_CHAR(CURRENT_DATE, 'YYYYMMDD') AS feed_start_date,
    TO_CHAR(CURRENT_DATE + INTERVAL '1 year', 'YYYYMMDD') AS feed_end_date,
    '1.0' AS feed_version;

-- 9. Fare Media
CREATE OR REPLACE VIEW ties_google_fare_media_vw AS
SELECT
    fare_media_id,
    fare_media_name,
    CAST(fare_media_type AS INTEGER) AS fare_media_type
FROM ties_gtfs_fare_media
ORDER BY fare_media_id;

-- 10. Fare Products
CREATE OR REPLACE VIEW ties_google_fare_products_vw AS
SELECT
    fare_product_id,
    fare_product_name,
    CAST(amount AS NUMERIC(10,2)) AS amount,
    currency,
    fare_media_id
FROM ties_gtfs_fare_products
ORDER BY fare_product_id;

-- 11. Fare Leg Rules
CREATE OR REPLACE VIEW ties_google_fare_leg_rules_vw AS
SELECT
    leg_group_id,
    network_id,
    from_area_id,
    to_area_id,
    fare_product_id
FROM ties_gtfs_fare_leg_rules
ORDER BY fare_product_id;

-- 12. Fare Transfer Rules
CREATE OR REPLACE VIEW ties_google_fare_transfer_rules_vw AS
SELECT
    from_leg_group_id,
    to_leg_group_id,
    CAST(transfer_count AS INTEGER) AS transfer_count,
    CAST(duration_limit AS INTEGER) AS duration_limit,
    CAST(duration_limit_type AS INTEGER) AS duration_limit_type,
    CAST(fare_transfer_type AS INTEGER) AS fare_transfer_type,
    fare_product_id
FROM ties_gtfs_fare_transfer_rules
ORDER BY fare_product_id;

-- 13. Areas
CREATE OR REPLACE VIEW ties_google_areas_vw AS
SELECT
    area_id,
    area_name
FROM ties_gtfs_areas
ORDER BY area_id;

-- 14. Stop Areas
CREATE OR REPLACE VIEW ties_google_stop_areas_vw AS
SELECT DISTINCT
    s.gtfs_area_id AS area_id,
    s.stop_id
FROM ties_stops s
WHERE s.gtfs_area_id IS NOT NULL
ORDER BY area_id, stop_id;

-- 15. Networks
CREATE OR REPLACE VIEW ties_google_networks_vw AS
SELECT
    'standard_fare_network' AS network_id,
    'RTD Standard Fare Network' AS network_name;

-- 16. Route Networks
CREATE OR REPLACE VIEW ties_google_route_networks_vw AS
SELECT DISTINCT
    p.pattern_name AS route_id,
    'standard_fare_network' AS network_id
FROM ties_patterns p
ORDER BY route_id;

-- Verification
SELECT 'Views created successfully' AS status;
