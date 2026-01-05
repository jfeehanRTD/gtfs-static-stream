package com.rtd.gtfs.validation;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;

/**
 * Command-line interface for GTFS validation
 *
 * Usage: java com.rtd.gtfs.validation.GTFSValidatorCLI <gtfs-zip-file>
 */
public class GTFSValidatorCLI {
    private static final Logger LOG = LoggerFactory.getLogger(GTFSValidatorCLI.class);

    public static void main(String[] args) {
        if (args.length < 1) {
            System.err.println("Usage: GTFSValidatorCLI <gtfs-zip-file>");
            System.err.println();
            System.err.println("Example:");
            System.err.println("  ./gradlew validateGTFS -PgtfsFile=output/gtfs/2025-10-24/gtfs.zip");
            System.exit(1);
        }

        String gtfsFilePath = args[0];
        Path gtfsFile = Paths.get(gtfsFilePath);

        // Check if file exists
        if (!Files.exists(gtfsFile)) {
            System.err.println("Error: GTFS file not found: " + gtfsFilePath);
            System.exit(1);
        }

        // Check if it's a file
        if (!Files.isRegularFile(gtfsFile)) {
            System.err.println("Error: Not a regular file: " + gtfsFilePath);
            System.exit(1);
        }

        System.out.println("╔══════════════════════════════════════════════════════════════╗");
        System.out.println("║  GTFS Validator - RTD Transit Feed Validation               ║");
        System.out.println("╚══════════════════════════════════════════════════════════════╝");
        System.out.println();
        System.out.println("Validating GTFS file: " + gtfsFilePath);
        System.out.println();

        try {
            // Run validation
            GTFSValidator validator = new GTFSValidator();
            ValidationResults results = validator.validate(gtfsFile);

            // Print results
            System.out.println("═══════════════════════════════════════════════════════════════");
            System.out.println("VALIDATION RESULTS");
            System.out.println("═══════════════════════════════════════════════════════════════");
            System.out.println();
            System.out.println(results);

            // Summary
            System.out.println("═══════════════════════════════════════════════════════════════");
            System.out.println("SUMMARY");
            System.out.println("═══════════════════════════════════════════════════════════════");
            System.out.println();
            System.out.println("  Total Errors:   " + results.getErrorCount());
            System.out.println("  Total Warnings: " + results.getWarningCount());
            System.out.println("  Total Info:     " + results.getInfoCount());
            System.out.println();

            // Exit with appropriate code
            if (results.hasErrors()) {
                System.out.println("❌ Validation FAILED - " + results.getErrorCount() + " error(s) found");
                System.out.println();
                System.out.println("Please fix the errors above before deploying this GTFS feed.");
                System.exit(1);
            } else if (results.hasWarnings()) {
                System.out.println("⚠️  Validation passed with " + results.getWarningCount() + " warning(s)");
                System.out.println();
                System.out.println("Warnings are non-critical but should be reviewed.");
                System.exit(0);
            } else {
                System.out.println("✅ Validation PASSED - No errors or warnings found");
                System.out.println();
                System.out.println("GTFS feed is valid and ready for deployment.");
                System.exit(0);
            }

        } catch (Exception e) {
            LOG.error("Validation failed with exception", e);
            System.err.println();
            System.err.println("❌ Validation failed with error: " + e.getMessage());
            e.printStackTrace();
            System.exit(1);
        }
    }
}
