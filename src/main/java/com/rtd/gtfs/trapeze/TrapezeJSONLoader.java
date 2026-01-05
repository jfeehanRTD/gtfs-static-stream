package com.rtd.gtfs.trapeze;

import com.fasterxml.jackson.databind.ObjectMapper;
import com.fasterxml.jackson.core.type.TypeReference;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import java.io.File;
import java.io.IOException;
import java.util.List;
import java.util.Map;

/**
 * Loads Trapeze JSON files from disk.
 * Reads the JSON data exported from Oracle Trapeze database.
 */
public class TrapezeJSONLoader {

    private static final Logger LOG = LoggerFactory.getLogger(TrapezeJSONLoader.class);

    private final String dataDir;
    private final ObjectMapper objectMapper;

    public TrapezeJSONLoader(String dataDir) {
        this.dataDir = dataDir;
        this.objectMapper = new ObjectMapper();
    }

    /**
     * Load JSON file as list of maps
     */
    public List<Map<String, Object>> loadJSON(String filename) throws IOException {
        File file = new File(dataDir, filename);

        if (!file.exists()) {
            throw new IOException("File not found: " + file.getAbsolutePath());
        }

        LOG.info("Loading JSON: {} ({} KB)", filename, file.length() / 1024);

        TypeReference<List<Map<String, Object>>> typeRef =
            new TypeReference<List<Map<String, Object>>>() {};

        List<Map<String, Object>> data = objectMapper.readValue(file, typeRef);

        LOG.info("  Loaded {} rows", data.size());

        return data;
    }

    /**
     * Load signup periods
     */
    public List<Map<String, Object>> loadSignupPeriods() throws IOException {
        return loadJSON("trapeze_signup_periods.json");
    }

    /**
     * Load master lines (routes)
     */
    public List<Map<String, Object>> loadMasterLines() throws IOException {
        return loadJSON("trapeze_master_lines.json");
    }

    /**
     * Load lines (route directions)
     */
    public List<Map<String, Object>> loadLines() throws IOException {
        return loadJSON("trapeze_lines.json");
    }

    /**
     * Load trips
     */
    public List<Map<String, Object>> loadTrips() throws IOException {
        return loadJSON("trapeze_trips.json");
    }

    /**
     * Load active stops
     */
    public List<Map<String, Object>> loadActiveStops() throws IOException {
        return loadJSON("trapeze_active_stops.json");
    }

    /**
     * Load stop patterns
     */
    public List<Map<String, Object>> loadStopPatterns() throws IOException {
        return loadJSON("trapeze_stop_pattern.json");
    }

    /**
     * Load line stops (stopnum to stopid mapping)
     */
    public List<Map<String, Object>> loadLineStops() throws IOException {
        return loadJSON("trapeze_line_stops.json");
    }

    /**
     * Load master patterns
     */
    public List<Map<String, Object>> loadMasterPatterns() throws IOException {
        return loadJSON("trapeze_master_patterns.json");
    }

    /**
     * Get integer value from map, handling various numeric types
     */
    public static Integer getInt(Map<String, Object> map, String key) {
        Object value = map.get(key);
        if (value == null) return null;
        if (value instanceof Integer) return (Integer) value;
        if (value instanceof Long) return ((Long) value).intValue();
        if (value instanceof Number) return ((Number) value).intValue();
        return Integer.parseInt(value.toString());
    }

    /**
     * Get long value from map
     */
    public static Long getLong(Map<String, Object> map, String key) {
        Object value = map.get(key);
        if (value == null) return null;
        if (value instanceof Long) return (Long) value;
        if (value instanceof Integer) return ((Integer) value).longValue();
        if (value instanceof Number) return ((Number) value).longValue();
        return Long.parseLong(value.toString());
    }

    /**
     * Get string value from map
     */
    public static String getString(Map<String, Object> map, String key) {
        Object value = map.get(key);
        return value != null ? value.toString() : null;
    }

    /**
     * Get double value from map
     */
    public static Double getDouble(Map<String, Object> map, String key) {
        Object value = map.get(key);
        if (value == null) return null;
        if (value instanceof Double) return (Double) value;
        if (value instanceof Number) return ((Number) value).doubleValue();
        return Double.parseDouble(value.toString());
    }
}
