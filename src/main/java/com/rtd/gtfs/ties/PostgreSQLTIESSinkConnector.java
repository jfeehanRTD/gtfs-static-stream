package com.rtd.gtfs.ties;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import java.sql.*;
import java.util.List;
import java.util.Map;

/**
 * Connector for loading data into PostgreSQL TIES database.
 * Handles batch inserts with proper data type conversions.
 */
public class PostgreSQLTIESSinkConnector {

    private static final Logger LOG = LoggerFactory.getLogger(PostgreSQLTIESSinkConnector.class);

    private final Connection connection;

    public PostgreSQLTIESSinkConnector(Connection connection) {
        this.connection = connection;
    }

    /**
     * Insert rows into PostgreSQL table with batch processing.
     * Auto-creates table or adds missing columns if needed.
     */
    public int insertRows(String tableName, List<Map<String, Object>> rows) throws SQLException {
        if (rows == null || rows.isEmpty()) {
            LOG.warn("No rows to insert into {}", tableName);
            return 0;
        }

        // Get column names from first row
        Map<String, Object> firstRow = rows.get(0);
        String[] columnNames = firstRow.keySet().toArray(new String[0]);

        // Ensure table exists with all required columns
        ensureTableSchema(tableName, columnNames);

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

                    // Handle null values and type conversion
                    if (value == null) {
                        pstmt.setNull(i + 1, Types.NULL);
                    } else if (value instanceof Number) {
                        // Handle numeric types properly
                        if (value instanceof java.math.BigDecimal) {
                            pstmt.setBigDecimal(i + 1, (java.math.BigDecimal) value);
                        } else if (value instanceof Double || value instanceof Float) {
                            pstmt.setDouble(i + 1, ((Number) value).doubleValue());
                        } else {
                            pstmt.setLong(i + 1, ((Number) value).longValue());
                        }
                    } else if (value instanceof java.sql.Timestamp) {
                        pstmt.setTimestamp(i + 1, (java.sql.Timestamp) value);
                    } else if (value instanceof java.sql.Date) {
                        pstmt.setDate(i + 1, (java.sql.Date) value);
                    } else {
                        pstmt.setString(i + 1, value.toString());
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

    /**
     * Ensure the table exists with all required columns.
     * Creates table if it doesn't exist, or adds missing columns.
     */
    private void ensureTableSchema(String tableName, String[] requiredColumns) throws SQLException {
        if (!tableExists(tableName)) {
            // Create table with all columns as TEXT
            createTable(tableName, requiredColumns);
        } else {
            // Add any missing columns
            addMissingColumns(tableName, requiredColumns);
        }
    }

    /**
     * Create a new table with all columns as TEXT type
     */
    private void createTable(String tableName, String[] columns) throws SQLException {
        StringBuilder sql = new StringBuilder("CREATE TABLE ");
        sql.append(tableName).append(" (");
        sql.append("id SERIAL PRIMARY KEY");

        for (String col : columns) {
            sql.append(", ").append(col).append(" TEXT");
        }
        sql.append(")");

        LOG.info("Creating table: {}", tableName);
        try (Statement stmt = connection.createStatement()) {
            stmt.execute(sql.toString());
        }
        LOG.info("Table created: {}", tableName);
    }

    /**
     * Add missing columns to an existing table
     */
    private void addMissingColumns(String tableName, String[] requiredColumns) throws SQLException {
        // Get existing columns
        java.util.Set<String> existingColumns = new java.util.HashSet<>();
        String sql = "SELECT column_name FROM information_schema.columns WHERE table_name = ?";

        try (PreparedStatement pstmt = connection.prepareStatement(sql)) {
            pstmt.setString(1, tableName.toLowerCase());
            try (ResultSet rs = pstmt.executeQuery()) {
                while (rs.next()) {
                    existingColumns.add(rs.getString(1).toLowerCase());
                }
            }
        }

        // Add missing columns
        for (String col : requiredColumns) {
            if (!existingColumns.contains(col.toLowerCase())) {
                String alterSql = "ALTER TABLE " + tableName + " ADD COLUMN " + col + " TEXT";
                LOG.info("Adding column {} to table {}", col, tableName);
                try (Statement stmt = connection.createStatement()) {
                    stmt.execute(alterSql);
                }
            }
        }
    }
}
