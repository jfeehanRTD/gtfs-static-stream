package com.rtd.gtfs;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import java.io.BufferedReader;
import java.io.File;
import java.io.FileReader;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

/**
 * CSV Data Loader
 *
 * Loads CSV files from database/sample-data/ into PostgreSQL database.
 * Creates tables dynamically based on CSV headers and creates views for extraction.
 *
 * Usage:
 *   java -cp gtfs-static-stream.jar com.rtd.gtfs.CSVDataLoader
 */
public class CSVDataLoader {

    private static final Logger LOG = LoggerFactory.getLogger(CSVDataLoader.class);

    private static final String POSTGRES_URL = System.getenv().getOrDefault(
        "POSTGRES_URL", "jdbc:postgresql://localhost:5434/gtfs");
    private static final String POSTGRES_USER = System.getenv().getOrDefault(
        "POSTGRES_USER", "gtfs");
    private static final String POSTGRES_PASSWORD = System.getenv().getOrDefault(
        "POSTGRES_PASSWORD", "gtfsPassword123");
    private static final String DATA_DIR = System.getenv().getOrDefault(
        "DATA_DIR", "database/sample-data");

    public static void main(String[] args) throws Exception {
        LOG.info("=== GTFS CSV Data Loader Starting ===");
        LOG.info("Database: {}", POSTGRES_URL);
        LOG.info("Data Directory: {}", DATA_DIR);

        File dataDir = new File(DATA_DIR);
        if (!dataDir.exists() || !dataDir.isDirectory()) {
            LOG.error("Data directory not found: {}", DATA_DIR);
            System.exit(1);
        }

        // Get all CSV files
        File[] csvFiles = dataDir.listFiles((dir, name) -> name.endsWith(".csv"));
        if (csvFiles == null || csvFiles.length == 0) {
            LOG.error("No CSV files found in: {}", DATA_DIR);
            System.exit(1);
        }

        LOG.info("Found {} CSV files", csvFiles.length);

        try (Connection conn = DriverManager.getConnection(POSTGRES_URL, POSTGRES_USER, POSTGRES_PASSWORD)) {
            LOG.info("Connected to PostgreSQL database");

            int totalRows = 0;
            for (File csvFile : csvFiles) {
                int rows = loadCSVFile(conn, csvFile);
                totalRows += rows;
            }

            LOG.info("=== CSV Data Loading Complete ===");
            LOG.info("Total rows loaded: {}", String.format("%,d", totalRows));

        } catch (SQLException e) {
            LOG.error("Database error: {}", e.getMessage(), e);
            throw e;
        }
    }

    private static int loadCSVFile(Connection conn, File csvFile) throws Exception {
        String filename = csvFile.getName().replace(".csv", "");
        LOG.info("Processing {}...", filename);

        // Read CSV header
        List<String> columns = new ArrayList<>();
        try (BufferedReader reader = new BufferedReader(new FileReader(csvFile))) {
            String headerLine = reader.readLine();
            if (headerLine == null) {
                LOG.warn("Empty CSV file: {}", filename);
                return 0;
            }

            // Parse CSV header (handle quoted columns)
            for (String col : parseCSVLine(headerLine)) {
                columns.add(col.trim());
            }
        }

        String tableName = filename + "_data";
        String viewName = "ties_google_" + filename.replace("gtfs_", "") + "_vw";

        // Drop existing table
        try (Statement stmt = conn.createStatement()) {
            stmt.execute("DROP TABLE IF EXISTS " + tableName + " CASCADE");
        }

        // Create table with all TEXT columns
        StringBuilder createSQL = new StringBuilder("CREATE TABLE " + tableName + " (");
        for (int i = 0; i < columns.size(); i++) {
            if (i > 0) createSQL.append(", ");
            createSQL.append("\"").append(columns.get(i)).append("\" TEXT");
        }
        createSQL.append(")");

        try (Statement stmt = conn.createStatement()) {
            stmt.execute(createSQL.toString());
        }

        // Load CSV data
        int rowCount = 0;
        try (BufferedReader reader = new BufferedReader(new FileReader(csvFile))) {
            // Skip header
            reader.readLine();

            // Prepare INSERT statement
            StringBuilder insertSQL = new StringBuilder("INSERT INTO " + tableName + " VALUES (");
            for (int i = 0; i < columns.size(); i++) {
                if (i > 0) insertSQL.append(", ");
                insertSQL.append("?");
            }
            insertSQL.append(")");

            try (PreparedStatement pstmt = conn.prepareStatement(insertSQL.toString())) {
                String line;
                while ((line = reader.readLine()) != null) {
                    List<String> values = parseCSVLine(line);

                    // Set parameters
                    for (int i = 0; i < columns.size(); i++) {
                        String value = i < values.size() ? values.get(i) : "";
                        pstmt.setString(i + 1, value);
                    }

                    pstmt.executeUpdate();
                    rowCount++;

                    if (rowCount % 10000 == 0) {
                        LOG.info("  Loaded {} rows...", String.format("%,d", rowCount));
                    }
                }
            }
        }

        // Create view
        String viewSQL = "CREATE OR REPLACE VIEW " + viewName + " AS SELECT * FROM " + tableName;
        try (Statement stmt = conn.createStatement()) {
            stmt.execute(viewSQL);
        }

        LOG.info("  ✅ Loaded {} rows", String.format("%,d", rowCount));
        return rowCount;
    }

    /**
     * Parse CSV line handling quoted fields
     */
    private static List<String> parseCSVLine(String line) {
        List<String> result = new ArrayList<>();
        StringBuilder current = new StringBuilder();
        boolean inQuotes = false;

        for (int i = 0; i < line.length(); i++) {
            char c = line.charAt(i);

            if (c == '"') {
                if (inQuotes && i + 1 < line.length() && line.charAt(i + 1) == '"') {
                    // Escaped quote
                    current.append('"');
                    i++;
                } else {
                    // Toggle quote mode
                    inQuotes = !inQuotes;
                }
            } else if (c == ',' && !inQuotes) {
                // End of field
                result.add(current.toString());
                current = new StringBuilder();
            } else {
                current.append(c);
            }
        }

        // Add last field
        result.add(current.toString());
        return result;
    }
}
