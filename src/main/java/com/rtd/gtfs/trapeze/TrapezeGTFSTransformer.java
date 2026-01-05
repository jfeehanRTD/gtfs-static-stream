package com.rtd.gtfs.trapeze;

import com.fasterxml.jackson.databind.ObjectMapper;
import com.fasterxml.jackson.databind.SerializationFeature;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import java.io.File;
import java.io.IOException;
import java.util.*;
import java.util.stream.Collectors;

/**
 * Transforms Trapeze scheduling data into GTFS format.
 *
 * Reads Trapeze JSON files and outputs TIES-compatible GTFS JSON files
 * that can be processed by FlinkGTFSExtractor.
 *
 * Usage:
 *   ./gradlew runTrapezeGTFSTransformer -Prunboard=Aug25
 */
public class TrapezeGTFSTransformer {

    private static final Logger LOG = LoggerFactory.getLogger(TrapezeGTFSTransformer.class);

    private static final String DATA_DIR = System.getenv().getOrDefault("TRAPEZE_DATA_DIR", "data/trapeze-json");
    private static final String OUTPUT_DIR = System.getenv().getOrDefault("OUTPUT_DIR", "data/gtfs-json");

    public static void main(String[] args) throws Exception {
        String runboard = args.length > 0 ? args[0] : "Aug25";

        LOG.info("=== Trapeze → GTFS Transformer Starting ===");
        LOG.info("Runboard: {}", runboard);
        LOG.info("Input Directory: {}", DATA_DIR);
        LOG.info("Output Directory: {}", OUTPUT_DIR);

        TrapezeGTFSTransformer transformer = new TrapezeGTFSTransformer();
        transformer.transform(runboard);

        LOG.info("=== Transformation Complete ===");
    }

    public void transform(String runboard) throws Exception {
        TrapezeJSONLoader loader = new TrapezeJSONLoader(DATA_DIR);
        ObjectMapper mapper = new ObjectMapper();
        mapper.enable(SerializationFeature.INDENT_OUTPUT);

        // Create output directory
        File outputDir = new File(OUTPUT_DIR);
        if (!outputDir.exists()) {
            outputDir.mkdirs();
        }

        LOG.info("Loading Trapeze data...");

        // Load all Trapeze data
        List<Map<String, Object>> signupPeriods = loader.loadSignupPeriods();
        List<Map<String, Object>> masterLines = loader.loadMasterLines();
        List<Map<String, Object>> lines = loader.loadLines();
        List<Map<String, Object>> trips = loader.loadTrips();
        List<Map<String, Object>> activeStops = loader.loadActiveStops();
        List<Map<String, Object>> stopPatterns = loader.loadStopPatterns();
        List<Map<String, Object>> lineStops = loader.loadLineStops();

        // Get signup period info
        Map<String, Object> signup = signupPeriods.stream()
            .filter(sp -> runboard.equals(TrapezeJSONLoader.getString(sp, "signupname")))
            .findFirst()
            .orElseThrow(() -> new RuntimeException("Runboard not found: " + runboard));

        Integer signId = TrapezeJSONLoader.getInt(signup, "signid");
        LOG.info("Found runboard: {} (signid={})", runboard, signId);

        // Filter data for this signup period
        lines = filterBySignId(lines, signId);
        trips = filterBySignId(trips, signId);
        stopPatterns = filterBySignId(stopPatterns, signId);

        LOG.info("Filtered data: {} lines, {} trips, {} stop patterns",
            lines.size(), trips.size(), stopPatterns.size());

        LOG.info("--- Phase 1: Basic GTFS Files ---");

        // Transform and write each GTFS file
        writeGTFSFile(mapper, "gtfs_agency.json", transformAgency());
        writeGTFSFile(mapper, "gtfs_feed_info.json", transformFeedInfo(signup));
        writeGTFSFile(mapper, "gtfs_routes.json", transformRoutes(masterLines, lines));
        writeGTFSFile(mapper, "gtfs_stops.json", transformStops(activeStops));
        writeGTFSFile(mapper, "gtfs_trips.json", transformTrips(trips, lines, masterLines));

        LOG.info("--- Phase 2: Calendar ---");
        writeGTFSFile(mapper, "gtfs_calendar.json", transformCalendar(signup, trips));
        writeGTFSFile(mapper, "gtfs_calendar_dates.json", new ArrayList<>()); // Empty for now

        LOG.info("--- Phase 3: Stop Times (Complex) ---");
        List<Map<String, Object>> stopTimes = transformStopTimes(trips, stopPatterns, lineStops, activeStops);
        writeGTFSFile(mapper, "gtfs_stop_times.json", stopTimes);

        LOG.info("--- Phase 4: Network Files ---");
        writeGTFSFile(mapper, "gtfs_networks.json", transformNetworks());
        writeGTFSFile(mapper, "gtfs_route_networks.json", transformRouteNetworks(masterLines, lines));

        LOG.info("--- Phase 5: Copy Fare Files (from existing TIES data) ---");
        copyExistingFareFiles();

        LOG.info("Transformation complete! Files written to: {}", OUTPUT_DIR);
    }

