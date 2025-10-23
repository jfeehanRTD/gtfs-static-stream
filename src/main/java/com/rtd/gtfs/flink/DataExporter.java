package com.rtd.gtfs.flink;

import com.fasterxml.jackson.databind.ObjectMapper;
import com.fasterxml.jackson.databind.SerializationFeature;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import java.io.File;
import java.io.FileWriter;
import java.io.PrintWriter;
import java.sql.*;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/**
 * Flink Data Exporter
 *
 * One-time utility to export PostgreSQL GTFS views to JSON format.
 * This creates JSON data sinks that Flink can read for GTFS extraction.
 *
 * Usage:
 *   java -cp gtfs-static-stream.jar com.rtd.gtfs.flink.DataExporter
 */
public class DataExporter {

    private static final Logger LOG = LoggerFactory.getLogger(DataExporter.class);
    private static final ObjectMapper MAPPER = new ObjectMapper()
        .enable(SerializationFeature.INDENT_OUTPUT);

    private static final String POSTGRES_URL = System.getenv().getOrDefault(
        "POSTGRES_URL", "jdbc:postgresql://localhost:5433/ties");
    private static final String POSTGRES_USER = System.getenv().getOrDefault(
        "POSTGRES_USER", "ties");
    private static final String POSTGRES_PASSWORD = System.getenv().getOrDefault(
        "POSTGRES_PASSWORD", "TiesPassword123");
    private static final String OUTPUT_DIR = System.getenv().getOrDefault(
        "DATA_DIR", "data/gtfs-json");

    // GTFS views to export
    private static final String[] VIEWS = {
        "ties_google_agency_vw",
        "ties_google_routes_vw",
        "ties_google_trips_vw",
        "ties_google_stops_vw",
        "ties_google_stop_times_vw",
        "ties_google_calendar_vw",
        "ties_google_calendar_dates_vw",
        "ties_google_feed_info_vw",
        "ties_google_fare_media_vw",
        "ties_google_fare_products_vw",
        "ties_google_fare_leg_rules_vw",
        "ties_google_fare_transfer_rules_vw",
        "ties_google_areas_vw",
        "ties_google_stop_areas_vw",
        "ties_google_networks_vw",
        "ties_google_route_networks_vw"
    };

    public static void main(String[] args) throws Exception {
        LOG.info("=== Flink Data Exporter Starting ===");
        LOG.info("Database: {}", POSTGRES_URL);
        LOG.info("Output Directory: {}", OUTPUT_DIR);

        // Create output directory
        File outDir = new File(OUTPUT_DIR);
        if (!outDir.exists()) {
            outDir.mkdirs();
        }

        try (Connection conn = DriverManager.getConnection(POSTGRES_URL, POSTGRES_USER, POSTGRES_PASSWORD)) {
            LOG.info("Connected to PostgreSQL database");

            int totalRows = 0;
            for (String view : VIEWS) {
                int rows = exportView(conn, view);
                totalRows += rows;
            }

            LOG.info("=== Export Complete ===");
            LOG.info("Total rows exported: {}", String.format("%,d", totalRows));
            LOG.info("Output directory: {}", outDir.getAbsolutePath());

        } catch (SQLException e) {
            LOG.error("Database error: {}", e.getMessage(), e);
            throw e;
        }
    }

    private static int exportView(Connection conn, String viewName) throws Exception {
        // Determine output filename
        String filename = viewName.replace("ties_google_", "gtfs_").replace("_vw", "") + ".json";
        File outputFile = new File(OUTPUT_DIR, filename);

        LOG.info("Exporting {} to {}...", viewName, filename);

        List<Map<String, Object>> records = new ArrayList<>();

        // Handle special case for networks view (has column1, column2 instead of named columns)
        String sql;
        if (viewName.equals("ties_google_networks_vw")) {
            sql = "SELECT column1 AS network_id, column2 AS network_name FROM " + viewName;
        } else {
            sql = "SELECT * FROM " + viewName;
        }

        try (Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {

            ResultSetMetaData meta = rs.getMetaData();
            int columnCount = meta.getColumnCount();

            // Read all rows
            while (rs.next()) {
                Map<String, Object> record = new LinkedHashMap<>();

                for (int i = 1; i <= columnCount; i++) {
                    String columnName = meta.getColumnName(i);
                    Object value = rs.getObject(i);
                    record.put(columnName, value);
                }

                records.add(record);

                if (records.size() % 10000 == 0) {
                    LOG.info("  Loaded {} rows...", String.format("%,d", records.size()));
                }
            }
        }

        // Write JSON file
        try (PrintWriter writer = new PrintWriter(new FileWriter(outputFile))) {
            writer.println("[");
            for (int i = 0; i < records.size(); i++) {
                String json = MAPPER.writeValueAsString(records.get(i));
                writer.print("  " + json);
                if (i < records.size() - 1) {
                    writer.println(",");
                } else {
                    writer.println();
                }
            }
            writer.println("]");
        }

        LOG.info("  ✅ Exported {} rows ({} KB)",
            String.format("%,d", records.size()),
            String.format("%,d", outputFile.length() / 1024));

        return records.size();
    }
}
