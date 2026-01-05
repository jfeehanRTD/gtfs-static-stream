package com.rtd.gtfs.validation;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import java.io.*;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.*;
import java.util.zip.ZipEntry;
import java.util.zip.ZipInputStream;

/**
 * Validates GTFS feeds for compliance and RTD-specific issues
 */
public class GTFSValidator {
    private static final Logger LOG = LoggerFactory.getLogger(GTFSValidator.class);

    // RTD-specific authorized DIA stop IDs
    private static final Set<String> AUTHORIZED_DIA_STOP_IDS = Set.of(
        "34476", "34651", "34652", "34650", "34654", "34475", "34653"
    );

    // RTD-specific free service stop IDs
    private static final Set<String> FREE_SERVICE_STOP_IDS = Set.of(
        "33646", "34303", "34304", "34305", "34306", "34307", "34308", "34309", "34310"
    );

    // Valid RTD fare amounts from https://www.rtd-denver.com/fares-passes/fares
    // Standard: $2.75 (3-Hour), $5.50 (Day), $10 (Airport Day), $88 (Monthly)
    // Discount: $1.35 (3-Hour), $2.70 (Day), $27 (Monthly)
    // Access-a-Ride: $4.50 (One-Way), $2.25 (LiVE One-Way), $19 (Airport), $9.50 (LiVE Airport)
    // Upgrades: $7.25 (3-Hour to Airport), $4.50 (Day to Airport)
    // $0.00 = Free service, $15.00 = Combined fare
    private static final Set<Double> VALID_RTD_FARES = Set.of(
        0.00, 1.35, 2.25, 2.70, 2.75, 4.50, 5.50, 7.25, 9.50, 10.00, 15.00, 19.00, 27.00, 88.00
    );

    private final ValidationResults results;
    private Map<String, List<Map<String, String>>> gtfsData;

    public GTFSValidator() {
        this.results = new ValidationResults();
    }

    /**
     * Validate GTFS ZIP file
     */
    public ValidationResults validate(Path gtfsZip) throws IOException {
        LOG.info("Validating GTFS: {}", gtfsZip);
        results.reset();

        // Load GTFS data
        gtfsData = loadGTFSData(gtfsZip);

        // Run validations
        validateFileStructure();
        validateDataIntegrity();
        validateRTDSpecificRules();
        validateFareStructure();

        LOG.info("Validation complete: {} errors, {} warnings",
                results.getErrorCount(), results.getWarningCount());

        return results;
    }

    private Map<String, List<Map<String, String>>> loadGTFSData(Path gtfsZip) throws IOException {
        Map<String, List<Map<String, String>>> data = new HashMap<>();

        try (ZipInputStream zip = new ZipInputStream(Files.newInputStream(gtfsZip))) {
            ZipEntry entry;
            while ((entry = zip.getNextEntry()) != null) {
                if (entry.getName().endsWith(".txt")) {
                    data.put(entry.getName(), parseCsvFile(zip));
                }
            }
        }

        return data;
    }

    private List<Map<String, String>> parseCsvFile(InputStream input) throws IOException {
        List<Map<String, String>> records = new ArrayList<>();

        // Don't close the input stream - it's managed by the ZipInputStream
        BufferedReader reader = new BufferedReader(new InputStreamReader(input));
        String headerLine = reader.readLine();
        if (headerLine == null) return records;

        String[] headers = parseCsvLine(headerLine);
        String line;

        while ((line = reader.readLine()) != null) {
            String[] values = parseCsvLine(line);
            Map<String, String> record = new HashMap<>();

            for (int i = 0; i < headers.length && i < values.length; i++) {
                record.put(headers[i].trim(), values[i].trim());
            }

            records.add(record);
        }

        return records;
    }

    private String[] parseCsvLine(String line) {
        // Simple CSV parsing - handles quotes and commas
        List<String> fields = new ArrayList<>();
        StringBuilder current = new StringBuilder();
        boolean inQuotes = false;

        for (int i = 0; i < line.length(); i++) {
            char c = line.charAt(i);

            if (c == '"') {
                if (inQuotes && i + 1 < line.length() && line.charAt(i + 1) == '"') {
                    current.append('"');
                    i++; // Skip next quote
                } else {
                    inQuotes = !inQuotes;
                }
            } else if (c == ',' && !inQuotes) {
                fields.add(current.toString());
                current.setLength(0);
            } else {
                current.append(c);
            }
        }

        fields.add(current.toString());
        return fields.toArray(new String[0]);
    }