    private List<Map<String, Object>> filterBySignId(List<Map<String, Object>> data, Integer signId) {
        return data.stream()
            .filter(item -> signId.equals(TrapezeJSONLoader.getInt(item, "signid")))
            .collect(Collectors.toList());
    }

    private List<Map<String, Object>> transformAgency() {
        Map<String, Object> agency = new HashMap<>();
        agency.put("agency_id", "RTD");
        agency.put("agency_name", "Regional Transportation District");
        agency.put("agency_url", "http://www.rtd-denver.com");
        agency.put("agency_timezone", "America/Denver");
        agency.put("agency_lang", "en");
        agency.put("agency_phone", "303-299-6000");

        return Arrays.asList(agency);
    }

    private List<Map<String, Object>> transformFeedInfo(Map<String, Object> signup) {
        Map<String, Object> feedInfo = new HashMap<>();
        feedInfo.put("feed_publisher_name", "Regional Transportation District");
        feedInfo.put("feed_publisher_url", "http://www.rtd-denver.com");
        feedInfo.put("feed_lang", "en");
        feedInfo.put("feed_start_date", TrapezeJSONLoader.getString(signup, "fromdate"));
        feedInfo.put("feed_end_date", TrapezeJSONLoader.getString(signup, "todate"));
        feedInfo.put("feed_version", TrapezeJSONLoader.getString(signup, "signupname"));

        return Arrays.asList(feedInfo);
    }

    private List<Map<String, Object>> transformRoutes(
            List<Map<String, Object>> masterLines,
            List<Map<String, Object>> lines) {

        LOG.info("Transforming routes from {} master lines and {} line directions",
            masterLines.size(), lines.size());

        // Create map of lineid -> master line
        Map<Integer, Map<String, Object>> masterLineMap = masterLines.stream()
            .collect(Collectors.toMap(
                ml -> TrapezeJSONLoader.getInt(ml, "lineid"),
                ml -> ml,
                (a, b) -> a  // Keep first if duplicates
            ));

        // Get unique routes (distinct by route number)
        Set<String> seenRoutes = new HashSet<>();
        List<Map<String, Object>> routes = new ArrayList<>();

        for (Map<String, Object> line : lines) {
            Integer lineId = TrapezeJSONLoader.getInt(line, "lineid");
            Map<String, Object> masterLine = masterLineMap.get(lineId);

            if (masterLine == null) continue;

            Integer routeNum = TrapezeJSONLoader.getInt(masterLine, "usershort1");
            if (routeNum == null || routeNum == 0) continue;

            String routeId = routeNum.toString();
            if (seenRoutes.contains(routeId)) continue;
            seenRoutes.add(routeId);

            Map<String, Object> route = new HashMap<>();
            route.put("route_id", routeId);
            route.put("agency_id", "RTD");
            route.put("route_short_name", routeId);
            route.put("route_long_name", TrapezeJSONLoader.getString(masterLine, "linename"));
            route.put("route_type", getRouteType(TrapezeJSONLoader.getString(masterLine, "linetype")));
            route.put("route_url", "http://www.rtd-denver.com");
            route.put("route_color", null);
            route.put("route_text_color", "FFFFFF");
            route.put("route_sort_order", routeNum);
            route.put("network_id", "standard_fare_network");

            routes.add(route);
        }

        LOG.info("Created {} unique routes", routes.size());
        return routes;
    }

