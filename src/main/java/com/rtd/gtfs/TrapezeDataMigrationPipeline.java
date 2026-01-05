package com.rtd.gtfs;

import com.rtd.gtfs.trapeze.TrapezeSourceConnector;
import com.rtd.gtfs.trapeze.TrapezeSinkConnector;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import java.io.IOException;
import java.sql.Connection;
import java.sql.DriverManager;
import java.util.List;
import java.util.Map;

/**
 * Data migration pipeline to extract transit data from Oracle Trapeze database
 * and load it into PostgreSQL or JSON files.
 *
 * Trapeze is the source system for TIES - contains raw scheduling data including:
 * - Stops and stop patterns
 * - Trips and schedules
 * - Routes and lines
 * - Runboard/signup periods
 *
 * This pipeline supports two output modes:
 * 1. PostgreSQL: For database storage and SQL querying
 * 2. JSON: For offline processing without VPN (similar to GTFS JSON data sinks)
 *
 * Usage:
 *   ./gradlew runTrapezeMigration -Prunboard=Aug25 -PoutputMode=postgres
 *   ./gradlew runTrapezeMigration -Prunboard=Aug25 -PoutputMode=json
 *   ./gradlew runTrapezeMigration -Prunboard=Aug25 -PoutputMode=both
 */
public class TrapezeDataMigrationPipeline {

    private static final Logger LOG = LoggerFactory.getLogger(TrapezeDataMigrationPipeline.class);

    // Oracle Trapeze connection configuration
    private static final String ORACLE_JDBC_URL = System.getenv("TRAPEZE_URL");
    private static final String ORACLE_USER = System.getenv("TRAPEZE_USER");
    private static final String ORACLE_PASSWORD = System.getenv("TRAPEZE_PASSWORD");

    // PostgreSQL connection configuration
    private static final String POSTGRES_JDBC_URL = System.getenv("POSTGRES_TRAPEZE_URL");
    private static final String POSTGRES_USER = System.getenv("POSTGRES_TRAPEZE_USER");
    private static final String POSTGRES_PASSWORD = System.getenv("POSTGRES_TRAPEZE_PASSWORD");

    // Output configuration
    private static final String JSON_OUTPUT_DIR = System.getenv().getOrDefault("TRAPEZE_JSON_DIR", "data/trapeze-json");