    private void validateFileStructure() {
        // Required files
        String[] requiredFiles = {"agency.txt", "stops.txt", "routes.txt", "trips.txt", "stop_times.txt"};

        for (String file : requiredFiles) {
            if (!gtfsData.containsKey(file)) {
                results.addError("Missing required file: " + file);
            } else {
                List<Map<String, String>> records = gtfsData.get(file);
                if (records.isEmpty()) {
                    results.addError("Required file is empty: " + file);
                } else {
                    results.addInfo("✅ " + file + " present (" + records.size() + " records)");
                }
            }
        }

        // Calendar validation
        boolean hasCalendar = gtfsData.containsKey("calendar.txt") && !gtfsData.get("calendar.txt").isEmpty();
        boolean hasCalendarDates = gtfsData.containsKey("calendar_dates.txt") && !gtfsData.get("calendar_dates.txt").isEmpty();

        if (!hasCalendar && !hasCalendarDates) {
            results.addError("Either calendar.txt or calendar_dates.txt must be present");
        }

        // GTFS v2 fare files
        if (gtfsData.containsKey("fare_products.txt")) {
            results.addInfo("✅ GTFS v2 fare structure detected (fare_products.txt)");
        } else if (gtfsData.containsKey("fare_attributes.txt")) {
            results.addWarning("GTFS v1 fare structure detected - consider upgrading to v2");
        }
    }

    private void validateDataIntegrity() {
        // Validate stops
        if (gtfsData.containsKey("stops.txt")) {
            List<Map<String, String>> stops = gtfsData.get("stops.txt");
            Set<String> stopIds = new HashSet<>();
            int invalidStops = 0;

            for (Map<String, String> stop : stops) {
                String stopId = stop.get("stop_id");
                if (stopId == null || stopId.isEmpty()) {
                    results.addError("Stop missing stop_id");
                    invalidStops++;
                    continue;
                }

                if (stopIds.contains(stopId)) {
                    results.addError("Duplicate stop_id: " + stopId);
                }
                stopIds.add(stopId);

                // Validate coordinates
                try {
                    double lat = Double.parseDouble(stop.get("stop_lat"));
                    double lon = Double.parseDouble(stop.get("stop_lon"));

                    if (lat < -90 || lat > 90 || lon < -180 || lon > 180) {
                        results.addError("Invalid coordinates for stop " + stopId);
                        invalidStops++;
                    }
                } catch (NumberFormatException e) {
                    results.addError("Invalid coordinates for stop " + stopId);
                    invalidStops++;
                }
            }

            if (invalidStops == 0) {
                results.addInfo("✅ All " + stops.size() + " stops are valid");
            } else {
                results.addError(invalidStops + " stops have validation errors");
            }
        }

        // Validate routes
        if (gtfsData.containsKey("routes.txt")) {
            List<Map<String, String>> routes = gtfsData.get("routes.txt");
            Set<String> routeIds = new HashSet<>();
            int invalidRoutes = 0;

            for (Map<String, String> route : routes) {
                String routeId = route.get("route_id");
                if (routeId == null || routeId.isEmpty()) {
                    results.addError("Route missing route_id");
                    invalidRoutes++;
                    continue;
                }

                if (routeIds.contains(routeId)) {
                    results.addError("Duplicate route_id: " + routeId);
                }
                routeIds.add(routeId);

                // Check route type
                try {
                    int routeType = Integer.parseInt(route.get("route_type"));
                    if (routeType < 0) {
                        results.addError("Invalid route_type for route " + routeId);
                        invalidRoutes++;
                    }
                } catch (NumberFormatException e) {
                    results.addError("Invalid route_type for route " + routeId);
                    invalidRoutes++;
                }
            }

            if (invalidRoutes == 0) {
                results.addInfo("✅ All " + routes.size() + " routes are valid");
            }
        }
    }

    private void validateRTDSpecificRules() {
        if (!gtfsData.containsKey("stops.txt")) return;

        List<Map<String, String>> stops = gtfsData.get("stops.txt");
        int problemStops = 0;
        int airportStops = 0;

        for (Map<String, String> stop : stops) {
            String stopId = stop.get("stop_id");
            String stopName = stop.get("stop_name");
            String zoneId = stop.get("zone_id");

            if (stopName != null && stopName.toLowerCase().contains("airport")) {
                if ("airport".equals(zoneId) && !AUTHORIZED_DIA_STOP_IDS.contains(stopId)) {
                    results.addError("Unauthorized airport fare for stop: " + stopId + " (" + stopName + ")");
                    problemStops++;
                }
                airportStops++;
            }
        }

        // Check authorized DIA stops
        int authorizedDiaStops = 0;
        for (Map<String, String> stop : stops) {
            String stopId = stop.get("stop_id");
            if (AUTHORIZED_DIA_STOP_IDS.contains(stopId)) {
                authorizedDiaStops++;
                String zoneId = stop.get("zone_id");
                if (!"airport".equals(zoneId)) {
                    results.addWarning("Authorized DIA stop " + stopId + " should have airport zone");
                }
            }
        }

        results.addInfo("Found " + airportStops + " stops with 'airport' in name");
        results.addInfo("Found " + authorizedDiaStops + " authorized DIA stops");

        if (problemStops > 0) {
            results.addError("RTD fare policy violation: " + problemStops + " unauthorized airport stops");
        } else {
            results.addInfo("✅ RTD airport fare policy compliant");
        }
    }

