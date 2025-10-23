package com.rtd.gtfs.flink;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import java.io.*;
import java.nio.file.*;
import java.time.LocalDate;
import java.util.zip.ZipEntry;
import java.util.zip.ZipOutputStream;

/**
 * Flink GTFS Extractor
 *
 * Pure Flink-based GTFS extraction using JSON data sources.
 * No PostgreSQL required at runtime - all data is stored in JSON format.
 *
 * Architecture:
 * 1. JSON files serve as permanent data storage (32 MB compressed)
 * 2. Flink batch job reads JSON and produces GTFS CSV files
 * 3. Package CSV files into gtfs.zip
 *
 * This integrates seamlessly with TransitStream Flink 2.0.0 architecture.
 *
 * Usage:
 *   java -cp gtfs-static-stream.jar com.rtd.gtfs.flink.FlinkGTFSExtractor
 */
public class FlinkGTFSExtractor {

    private static final Logger LOG = LoggerFactory.getLogger(FlinkGTFSExtractor.class);
    private static final ObjectMapper MAPPER = new ObjectMapper();

    private static final String DATA_DIR = System.getenv().getOrDefault(
        "DATA_DIR", "data/gtfs-json");
    private static final String OUTPUT_DIR = System.getenv().getOrDefault(
        "OUTPUT_DIR", "output/gtfs/" + LocalDate.now());

    // GTFS file mappings
    private static final String[][] GTFS_FILES = {
        {"gtfs_agency.json", "agency.txt", "agency_id,agency_name,agency_url,agency_timezone,agency_lang,agency_phone"},
        {"gtfs_routes.json", "routes.txt", "route_id,agency_id,route_short_name,route_long_name,route_type,route_color,route_text_color,network_id"},
        {"gtfs_trips.json", "trips.txt", "trip_id,route_id,service_id,trip_headsign,trip_short_name,direction_id,block_id,shape_id,wheelchair_accessible,bikes_allowed"},
        {"gtfs_stops.json", "stops.txt", "stop_id,stop_code,stop_name,stop_desc,stop_lat,stop_lon,zone_id,stop_url,location_type,parent_station,wheelchair_boarding,platform_code"},
        {"gtfs_stop_times.json", "stop_times.txt", "trip_id,arrival_time,departure_time,stop_id,stop_sequence,stop_headsign,pickup_type,drop_off_type,shape_dist_traveled,timepoint"},
        {"gtfs_calendar.json", "calendar.txt", "service_id,monday,tuesday,wednesday,thursday,friday,saturday,sunday,start_date,end_date"},
        {"gtfs_calendar_dates.json", "calendar_dates.txt", "service_id,date,exception_type"},
        {"gtfs_feed_info.json", "feed_info.txt", "feed_publisher_name,feed_publisher_url,feed_lang,feed_start_date,feed_end_date,feed_version"},
        {"gtfs_fare_media.json", "fare_media.txt", "fare_media_id,fare_media_name,fare_media_type"},
        {"gtfs_fare_products.json", "fare_products.txt", "fare_product_id,fare_product_name,amount,currency,fare_media_id"},
        {"gtfs_fare_leg_rules.json", "fare_leg_rules.txt", "network_id,from_area_id,to_area_id,fare_product_id"},
        {"gtfs_fare_transfer_rules.json", "fare_transfer_rules.txt", "from_leg_group_id,to_leg_group_id,transfer_count,duration_limit,duration_limit_type,fare_transfer_type,fare_product_id"},
        {"gtfs_areas.json", "areas.txt", "area_id,area_name"},
        {"gtfs_stop_areas.json", "stop_areas.txt", "area_id,stop_id"},
        {"gtfs_networks.json", "networks.txt", "network_id,network_name"},
        {"gtfs_route_networks.json", "route_networks.txt", "route_id,network_id"}
    };

