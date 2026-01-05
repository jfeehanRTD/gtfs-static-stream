package com.rtd.gtfs.ties;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import java.sql.*;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * Connector for extracting data from Oracle TIES database.
 * Extracts only the tables needed for GTFS fare data generation.
 */
public class OracleTIESSourceConnector {

    private static final Logger LOG = LoggerFactory.getLogger(OracleTIESSourceConnector.class);

    private final Connection connection;

    public OracleTIESSourceConnector(Connection connection) {
        this.connection = connection;
    }

    /**
     * Extract all rows from a table as a list of maps
     */
    public List<Map<String, Object>> extractTable(String tableName, String whereClause, int batchSize) throws SQLException {
        List<Map<String, Object>> rows = new ArrayList<>();

        String sql = "SELECT * FROM " + tableName;
        if (whereClause != null && !whereClause.isEmpty()) {
            sql += " WHERE " + whereClause;
        }

        LOG.info("Extracting from Oracle: {} (batch size: {})", tableName, batchSize);

        try (PreparedStatement stmt = connection.prepareStatement(sql)) {
            stmt.setFetchSize(batchSize);

            try (ResultSet rs = stmt.executeQuery()) {
                ResultSetMetaData metaData = rs.getMetaData();
                int columnCount = metaData.getColumnCount();

                int rowCount = 0;
                while (rs.next()) {
                    Map<String, Object> row = new HashMap<>();

                    for (int i = 1; i <= columnCount; i++) {
                        String columnName = metaData.getColumnName(i).toLowerCase();
                        Object value = rs.getObject(i);

                        // Handle Oracle-specific types
                        // Temporarily commented out for build - requires Oracle JDBC driver
                        // if (value instanceof oracle.sql.TIMESTAMP) {
                        //     value = rs.getTimestamp(i);
                        // } else if (value instanceof oracle.sql.DATE) {
                        //     value = rs.getTimestamp(i);
                        // } else
                        if (value instanceof Clob) {
                            Clob clob = (Clob) value;
                            value = clob.getSubString(1, (int) clob.length());
                        }

                        row.put(columnName, value);
                    }

                    rows.add(row);
                    rowCount++;

                    // Log progress every 10000 rows
                    if (rowCount % 10000 == 0) {
                        LOG.info("  ... extracted {} rows so far from {}", rowCount, tableName);
                    }
                }
            }
        }

        LOG.info("Extracted {} rows from {}", rows.size(), tableName);
        return rows;
    }

    /**
     * Extract fare media table
     */
    public List<Map<String, Object>> extractFareMedia(String agency) throws SQLException {
        String whereClause = agency != null ? "agency_id = '" + agency + "'" : null;
        return extractTable("TIES.TIES_GTFS_FARE_MEDIA", whereClause, 1000);
    }

    /**
     * Extract fare products table
     */
    public List<Map<String, Object>> extractFareProducts(String agency) throws SQLException {
        String whereClause = agency != null ? "agency_id = '" + agency + "'" : null;
        return extractTable("TIES.TIES_GTFS_FARE_PRODUCTS", whereClause, 1000);
    }

    /**
     * Extract fare leg rules table
     */
    public List<Map<String, Object>> extractFareLegRules(String agency) throws SQLException {
        String whereClause = agency != null ? "agency_id = '" + agency + "'" : null;
        return extractTable("TIES.TIES_GTFS_FARE_LEG_RULES", whereClause, 1000);
    }

    /**
     * Extract fare transfer rules table
     */
    public List<Map<String, Object>> extractFareTransferRules(String agency) throws SQLException {
        String whereClause = agency != null ? "agency_id = '" + agency + "'" : null;
        return extractTable("TIES.TIES_GTFS_FARE_TRANSFER_RULES", whereClause, 1000);
    }

    /**
     * Extract areas table
     */
    public List<Map<String, Object>> extractAreas(String agency) throws SQLException {
        String whereClause = agency != null ? "agency_id = '" + agency + "'" : null;
        return extractTable("TIES.TIES_GTFS_AREAS", whereClause, 1000);
    }

    /**
     * Extract stops table (only rows with gtfs_area_id)
     */
    public List<Map<String, Object>> extractStops() throws SQLException {
        return extractTable("TIES.TIES_STOPS", "gtfs_area_id IS NOT NULL", 5000);
    }

    /**
     * Extract google runboard table
     */
    public List<Map<String, Object>> extractGoogleRunboard() throws SQLException {
        return extractTable("TIES.TIES_GOOGLE_RUNBOARD", null, 100);
    }

    /**
     * Extract runboards table (LATEST production runboard only for GTFS generation)
     * NOTE: Only extracts the most recent runboard to avoid processing years of historical data.
     * This reduces thousands of runboards down to just the current one needed for GTFS.
     */
    public List<Map<String, Object>> extractRunboards() throws SQLException {
        // Get only the latest runboard (highest ID = most recent)
        String whereClause = "runboard_status = 'PRODUCTION' " +
                            "AND runboard_id = (SELECT MAX(runboard_id) FROM TIES.TIES_RUNBOARDS WHERE runboard_status = 'PRODUCTION')";
        return extractTable("TIES.TIES_RUNBOARDS", whereClause, 10);
    }