    private void validateFareStructure() {
        // Check GTFS v2 fares
        if (gtfsData.containsKey("fare_products.txt")) {
            validateGTFSv2Fares();

            // Also validate fare leg rules if present
            if (gtfsData.containsKey("fare_leg_rules.txt")) {
                validateFareLegRules();
            }
        }
        // Check GTFS v1 fares
        else if (gtfsData.containsKey("fare_attributes.txt")) {
            validateGTFSv1Fares();
        } else {
            results.addWarning("No fare information found");
        }
    }

    private void validateGTFSv2Fares() {
        List<Map<String, String>> fares = gtfsData.get("fare_products.txt");
        Set<Double> foundFares = new HashSet<>();
        boolean hasProblematicFare = false;

        for (Map<String, String> fare : fares) {
            try {
                double amount = Double.parseDouble(fare.get("amount"));
                foundFares.add(amount);

                // Check for the specific problematic $12.75 fare
                if (Math.abs(amount - 12.75) < 0.01) {
                    results.addError("Found problematic $12.75 fare in fare_products.txt");
                    hasProblematicFare = true;
                }

                // Note: GTFS v2 allows cumulative fares, so we don't warn about non-standard amounts
                // We only check for the specific $12.75 problem and airport fare policy violations
            } catch (NumberFormatException e) {
                results.addError("Invalid fare amount in fare_products.txt");
            }
        }

        if (!hasProblematicFare) {
            results.addInfo("✅ No problematic $12.75 fares found");
        }

        results.addInfo("✅ GTFS v2 fare structure validated (" + fares.size() + " products)");
    }

    private void validateGTFSv1Fares() {
        List<Map<String, String>> fares = gtfsData.get("fare_attributes.txt");
        boolean hasProblematicFare = false;

        for (Map<String, String> fare : fares) {
            try {
                double price = Double.parseDouble(fare.get("price"));

                if (Math.abs(price - 12.75) < 0.01) {
                    results.addError("Found problematic $12.75 fare in fare_attributes.txt");
                    hasProblematicFare = true;
                }
            } catch (NumberFormatException e) {
                results.addError("Invalid price in fare_attributes.txt");
            }
        }

        if (!hasProblematicFare) {
            results.addInfo("✅ No problematic $12.75 fares found");
        }

        results.addInfo("GTFS v1 fare structure detected (" + fares.size() + " attributes)");
    }