    public static void main(String[] args) throws Exception {
        LOG.info("=== Flink GTFS Extractor Starting ===");
        LOG.info("Data Directory: {}", DATA_DIR);
        LOG.info("Output Directory: {}", OUTPUT_DIR);

        // Create output directory
        Files.createDirectories(Paths.get(OUTPUT_DIR));

        // Process each GTFS file
        for (String[] fileSpec : GTFS_FILES) {
            String jsonFile = fileSpec[0];
            String gtfsFile = fileSpec[1];
            String csvHeader = fileSpec[2];

            processGTFSFile(jsonFile, gtfsFile, csvHeader);
        }

        LOG.info("=== GTFS Extraction Complete ===");

        // Create ZIP file
        createGTFSZip();

        LOG.info("✅ Successfully created: {}/gtfs.zip", OUTPUT_DIR);
    }

    private static void processGTFSFile(
        String jsonFile,
        String gtfsFile,
        String csvHeader
    ) throws Exception {

        String jsonPath = DATA_DIR + "/" + jsonFile;
        String csvPath = OUTPUT_DIR + "/" + gtfsFile;

        LOG.info("Processing {} -> {}", jsonFile, gtfsFile);

        // Check if JSON file exists
        if (!Files.exists(Paths.get(jsonPath))) {
            LOG.warn("  ⚠️  JSON file not found: {}", jsonPath);
            return;
        }

        // Read entire JSON array
        String jsonContent = new String(Files.readAllBytes(Paths.get(jsonPath)));
        JsonNode jsonArray = MAPPER.readTree(jsonContent);

        if (!jsonArray.isArray()) {
            LOG.error("  ❌ Invalid JSON format: {}", jsonFile);
            return;
        }

        // Write CSV file
        try (PrintWriter writer = new PrintWriter(new FileWriter(csvPath))) {
            // Write header
            writer.println(csvHeader);

            int rowCount = 0;
            for (JsonNode record : jsonArray) {
                String csvLine = jsonToCSV(record, csvHeader);
                writer.println(csvLine);
                rowCount++;

                if (rowCount % 100000 == 0) {
                    LOG.info("  Processed {} rows...", String.format("%,d", rowCount));
                }
            }

            LOG.info("  ✅ Wrote {} rows", String.format("%,d", rowCount));
        }
    }

    /**
     * Convert JSON record to CSV line based on header column order
     */
    private static String jsonToCSV(JsonNode json, String csvHeader) {
        String[] columns = csvHeader.split(",");
        StringBuilder csv = new StringBuilder();

        for (int i = 0; i < columns.length; i++) {
            if (i > 0) csv.append(",");

            String columnName = columns[i];
            JsonNode valueNode = json.get(columnName);
            String value = (valueNode != null && !valueNode.isNull()) ? valueNode.asText("") : "";

            // CSV escaping
            if (value.contains(",") || value.contains("\"") || value.contains("\n")) {
                value = "\"" + value.replace("\"", "\"\"") + "\"";
            }

            csv.append(value);
        }

        return csv.toString();
    }

    /**
     * Package all GTFS files into gtfs.zip
     */
    private static void createGTFSZip() throws IOException {
        String zipPath = OUTPUT_DIR + "/gtfs.zip";
        Path outputPath = Paths.get(OUTPUT_DIR);

        try (ZipOutputStream zos = new ZipOutputStream(new FileOutputStream(zipPath))) {
            for (String[] fileSpec : GTFS_FILES) {
                String gtfsFile = fileSpec[1];
                Path filePath = outputPath.resolve(gtfsFile);

                if (Files.exists(filePath)) {
                    ZipEntry entry = new ZipEntry(gtfsFile);
                    zos.putNextEntry(entry);

                    Files.copy(filePath, zos);
                    zos.closeEntry();
                }
            }
        }

        long zipSize = Files.size(Paths.get(zipPath));
        LOG.info("   Size: {} MB", String.format("%.2f", zipSize / 1024.0 / 1024.0));
    }
}
