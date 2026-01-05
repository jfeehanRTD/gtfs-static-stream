package com.rtd.gtfs.trapeze;

import com.fasterxml.jackson.databind.ObjectMapper;
import com.fasterxml.jackson.databind.SerializationFeature;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import java.io.File;
import java.io.IOException;
import java.sql.*;
import java.util.List;
import java.util.Map;

/**
 * Connector for loading Trapeze data into PostgreSQL or JSON files.
 * Supports both database storage and offline JSON export for VPN-free processing.
 */
public class TrapezeSinkConnector {

    private static final Logger LOG = LoggerFactory.getLogger(TrapezeSinkConnector.class);

    private final Connection connection;
    private final ObjectMapper objectMapper;

    public TrapezeSinkConnector(Connection connection) {
        this.connection = connection;
        this.objectMapper = new ObjectMapper();
        this.objectMapper.enable(SerializationFeature.INDENT_OUTPUT);
    }

    /**
     * Insert rows into PostgreSQL table with batch processing
     */
    public int insertRows(String tableName, List<Map<String, Object>> rows) throws SQLException {
        if (rows == null || rows.isEmpty()) {
            LOG.warn("No rows to insert into {}", tableName);
            return 0;
        }

        // Get column names from first row
        Map<String, Object> firstRow = rows.get(0);
        String[] columnNames = firstRow.keySet().toArray(new String[0]);

        // Build INSERT statement
        StringBuilder sql = new StringBuilder("INSERT INTO ");
        sql.append(tableName).append(" (");

        for (int i = 0; i < columnNames.length; i++) {
            sql.append(columnNames[i]);
            if (i < columnNames.length - 1) {
                sql.append(", ");
            }
        }

        sql.append(") VALUES (");
        for (int i = 0; i < columnNames.length; i++) {
            sql.append("?");
            if (i < columnNames.length - 1) {
                sql.append(", ");
            }
        }
        sql.append(")");

        LOG.info("Inserting {} rows into PostgreSQL: {}", rows.size(), tableName);

        int insertedCount = 0;
        int batchSize = 1000;

        try (PreparedStatement pstmt = connection.prepareStatement(sql.toString())) {
            connection.setAutoCommit(false);

            int currentBatch = 0;
            for (Map<String, Object> row : rows) {
                for (int i = 0; i < columnNames.length; i++) {
                    Object value = row.get(columnNames[i]);

                    // Handle null values
                    if (value == null) {
                        pstmt.setNull(i + 1, Types.NULL);
                    } else {
                        pstmt.setObject(i + 1, value);
                    }
                }

                pstmt.addBatch();
                currentBatch++;

                // Execute batch every N rows
                if (currentBatch >= batchSize) {
                    int[] result = pstmt.executeBatch();
                    insertedCount += result.length;
                    connection.commit();
                    currentBatch = 0;
                    LOG.info("Inserted {} / {} rows into {}", insertedCount, rows.size(), tableName);
                }
            }

            // Execute remaining batch
            if (currentBatch > 0) {
                int[] result = pstmt.executeBatch();
                insertedCount += result.length;
                connection.commit();
            }

            connection.setAutoCommit(true);
        } catch (SQLException e) {
            connection.rollback();
            connection.setAutoCommit(true);
            LOG.error("Error inserting rows into {}: {}", tableName, e.getMessage());
            throw e;
        }

        LOG.info("Successfully inserted {} rows into {}", insertedCount, tableName);
        return insertedCount;
    }

    /**
     * Export rows to JSON file
     */
    public void exportToJson(String tableName, List<Map<String, Object>> rows, String outputDir) throws IOException {
        if (rows == null || rows.isEmpty()) {
            LOG.warn("No rows to export for {}", tableName);
            return;
        }

        File dir = new File(outputDir);
        if (!dir.exists()) {
            dir.mkdirs();
        }

        File outputFile = new File(dir, tableName + ".json");
        LOG.info("Exporting {} rows to JSON: {}", rows.size(), outputFile.getAbsolutePath());

        objectMapper.writeValue(outputFile, rows);

        LOG.info("Successfully exported {} rows to {}", rows.size(), outputFile.getAbsolutePath());
    }

    /**
     * Truncate table before loading
     */
    public void truncateTable(String tableName) throws SQLException {
        String sql = "TRUNCATE TABLE " + tableName + " CASCADE";
        LOG.info("Truncating PostgreSQL table: {}", tableName);

        try (Statement stmt = connection.createStatement()) {
            stmt.execute(sql);
            LOG.info("Table truncated: {}", tableName);
        }
    }

    /**
     * Create table if it doesn't exist
     */
    public void createTableIfNotExists(String tableName, Map<String, String> schema) throws SQLException {
        if (tableExists(tableName)) {
            LOG.info("Table already exists: {}", tableName);
            return;
        }

        StringBuilder sql = new StringBuilder("CREATE TABLE ");
        sql.append(tableName).append(" (");

        int i = 0;
        for (Map.Entry<String, String> entry : schema.entrySet()) {
            sql.append(entry.getKey()).append(" ").append(entry.getValue());
            if (i < schema.size() - 1) {
                sql.append(", ");
            }
            i++;
        }

        sql.append(")");

        LOG.info("Creating table: {}", tableName);
        try (Statement stmt = connection.createStatement()) {
            stmt.execute(sql.toString());
            LOG.info("Table created: {}", tableName);
        }
    }

    /**
     * Check if table exists
     */
    public boolean tableExists(String tableName) throws SQLException {
        String sql = "SELECT EXISTS (SELECT 1 FROM information_schema.tables WHERE table_name = ?)";

        try (PreparedStatement pstmt = connection.prepareStatement(sql)) {
            pstmt.setString(1, tableName.toLowerCase());

            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    return rs.getBoolean(1);
                }
            }
        }

        return false;
    }

    /**
     * Get row count for table
     */
    public long getRowCount(String tableName) throws SQLException {
        String sql = "SELECT COUNT(*) FROM " + tableName;

        try (Statement stmt = connection.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {
            if (rs.next()) {
                return rs.getLong(1);
            }
        }

        return 0;
    }

    /**
     * Test PostgreSQL connection
     */
    public boolean testConnection() {
        try {
            return connection != null && !connection.isClosed();
        } catch (SQLException e) {
            LOG.error("Error testing PostgreSQL connection: {}", e.getMessage());
            return false;
        }
    }

    /**
     * Get PostgreSQL database version
     */
    public String getDatabaseVersion() throws SQLException {
        try (Statement stmt = connection.createStatement();
             ResultSet rs = stmt.executeQuery("SELECT version()")) {
            if (rs.next()) {
                return rs.getString(1);
            }
        }
        return "Unknown";
    }
}