    private int getRouteType(String lineType) {
        if (lineType == null) return 3;
        switch (lineType) {
            case "LRT": return 0;   // Light Rail
            case "CMT": return 2;   // Commuter Rail
            case "LX":
            case "RX":
            case "SX": return 702;  // Express Bus
            default: return 3;      // Bus
        }
    }

    private List<Map<String, Object>> transformStops(List<Map<String, Object>> activeStops) {
        LOG.info("Transforming {} active stops", activeStops.size());

        // Trapeze active_stops is already in GTFS format!
        List<Map<String, Object>> stops = new ArrayList<>();

        for (Map<String, Object> stop : activeStops) {
            Map<String, Object> gtfsStop = new HashMap<>();
            gtfsStop.put("stop_id", TrapezeJSONLoader.getString(stop, "stop_id"));
            gtfsStop.put("stop_name", TrapezeJSONLoader.getString(stop, "stop_name"));
            gtfsStop.put("stop_lat", TrapezeJSONLoader.getDouble(stop, "stop_lat"));
            gtfsStop.put("stop_lon", TrapezeJSONLoader.getDouble(stop, "stop_lon"));
            gtfsStop.put("zone_id", TrapezeJSONLoader.getString(stop, "fare_zone"));
            gtfsStop.put("parent_station", TrapezeJSONLoader.getString(stop, "station_stop"));

            stops.add(gtfsStop);
        }

        return stops;
    }

    private List<Map<String, Object>> transformTrips(
            List<Map<String, Object>> trips,
            List<Map<String, Object>> lines,
            List<Map<String, Object>> masterLines) {

        LOG.info("Transforming {} trips", trips.size());

        // Create lookup maps
        Map<Integer, Map<String, Object>> lineMap = lines.stream()
            .collect(Collectors.toMap(
                l -> TrapezeJSONLoader.getInt(l, "linedirid"),
                l -> l,
                (a, b) -> a
            ));

        Map<Integer, Map<String, Object>> masterLineMap = masterLines.stream()
            .collect(Collectors.toMap(
                ml -> TrapezeJSONLoader.getInt(ml, "lineid"),
                ml -> ml,
                (a, b) -> a
            ));

        List<Map<String, Object>> gtfsTrips = new ArrayList<>();

        for (Map<String, Object> trip : trips) {
            Integer revenue = TrapezeJSONLoader.getInt(trip, "revenue");
            if (revenue == null || revenue == 0) continue;  // Skip non-revenue trips

            Integer lineDirId = TrapezeJSONLoader.getInt(trip, "linedirid");
            Map<String, Object> line = lineMap.get(lineDirId);
            if (line == null) continue;

            Integer lineId = TrapezeJSONLoader.getInt(line, "lineid");
            Map<String, Object> masterLine = masterLineMap.get(lineId);
            if (masterLine == null) continue;

            Integer routeNum = TrapezeJSONLoader.getInt(masterLine, "usershort1");
            if (routeNum == null || routeNum == 0) continue;

            Integer tripId = TrapezeJSONLoader.getInt(trip, "tripid");
            Integer blockNum = TrapezeJSONLoader.getInt(trip, "blocknum");
            Integer dirNum = TrapezeJSONLoader.getInt(line, "dirnum");

            Map<String, Object> gtfsTrip = new HashMap<>();
            gtfsTrip.put("trip_id", tripId.toString());
            gtfsTrip.put("route_id", routeNum.toString());
            gtfsTrip.put("service_id", "WD");  // TODO: Infer from trip times
            gtfsTrip.put("trip_short_name", tripId.toString());
            gtfsTrip.put("direction_id", dirNum != null ? dirNum : 0);
            gtfsTrip.put("block_id", blockNum != null ? blockNum.toString() : null);

            gtfsTrips.add(gtfsTrip);
        }

        LOG.info("Created {} GTFS trips", gtfsTrips.size());
        return gtfsTrips;
    }