    public static void main(String[] args) throws Exception {
        // Get runboard from command line args or system property
        String runboard = System.getProperty("runboard", null);
        if (args.length > 0) {
            runboard = args[0];
        }

        // Get output mode: postgres, json, or both
        String outputMode = System.getProperty("outputMode", "postgres");
        if (args.length > 1) {
            outputMode = args[1].toLowerCase();
        }

        if (!outputMode.equals("postgres") && !outputMode.equals("json") && !outputMode.equals("both")) {
            LOG.error("Invalid output mode: {}. Must be postgres, json, or both", outputMode);
            System.exit(1);
        }

        LOG.info("=== Trapeze Data Migration Pipeline Starting ===");
        LOG.info("Runboard: {}", runboard != null ? runboard : "LATEST");
        LOG.info("Output Mode: {}", outputMode);
        LOG.info("Source: Oracle Trapeze @ {}", ORACLE_JDBC_URL);

        if (outputMode.equals("postgres") || outputMode.equals("both")) {
            LOG.info("Target: PostgreSQL @ {}", POSTGRES_JDBC_URL);
        }
        if (outputMode.equals("json") || outputMode.equals("both")) {
            LOG.info("Target: JSON @ {}", JSON_OUTPUT_DIR);
        }

        Connection trapezeConn = null;
        Connection postgresConn = null;

        try {
            // Connect to Oracle Trapeze
            LOG.info("Connecting to Oracle Trapeze database...");
            Class.forName("oracle.jdbc.OracleDriver");
            trapezeConn = DriverManager.getConnection(ORACLE_JDBC_URL, ORACLE_USER, ORACLE_PASSWORD);
            TrapezeSourceConnector trapezeSource = new TrapezeSourceConnector(trapezeConn);
            LOG.info("Connected to Trapeze: {}", trapezeSource.getDatabaseVersion());

            // Get runboard (use latest if not specified)
            if (runboard == null) {
                runboard = trapezeSource.getLatestRunboard();
                LOG.info("Using latest production runboard: {}", runboard);
            }

            // Verify connections
            if (!trapezeSource.testConnection()) {
                throw new RuntimeException("Trapeze connection test failed");
            }

            TrapezeSinkConnector postgresSink = null;

            // Connect to PostgreSQL if needed
            if (outputMode.equals("postgres") || outputMode.equals("both")) {
                LOG.info("Connecting to PostgreSQL database...");
                Class.forName("org.postgresql.Driver");
                postgresConn = DriverManager.getConnection(POSTGRES_JDBC_URL, POSTGRES_USER, POSTGRES_PASSWORD);
                postgresSink = new TrapezeSinkConnector(postgresConn);
                LOG.info("Connected to PostgreSQL: {}", postgresSink.getDatabaseVersion());

                if (!postgresSink.testConnection()) {
                    throw new RuntimeException("PostgreSQL connection test failed");
                }
            }

            // Execute migration
            migrateTables(trapezeSource, postgresSink, runboard, outputMode);

            LOG.info("=== Migration Completed Successfully ===");

        } catch (Exception e) {
            LOG.error("Migration failed: {}", e.getMessage(), e);
            throw e;
        } finally {
            if (trapezeConn != null && !trapezeConn.isClosed()) {
                trapezeConn.close();
                LOG.info("Trapeze connection closed");
            }
            if (postgresConn != null && !postgresConn.isClosed()) {
                postgresConn.close();
                LOG.info("PostgreSQL connection closed");
            }
        }
    }

    /**
     * Migrate all Trapeze tables
     */
    private static void migrateTables(TrapezeSourceConnector source,
                                      TrapezeSinkConnector sink,
                                      String runboard,
                                      String outputMode) throws Exception {
        LOG.info("=== Starting Table Migration ===");

        int totalRows = 0;

        // === Phase 1: Simple Tables (Schema-independent) ===
        LOG.info("--- Phase 1: Runboard and Route Metadata ---");

        // Signup periods (simplest - no dependencies)
        totalRows += migrateTable(source, sink,
            "trapeze_signup_periods",
            () -> source.extractSignupPeriods(runboard),
            true,
            outputMode);

        // Master lines (routes - no dependencies)
        totalRows += migrateTable(source, sink,
            "trapeze_master_lines",
            () -> source.extractMasterLines(),
            true,
            outputMode);

        // === Phase 2: Pattern and Line Data ===
        LOG.info("--- Phase 2: Patterns and Lines ---");

        // Master patterns
        totalRows += migrateTable(source, sink,
            "trapeze_master_patterns",
            () -> source.extractMasterPatterns(runboard),
            true,
            outputMode);

        // Lines (route directions)
        totalRows += migrateTable(source, sink,
            "trapeze_lines",
            () -> source.extractLines(runboard),
            true,
            outputMode);

        // === Phase 3: Trip Data ===
        LOG.info("--- Phase 3: Trips ---");

        // Trips
        totalRows += migrateTable(source, sink,
            "trapeze_trips",
            () -> source.extractTrips(runboard),
            true,
            outputMode);

        // === Phase 4: Stop Data (Fixed for actual Trapeze schema) ===
        LOG.info("--- Phase 4: Stops and Stop Patterns ---");

        // Active stops (using corrected query)
        totalRows += migrateTable(source, sink,
            "trapeze_active_stops",
            () -> source.extractStops(runboard),
            true,
            outputMode);

        // Stop patterns
        totalRows += migrateTable(source, sink,
            "trapeze_stop_pattern",
            () -> source.extractStopPattern(runboard),
            true,
            outputMode);

        // Line stops
        totalRows += migrateTable(source, sink,
            "trapeze_line_stops",
            () -> source.extractLineStops(runboard),
            true,
            outputMode);

        // Note: stoppatternflags table doesn't exist - using linestop.stopflag instead

        // === Summary ===
        LOG.info("=== Migration Summary ===");
        LOG.info("Total rows migrated: {}", totalRows);
        LOG.info("Runboard: {}", runboard);
        LOG.info("Output mode: {}", outputMode);

        // Verify data
        if (outputMode.equals("postgres") || outputMode.equals("both")) {
            LOG.info("--- PostgreSQL Verification ---");
            verifyPostgresMigration(sink);
        }
    }

