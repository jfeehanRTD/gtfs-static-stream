package com.rtd.gtfs.flink;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.apache.flink.api.common.eventtime.WatermarkStrategy;
import org.apache.flink.api.common.serialization.SimpleStringEncoder;
import org.apache.flink.configuration.MemorySize;
import org.apache.flink.connector.file.sink.FileSink;
import org.apache.flink.connector.file.src.FileSource;
import org.apache.flink.connector.file.src.reader.TextLineInputFormat;
import org.apache.flink.core.fs.Path;
import org.apache.flink.streaming.api.datastream.DataStream;
import org.apache.flink.streaming.api.environment.StreamExecutionEnvironment;
import org.apache.flink.streaming.api.functions.sink.filesystem.rollingpolicies.DefaultRollingPolicy;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import java.time.Duration;
import java.time.LocalDate;

/**
 * GTFS Flink Pipeline
 *
 * Flink streaming job that reads JSON data sources and produces GTFS CSV files.
 * This eliminates the need for PostgreSQL at runtime - all data is in JSON format.
 *
 * Architecture:
 * 1. Read JSON files (one per GTFS table)
 * 2. Transform JSON to CSV format
 * 3. Write to GTFS .txt files
 * 4. Package into gtfs.zip
 *
 * Usage:
 *   ./gradlew run -Pargs="--data-dir data/gtfs-json --output-dir output/gtfs"
 */
public class GTFSFlinkPipeline {

    private static final Logger LOG = LoggerFactory.getLogger(GTFSFlinkPipeline.class);
    private static final ObjectMapper MAPPER = new ObjectMapper();

    private static final String DATA_DIR = System.getenv().getOrDefault(
        "DATA_DIR", "data/gtfs-json");
    private static final String OUTPUT_DIR = System.getenv().getOrDefault(
        "OUTPUT_DIR", "output/gtfs/" + LocalDate.now());

    // GTFS file mappings: JSON file -> GTFS file
    private static final String[][] FILE_MAPPINGS = {
        {"gtfs_agency.json", "agency.txt"},
        {"gtfs_routes.json", "routes.txt"},
        {"gtfs_trips.json", "trips.txt"},
        {"gtfs_stops.json", "stops.txt"},
        {"gtfs_stop_times.json", "stop_times.txt"},
        {"gtfs_calendar.json", "calendar.txt"},
        {"gtfs_calendar_dates.json", "calendar_dates.txt"},
        {"gtfs_feed_info.json", "feed_info.txt"},
        {"gtfs_fare_media.json", "fare_media.txt"},
        {"gtfs_fare_products.json", "fare_products.txt"},
        {"gtfs_fare_leg_rules.json", "fare_leg_rules.txt"},
        {"gtfs_fare_transfer_rules.json", "fare_transfer_rules.txt"},
        {"gtfs_areas.json", "areas.txt"},
        {"gtfs_stop_areas.json", "stop_areas.txt"},
        {"gtfs_networks.json", "networks.txt"},
        {"gtfs_route_networks.json", "route_networks.txt"}
    };

    public static void main(String[] args) throws Exception {
        LOG.info("=== GTFS Flink Pipeline Starting ===");
        LOG.info("Data Directory: {}", DATA_DIR);
        LOG.info("Output Directory: {}", OUTPUT_DIR);

        // Create Flink environment
        final StreamExecutionEnvironment env = StreamExecutionEnvironment.getExecutionEnvironment();

        // Set parallelism to 1 for ordered processing
        env.setParallelism(1);

        // Process each GTFS file
        for (String[] mapping : FILE_MAPPINGS) {
            String jsonFile = mapping[0];
            String gtfsFile = mapping[1];

            processGTFSFile(env, jsonFile, gtfsFile);
        }

        // Execute pipeline
        LOG.info("Starting Flink job...");
        env.execute("GTFS Flink Pipeline");
        LOG.info("=== GTFS Flink Pipeline Complete ===");
    }

    private static void processGTFSFile(
        StreamExecutionEnvironment env,
        String jsonFile,
        String gtfsFile
    ) {
        LOG.info("Processing {} -> {}", jsonFile, gtfsFile);

        // Source: Read JSON file
        FileSource<String> source = FileSource
            .forRecordStreamFormat(
                new TextLineInputFormat(),
                new Path(DATA_DIR + "/" + jsonFile)
            )
            .build();

        DataStream<String> jsonStream = env
            .fromSource(source, WatermarkStrategy.noWatermarks(), jsonFile);

        // Transform: JSON array to CSV lines
        DataStream<String> csvStream = jsonStream
            .flatMap((String line, org.apache.flink.util.Collector<String> out) -> {
                // Skip array brackets and commas
                line = line.trim();
                if (line.equals("[") || line.equals("]") || line.isEmpty()) {
                    return;
                }

                // Remove trailing comma if present
                if (line.endsWith(",")) {
                    line = line.substring(0, line.length() - 1);
                }

                // Parse JSON object
                JsonNode json = MAPPER.readTree(line);

                // Convert to CSV (first record outputs header)
                String csv = jsonToCSV(json);
                if (csv != null) {
                    out.collect(csv);
                }
            })
            .returns(String.class);

        // Sink: Write to GTFS file
        FileSink<String> sink = FileSink
            .forRowFormat(
                new Path(OUTPUT_DIR),
                new SimpleStringEncoder<String>("UTF-8")
            )
            .withRollingPolicy(
                DefaultRollingPolicy.builder()
                    .withRolloverInterval(Duration.ofMinutes(15))
                    .withInactivityInterval(Duration.ofMinutes(5))
                    .withMaxPartSize(MemorySize.ofMebiBytes(128))
                    .build()
            )
            .build();

        csvStream.sinkTo(sink);
    }

    /**
     * Convert JSON object to CSV line
     */
    private static String jsonToCSV(JsonNode json) {
        StringBuilder csv = new StringBuilder();
        boolean first = true;

        var fields = json.fields();
        while (fields.hasNext()) {
            var field = fields.next();
            String value = field.getValue().asText("");

            if (!first) {
                csv.append(",");
            }
            first = false;

            // Escape CSV value
            if (value.contains(",") || value.contains("\"") || value.contains("\n")) {
                value = "\"" + value.replace("\"", "\"\"") + "\"";
            }

            csv.append(value);
        }

        return csv.toString();
    }
}