    private List<Map<String, Object>> transformCalendar(
            Map<String, Object> signup,
            List<Map<String, Object>> trips) {

        // For now, create a simple weekday service
        Map<String, Object> service = new HashMap<>();
        service.put("service_id", "WD");
        service.put("monday", 1);
        service.put("tuesday", 1);
        service.put("wednesday", 1);
        service.put("thursday", 1);
        service.put("friday", 1);
        service.put("saturday", 0);
        service.put("sunday", 0);
        service.put("start_date", TrapezeJSONLoader.getString(signup, "fromdate"));
        service.put("end_date", TrapezeJSONLoader.getString(signup, "todate"));

        return Arrays.asList(service);
    }

    private List<Map<String, Object>> transformStopTimes(
            List<Map<String, Object>> trips,
            List<Map<String, Object>> stopPatterns,
            List<Map<String, Object>> lineStops,
            List<Map<String, Object>> activeStops) {

        LOG.info("Transforming stop_times (COMPLEX - this will take a moment)...");
        LOG.info("  {} trips, {} stop patterns, {} line stops",
            trips.size(), stopPatterns.size(), lineStops.size());

        // TODO: Implement complex stop_times transformation
        // For now, return empty to test the pipeline
        LOG.warn("⚠️  stop_times transformation not yet implemented - returning empty");
        LOG.warn("    This will cause validation errors but tests the pipeline");

        return new ArrayList<>();
    }

    private List<Map<String, Object>> transformNetworks() {
        Map<String, Object> network = new HashMap<>();
        network.put("network_id", "standard_fare_network");
        network.put("network_name", "RTD Standard Fare Network");

        return Arrays.asList(network);
    }

    private List<Map<String, Object>> transformRouteNetworks(
            List<Map<String, Object>> masterLines,
            List<Map<String, Object>> lines) {

        Set<String> seenRoutes = new HashSet<>();
        List<Map<String, Object>> routeNetworks = new ArrayList<>();

        Map<Integer, Map<String, Object>> masterLineMap = masterLines.stream()
            .collect(Collectors.toMap(
                ml -> TrapezeJSONLoader.getInt(ml, "lineid"),
                ml -> ml,
                (a, b) -> a
            ));

        for (Map<String, Object> line : lines) {
            Integer lineId = TrapezeJSONLoader.getInt(line, "lineid");
            Map<String, Object> masterLine = masterLineMap.get(lineId);
            if (masterLine == null) continue;

            Integer routeNum = TrapezeJSONLoader.getInt(masterLine, "usershort1");
            if (routeNum == null || routeNum == 0) continue;

            String routeId = routeNum.toString();
            if (seenRoutes.contains(routeId)) continue;
            seenRoutes.add(routeId);

            Map<String, Object> rn = new HashMap<>();
            rn.put("route_id", routeId);
            rn.put("network_id", "standard_fare_network");
            routeNetworks.add(rn);
        }

        return routeNetworks;
    }

    private void copyExistingFareFiles() {
        LOG.info("Copying existing fare files from TIES backup...");
        // TODO: Copy fare files from gtfs-json-backup if needed
        LOG.info("  (Skipping for now - will use empty fare files)");
    }

    private void writeGTFSFile(ObjectMapper mapper, String filename, List<Map<String, Object>> data)
            throws IOException {
        File outputFile = new File(OUTPUT_DIR, filename);
        mapper.writeValue(outputFile, data);
        LOG.info("✅ Wrote {} rows to {}", data.size(), filename);
    }
}