    /**
     * Migrate a single table
     */
    private static int migrateTable(TrapezeSourceConnector source,
                                    TrapezeSinkConnector sink,
                                    String tableName,
                                    TableExtractor extractor,
                                    boolean truncate,
                                    String outputMode) throws Exception {
        LOG.info("Migrating table: {}", tableName);

        try {
            // Extract from Trapeze
            List<Map<String, Object>> rows = extractor.extract();

            if (rows.isEmpty()) {
                LOG.warn("No data extracted from Trapeze for table: {}", tableName);
                return 0;
            }

            int rowCount = rows.size();

            // Output to PostgreSQL if requested
            if ((outputMode.equals("postgres") || outputMode.equals("both")) && sink != null) {
                // Check if table exists
                if (!sink.tableExists(tableName)) {
                    LOG.warn("Table does not exist in PostgreSQL: {}", tableName);
                    LOG.warn("Skipping PostgreSQL load for: {}", tableName);
                } else {
                    // Truncate if requested
                    if (truncate) {
                        sink.truncateTable(tableName);
                    }

                    // Load into PostgreSQL
                    int inserted = sink.insertRows(tableName, rows);

                    // Verify
                    long pgCount = sink.getRowCount(tableName);
                    LOG.info("PostgreSQL: {} rows inserted, {} total rows in table {}",
                        inserted, pgCount, tableName);
                }
            }

            // Output to JSON if requested
            if (outputMode.equals("json") || outputMode.equals("both")) {
                if (sink != null) {
                    sink.exportToJson(tableName, rows, JSON_OUTPUT_DIR);
                } else {
                    // Create temporary sink for JSON export only
                    TrapezeSinkConnector jsonSink = new TrapezeSinkConnector(null);
                    jsonSink.exportToJson(tableName, rows, JSON_OUTPUT_DIR);
                }
            }

            LOG.info("Table {} migration complete: {} rows", tableName, rowCount);
            return rowCount;

        } catch (Exception e) {
            LOG.error("Error migrating table {}: {}", tableName, e.getMessage(), e);
            throw e;
        }
    }

    /**
     * Verify PostgreSQL migration results
     */
    private static void verifyPostgresMigration(TrapezeSinkConnector sink) throws Exception {
        String[] tables = {
            "trapeze_active_stops",
            "trapeze_stop_pattern",
            "trapeze_stop_pattern_flags",
            "trapeze_line_stops",
            "trapeze_trips",
            "trapeze_lines",
            "trapeze_master_lines",
            "trapeze_master_patterns",
            "trapeze_signup_periods"
        };

        for (String table : tables) {
            try {
                if (sink.tableExists(table)) {
                    long count = sink.getRowCount(table);
                    LOG.info("✓ {}: {} rows", table, count);
                } else {
                    LOG.warn("✗ {}: Table does not exist", table);
                }
            } catch (Exception e) {
                LOG.error("✗ {}: Error - {}", table, e.getMessage());
            }
        }
    }

    /**
     * Functional interface for table extraction
     */
    @FunctionalInterface
    private interface TableExtractor {
        List<Map<String, Object>> extract() throws Exception;
    }
}