    private void validateFareLegRules() {
        List<Map<String, String>> legRules = gtfsData.get("fare_leg_rules.txt");
        List<Map<String, String>> fareProducts = gtfsData.get("fare_products.txt");

        // Build fare product lookup
        Map<String, Double> fareProductAmounts = new HashMap<>();
        Map<String, String> fareProductNames = new HashMap<>();
        for (Map<String, String> product : fareProducts) {
            String fareProductId = product.get("fare_product_id");
            try {
                double amount = Double.parseDouble(product.get("amount"));
                fareProductAmounts.put(fareProductId, amount);
                fareProductNames.put(fareProductId, product.get("fare_product_name"));
            } catch (NumberFormatException e) {
                // Already reported in validateGTFSv2Fares
            }
        }

        // Analyze leg rules for problematic fare combinations
        boolean foundProblematicAirportFare = false;
        Set<String> problematicNetworks = new HashSet<>();
        Map<String, List<Double>> networkFares = new HashMap<>();

        for (Map<String, String> rule : legRules) {
            String networkId = rule.get("network_id");
            String fromAreaId = rule.get("from_area_id");
            String toAreaId = rule.get("to_area_id");
            String fareProductId = rule.get("fare_product_id");

            if (fareProductId == null || fareProductId.isEmpty()) continue;

            Double fareAmount = fareProductAmounts.get(fareProductId);
            if (fareAmount == null) continue;

            // Track fares by network for cumulative fare detection
            networkFares.putIfAbsent(networkId, new ArrayList<>());
            networkFares.get(networkId).add(fareAmount);

            // Check for problematic airport fare assignments
            boolean toAirportArea = (toAreaId != null && toAreaId.toLowerCase().contains("airport"));
            boolean fromAirportArea = (fromAreaId != null && fromAreaId.toLowerCase().contains("airport"));
            boolean isAirportFareProduct = (fareProductId.toLowerCase().contains("airport") ||
                                           (fareProductNames.get(fareProductId) != null &&
                                            fareProductNames.get(fareProductId).toLowerCase().contains("airport")));

            // Flag problematic scenarios
            boolean isStandardNetwork = networkId != null && networkId.toLowerCase().contains("standard");
            boolean isFreeRideService = networkId != null && networkId.toLowerCase().contains("free");
            boolean isAirportNetwork = networkId != null && networkId.toLowerCase().contains("airport");

            // Rule 1: $10.00 airport fares on non-airport networks are problematic
            // This includes standard networks, free ride services, and regular bus routes (BUS206, etc.)
            if (!isAirportNetwork && Math.abs(fareAmount - 10.00) < 0.01 &&
                (isAirportFareProduct || toAirportArea || fromAirportArea)) {

                String direction = "";
                if (toAirportArea && fromAirportArea) {
                    direction = " from airport area '" + fromAreaId + "' to airport area '" + toAreaId + "'";
                } else if (toAirportArea) {
                    direction = " to airport area '" + toAreaId + "'";
                } else if (fromAirportArea) {
                    direction = " from airport area '" + fromAreaId + "'";
                } else {
                    direction = " (areas: '" + fromAreaId + "' to '" + toAreaId + "')";
                }

                results.addError("Unauthorized $10.00 airport fare in fare_leg_rules.txt: " +
                               "Network '" + networkId + "'" + direction +
                               " (This will cause $12.75 fares when combined with $2.75 local fare)");
                foundProblematicAirportFare = true;
                problematicNetworks.add(networkId);
            }

            // Rule 3: Check for airport fare assignments to/from airport zones
            if ((toAirportArea || fromAirportArea) && Math.abs(fareAmount - 10.00) < 0.01) {
                // Check if this references unauthorized stops
                if (gtfsData.containsKey("stops.txt") && gtfsData.containsKey("stop_areas.txt")) {
                    List<Map<String, String>> stopAreas = gtfsData.get("stop_areas.txt");
                    List<Map<String, String>> stops = gtfsData.get("stops.txt");

                    for (Map<String, String> stopArea : stopAreas) {
                        String areaId = stopArea.get("area_id");
                        String stopId = stopArea.get("stop_id");

                        if ((areaId.equals(toAreaId) || areaId.equals(fromAreaId))) {
                            for (Map<String, String> stop : stops) {
                                if (stop.get("stop_id").equals(stopId)) {
                                    String stopName = stop.get("stop_name");
                                    String zoneId = stop.get("zone_id");

                                    if (!AUTHORIZED_DIA_STOP_IDS.contains(stopId) && !isAirportNetwork) {
                                        results.addError("fare_leg_rules.txt assigns $10 airport fare to unauthorized stop: " +
                                                       stopId + " (" + stopName + ") via area '" + areaId + "'");
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }

        // Check for cumulative fare combinations that create $12.75
        for (Map.Entry<String, List<Double>> entry : networkFares.entrySet()) {
            String networkId = entry.getKey();
            List<Double> fares = entry.getValue();

            // Check if network has both $2.75 and $10.00 fares (creates $12.75)
            boolean has275 = fares.stream().anyMatch(f -> Math.abs(f - 2.75) < 0.01);
            boolean has1000 = fares.stream().anyMatch(f -> Math.abs(f - 10.00) < 0.01);

            if (has275 && has1000) {
                results.addError("Network '" + networkId + "' has both $2.75 and $10.00 fares, creating $12.75 cumulative fare");
            }

            // Check for $5.50 + $10.00 = $15.50
            boolean has550 = fares.stream().anyMatch(f -> Math.abs(f - 5.50) < 0.01);
            if (has550 && has1000) {
                results.addError("Network '" + networkId + "' has both $5.50 and $10.00 fares, creating $15.50 cumulative fare");
            }
        }

        if (foundProblematicAirportFare) {
            results.addError("CRITICAL: fare_leg_rules.txt contains unauthorized airport fares that will create $12.75 fares in Google Maps");
            results.addError("Fix: Remove $10.00 airport fare assignments for networks: " + problematicNetworks);
        } else {
            results.addInfo("✅ No problematic airport fare assignments in fare_leg_rules.txt");
        }

        results.addInfo("✅ Validated " + legRules.size() + " fare leg rules");
    }

    /**
     * Get validation results
     */
    public ValidationResults getResults() {
        return results;
    }
}
