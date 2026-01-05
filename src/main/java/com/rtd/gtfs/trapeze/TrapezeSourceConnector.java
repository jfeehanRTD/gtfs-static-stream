package com.rtd.gtfs.trapeze;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import java.sql.*;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * Connector for extracting data from Oracle Trapeze database.
 * Trapeze is the source system for TIES - contains raw transit scheduling data.
 *
 * Key Trapeze tables:
 * - stops: Physical stop locations
 * - stoppattern: Stop sequences for each pattern
 * - trips: Individual trip instances
 * - line/masterline: Route information
 * - signupperiods: Runboard definitions
 */
public class TrapezeSourceConnector {

    private static final Logger LOG = LoggerFactory.getLogger(TrapezeSourceConnector.class);

    private final Connection connection;

    public TrapezeSourceConnector(Connection connection) {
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

        LOG.info("Extracting from Trapeze: {} (batch size: {})", tableName, batchSize);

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
     * Extract custom query results
     */
    public List<Map<String, Object>> extractQuery(String queryName, String sql, int batchSize) throws SQLException {
        List<Map<String, Object>> rows = new ArrayList<>();

        LOG.info("Extracting custom query: {} (batch size: {})", queryName, batchSize);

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
                        if (value instanceof Clob) {
                            Clob clob = (Clob) value;
                            value = clob.getSubString(1, (int) clob.length());
                        }

                        row.put(columnName, value);
                    }

                    rows.add(row);
                    rowCount++;

                    if (rowCount % 10000 == 0) {
                        LOG.info("  ... extracted {} rows so far from {}", rowCount, queryName);
                    }
                }
            }
        }

        LOG.info("Extracted {} rows from query: {}", rows.size(), queryName);
        return rows;
    }

    // === Core Trapeze Tables ===

    /**
     * Extract stops table
     * All physical stop locations with coordinates
     */
    public List<Map<String, Object>> extractStops(String runboard) throws SQLException {
        // Active stops query - improved version from trapeze-query-new.sql
        String sql = buildActiveStopsQuery(runboard);
        return extractQuery("active_stops", sql, 5000);
    }

    /**
     * Extract stop patterns
     * Defines the sequence of stops for each pattern
     */
    public List<Map<String, Object>> extractStopPattern(String runboard) throws SQLException {
        String whereClause = String.format(
            "signid IN (SELECT signid FROM signupperiods WHERE signupname = '%s')",
            runboard
        );
        return extractTable("STOPPATTERN", whereClause, 10000);
    }

    /**
     * Extract stop pattern flags
     * Flags like node-only stops (stopflag = 3)
     */
    public List<Map<String, Object>> extractStopPatternFlags(String runboard) throws SQLException {
        String sql = String.format(
            "SELECT spf.* FROM STOPPATTERNFLAGS spf " +
            "WHERE EXISTS (" +
            "  SELECT 1 FROM STOPPATTERN sp " +
            "  JOIN SIGNUPPERIODS sup ON sp.signid = sup.signid " +
            "  WHERE sup.signupname = '%s' " +
            "  AND spf.patternid = sp.patternid" +
            ")",
            runboard
        );
        return extractQuery("stoppatternflags", sql, 5000);
    }

    /**
     * Extract line stops
     * Links stops to lines/routes
     */
    public List<Map<String, Object>> extractLineStops(String runboard) throws SQLException {
        String whereClause = String.format(
            "signid IN (SELECT signid FROM signupperiods WHERE signupname = '%s')",
            runboard
        );
        return extractTable("LINESTOP", whereClause, 10000);
    }

    /**
     * Extract trips
     * Individual trip instances
     */
    public List<Map<String, Object>> extractTrips(String runboard) throws SQLException {
        String whereClause = String.format(
            "signid IN (SELECT signid FROM signupperiods WHERE signupname = '%s')",
            runboard
        );
        return extractTable("TRIPS", whereClause, 20000);
    }

    /**
     * Extract lines (route directions)
     */
    public List<Map<String, Object>> extractLines(String runboard) throws SQLException {
        String sql = String.format(
            "SELECT l.* FROM LINE l " +
            "WHERE l.linedirid IN (" +
            "  SELECT DISTINCT t.linedirid FROM TRIPS t " +
            "  JOIN SIGNUPPERIODS sup ON t.signid = sup.signid " +
            "  WHERE sup.signupname = '%s'" +
            ")",
            runboard
        );
        return extractQuery("lines", sql, 1000);
    }

    /**
     * Extract master lines (routes)
     */
    public List<Map<String, Object>> extractMasterLines() throws SQLException {
        String whereClause = "lineabbr NOT IN ('WEST', 'NRTH', 'SOUT', 'PEGA', 'bert', 'SHUZ')";
        return extractTable("MASTERLINE", whereClause, 500);
    }

    /**
     * Extract master patterns
     */
    public List<Map<String, Object>> extractMasterPatterns(String runboard) throws SQLException {
        String sql = String.format(
            "SELECT mp.* FROM MASTERPATTERN mp " +
            "WHERE mp.patternid IN (" +
            "  SELECT DISTINCT t.patternid FROM TRIPS t " +
            "  JOIN SIGNUPPERIODS sup ON t.signid = sup.signid " +
            "  WHERE sup.signupname = '%s'" +
            ")",
            runboard
        );
        return extractQuery("masterpatterns", sql, 1000);
    }

    /**
     * Extract signup periods (runboards)
     */
    public List<Map<String, Object>> extractSignupPeriods(String runboard) throws SQLException {
        String whereClause = runboard != null
            ? String.format("signupname = '%s'", runboard)
            : null;
        return extractTable("SIGNUPPERIODS", whereClause, 100);
    }

    /**
     * Get latest production runboard name
     */
    public String getLatestRunboard() throws SQLException {
        String sql = "SELECT signupname FROM SIGNUPPERIODS " +
                    "WHERE signuptype = 'PRODUCTION' " +
                    "ORDER BY signid DESC " +
                    "FETCH FIRST 1 ROWS ONLY";

        try (PreparedStatement stmt = connection.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {
            if (rs.next()) {
                return rs.getString(1);
            }
        }

        throw new SQLException("No production runboard found in Trapeze");
    }

    /**
     * Build active stops query (improved version)
     * This query finds all stops that are:
     * 1. Assigned to a pattern
     * 2. Have at least one trip on that pattern
     * 3. Are not node-only stops (stopflag = 3)
     * 4. Are in the current production runboard
     */
    private String buildActiveStopsQuery(String runboard) {
        return String.format(
            "WITH " +
            "-- Reconstruct full stop sequence from pattern segments\n" +
            "pattern_stops AS (\n" +
            "    SELECT DISTINCT\n" +
            "        sp.linedirid,\n" +
            "        sp.signid,\n" +
            "        sp.patternid,\n" +
            "        sp.fromstopnum AS stopnum\n" +
            "    FROM stoppattern sp\n" +
            "    INNER JOIN signupperiods sup ON sup.signid = sp.signid\n" +
            "    WHERE sp.sequence = 1\n" +
            "        AND sup.signupname = '%s'\n" +
            "    \n" +
            "    UNION\n" +
            "    \n" +
            "    SELECT DISTINCT\n" +
            "        sp.linedirid,\n" +
            "        sp.signid,\n" +
            "        sp.patternid,\n" +
            "        sp.tostopnum AS stopnum\n" +
            "    FROM stoppattern sp\n" +
            "    INNER JOIN signupperiods sup ON sup.signid = sp.signid\n" +
            "    WHERE sup.signupname = '%s'\n" +
            "),\n" +
            "\n" +
            "-- Parent/station stops\n" +
            "station_stops AS (\n" +
            "    SELECT\n" +
            "        userlong10,\n" +
            "        stopabbr,\n" +
            "        stopname\n" +
            "    FROM stops\n" +
            "    WHERE stopname LIKE '{Par%%'\n" +
            "),\n" +
            "\n" +
            "-- Active patterns with trips (pre-filter to reduce join size)\n" +
            "active_patterns AS (\n" +
            "    SELECT DISTINCT\n" +
            "        t.signid,\n" +
            "        t.linedirid,\n" +
            "        t.patternid\n" +
            "    FROM trips t\n" +
            "    INNER JOIN signupperiods sup ON sup.signid = t.signid\n" +
            "    INNER JOIN line l ON t.linedirid = l.linedirid\n" +
            "    INNER JOIN masterline ml ON l.lineid = ml.lineid\n" +
            "    WHERE sup.signupname = '%s'\n" +
            "        AND ml.lineabbr NOT IN ('WEST', 'NRTH', 'SOUT', 'PEGA', 'bert', 'SHUZ')\n" +
            ")\n" +
            "\n" +
            "SELECT DISTINCT\n" +
            "    s.stopabbr AS stop_id,\n" +
            "    s.stopname AS stop_name,\n" +
            "    s.lon / 1000000.0 AS stop_lon,\n" +
            "    s.lat / 1000000.0 AS stop_lat,\n" +
            "    CASE\n" +
            "        WHEN s.sitename IS NULL THEN 'local_fare_zone'\n" +
            "        WHEN s.sitename = 'denver_bustang' THEN 'local_fare_zone'\n" +
            "        ELSE s.sitename\n" +
            "    END AS fare_zone,\n" +
            "    station.stopabbr AS station_stop,\n" +
            "    station.stopname AS station_stop_name,\n" +
            "    '' AS stop_address,\n" +
            "    s.userstring3 AS travel_direction,\n" +
            "    s.stopid,\n" +
            "    ls.stopnum,\n" +
            "    s.userlong10\n" +
            "FROM pattern_stops ps\n" +
            "INNER JOIN active_patterns ap\n" +
            "    ON ps.signid = ap.signid\n" +
            "    AND ps.linedirid = ap.linedirid\n" +
            "    AND ps.patternid = ap.patternid\n" +
            "INNER JOIN linestop ls\n" +
            "    ON ps.stopnum = ls.stopnum\n" +
            "    AND ps.signid = ls.signid\n" +
            "    AND ps.linedirid = ls.linedirid\n" +
            "INNER JOIN stops s\n" +
            "    ON ls.stopid = s.stopid\n" +
            "LEFT JOIN station_stops station\n" +
            "    ON s.userlong10 = station.userlong10\n" +
            "-- Exclude node-only stops (stopflag = 3 in LINESTOP table)\n" +
            "WHERE (ls.stopflag IS NULL OR ls.stopflag <> 3)\n" +
            "ORDER BY stop_id",
            runboard, runboard, runboard
        );
    }

    /**
     * Test Trapeze connection
     */
    public boolean testConnection() {
        try {
            return connection != null && !connection.isClosed();
        } catch (SQLException e) {
            LOG.error("Error testing Trapeze connection: {}", e.getMessage());
            return false;
        }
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