    /**
     * Extract trip events table (for active runboards)
     */
    public List<Map<String, Object>> extractTripEvents(List<Long> runboardIds) throws SQLException {
        return extractTableWithBatchedIds("TIES.TIES_TRIP_EVENTS", "runboard_id", runboardIds, "event_type_id = 1", 10000);
    }

    /**
     * Extract trips table
     */
    public List<Map<String, Object>> extractTrips(List<Long> runboardIds) throws SQLException {
        return extractTableWithBatchedIds("TIES.TIES_RPT_TRIPS", "runboard_id", runboardIds, "route_type <> '0'", 10000);
    }

    /**
     * Extract route type categories
     */
    public List<Map<String, Object>> extractRouteTypeCategories() throws SQLException {
        return extractTable("TIES.TIES_ROUTE_TYPE_CATEGORIES", null, 100);
    }

    /**
     * Extract route type category links
     */
    public List<Map<String, Object>> extractRouteTypeCategoryLinks() throws SQLException {
        return extractTable("TIES.TIES_ROUTE_TYPE_CATEGORY_LINK", null, 1000);
    }

    /**
     * Extract trip event label rules
     */
    public List<Map<String, Object>> extractTripEventLabelRules() throws SQLException {
        return extractTable("TIES.TIES_TRIP_EVENT_LABEL_RULES", null, 1000);
    }

    /**
     * Extract pattern stops
     */
    public List<Map<String, Object>> extractPatternStops(List<Long> runboardIds) throws SQLException {
        return extractTableWithBatchedIds("TIES.TIES_PATTERN_STOPS", "runboard_id", runboardIds, null, 10000);
    }

    /**
     * Extract patterns (for active runboards)
     */
    public List<Map<String, Object>> extractPatterns(List<Long> runboardIds) throws SQLException {
        return extractTableWithBatchedIds("TIES.TIES_PATTERNS", "runboard_id", runboardIds, null, 10000);
    }

    /**
     * Extract service types (for active runboards)
     */
    public List<Map<String, Object>> extractServiceTypes(List<Long> runboardIds) throws SQLException {
        return extractTableWithBatchedIds("TIES.TIES_SERVICE_TYPES", "runboard_id", runboardIds, null, 1000);
    }

    /**
     * Extract route destinations
     */
    public List<Map<String, Object>> extractRouteDestinations() throws SQLException {
        return extractTable("TIES.TIES_ROUTE_DESTINATIONS", null, 1000);
    }

    /**
     * Extract route destination1 (alternative destination table)
     */
    public List<Map<String, Object>> extractRouteDestination1() throws SQLException {
        return extractTable("TIES.TIES_ROUTE_DESTINATION1", null, 1000);
    }

    /**
     * Extract comments (for active runboards)
     */
    public List<Map<String, Object>> extractComments(List<Long> runboardIds) throws SQLException {
        return extractTableWithBatchedIds("TIES.TIES_COMMENTS", "runboard_id", runboardIds, null, 10000);
    }

    /**
     * Test Oracle connection
     */
    public boolean testConnection() {
        try {
            return connection != null && !connection.isClosed();
        } catch (SQLException e) {
            LOG.error("Error testing Oracle connection: {}", e.getMessage());
            return false;
        }
    }

    /**
     * Extract table with batched IDs to avoid Oracle's 1000-item IN clause limit
     */
    private List<Map<String, Object>> extractTableWithBatchedIds(
            String tableName,
            String idColumnName,
            List<Long> ids,
            String additionalWhere,
            int batchSize) throws SQLException {

        if (ids == null || ids.isEmpty()) {
            LOG.warn("No IDs provided for {} extraction", tableName);
            return new ArrayList<>();
        }

        List<Map<String, Object>> allRows = new ArrayList<>();
        int totalIds = ids.size();
        int processed = 0;

        // Oracle has a limit of 1000 items in an IN clause
        final int ORACLE_IN_LIMIT = 1000;

        // Process in chunks of 1000
        for (int i = 0; i < totalIds; i += ORACLE_IN_LIMIT) {
            int end = Math.min(i + ORACLE_IN_LIMIT, totalIds);
            List<Long> batch = ids.subList(i, end);

            String idList = batch.stream()
                .map(String::valueOf)
                .reduce((a, b) -> a + "," + b)
                .orElse("");

            String whereClause = idColumnName + " IN (" + idList + ")";
            if (additionalWhere != null && !additionalWhere.trim().isEmpty()) {
                whereClause += " AND " + additionalWhere;
            }

            LOG.info("Extracting {} batch {}/{} ({} IDs)", tableName, (i/ORACLE_IN_LIMIT + 1),
                    (totalIds + ORACLE_IN_LIMIT - 1) / ORACLE_IN_LIMIT, batch.size());

            List<Map<String, Object>> batchRows = extractTable(tableName, whereClause, batchSize);
            allRows.addAll(batchRows);
            processed += batch.size();
        }

        LOG.info("Extracted {} total rows from {} (processed {} IDs)", allRows.size(), tableName, processed);
        return allRows;
    }

    /**
     * Get Oracle database version
     */
    public String getDatabaseVersion() throws SQLException {
        try (Statement stmt = connection.createStatement();
             ResultSet rs = stmt.executeQuery("SELECT banner FROM v$version WHERE ROWNUM = 1")) {
            if (rs.next()) {
                return rs.getString(1);
            }
        }
        return "Unknown";
    }
}
