#!/bin/bash

set -e

# ============================================================================
# Query Oracle TIES - Get Stops with Full GTFS Logic
# ============================================================================
# Purpose: Query TIES_GOOGLE_STOPS_VW from Oracle TIES database
# Prerequisites:
#   1. VPN connection to Oracle
#   2. Oracle credentials in ~/ties-oracle-config.sh
#
# Usage: ./query-oracle-stops.sh [output_format]
#   output_format: csv (default), json, table
# ============================================================================

# Colors
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

OUTPUT_FORMAT="${1:-csv}"
OUTPUT_FILE="oracle-stops-$(date +%Y%m%d-%H%M%S).$OUTPUT_FORMAT"

echo -e "${BLUE}╔══════════════════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║  Query Oracle TIES - Stops with Full GTFS Logic             ║${NC}"
echo -e "${BLUE}╚══════════════════════════════════════════════════════════════╝${NC}"
echo ""

# Check Oracle credentials
if [ ! -f "$HOME/ties-oracle-config.sh" ]; then
    echo -e "${RED}❌ ERROR: Oracle configuration not found${NC}"
    echo ""
    echo "Create ~/ties-oracle-config.sh with:"
    echo ""
    echo "  export ORACLE_TIES_URL=\"jdbc:oracle:thin:@hostname:1521/SERVICENAME\""
    echo "  export ORACLE_TIES_USER=\"TIES\""
    echo "  export ORACLE_TIES_PASSWORD=\"YourPassword\""
    echo ""
    exit 1
fi

# Load Oracle credentials
source "$HOME/ties-oracle-config.sh"

echo -e "${GREEN}✅ Oracle credentials loaded${NC}"
echo "   URL: ${ORACLE_TIES_URL}"
echo "   User: ${ORACLE_TIES_USER}"
echo ""

# Create temporary Java program to query Oracle
TEMP_DIR=$(mktemp -d)
JAVA_FILE="$TEMP_DIR/QueryOracleStops.java"

cat > "$JAVA_FILE" << 'EOJAVA'
import java.sql.*;
import java.util.*;

public class QueryOracleStops {
    public static void main(String[] args) throws Exception {
        String url = System.getenv("ORACLE_TIES_URL");
        String user = System.getenv("ORACLE_TIES_USER");
        String password = System.getenv("ORACLE_TIES_PASSWORD");
        String format = args.length > 0 ? args[0] : "csv";

        Class.forName("oracle.jdbc.OracleDriver");

        System.err.println("Connecting to Oracle TIES database...");

        try (Connection conn = DriverManager.getConnection(url, user, password)) {
            System.err.println("Connected successfully!");
            System.err.println("Executing query: SELECT * FROM TIES_GOOGLE_STOPS_VW ORDER BY STOP_ID");
            System.err.println("");

            String sql = "SELECT * FROM TIES_GOOGLE_STOPS_VW ORDER BY STOP_ID";

            try (Statement stmt = conn.createStatement();
                 ResultSet rs = stmt.executeQuery(sql)) {

                ResultSetMetaData meta = rs.getMetaData();
                int columnCount = meta.getColumnCount();

                // Print header
                if ("csv".equals(format)) {
                    for (int i = 1; i <= columnCount; i++) {
                        if (i > 1) System.out.print(",");
                        System.out.print(meta.getColumnName(i));
                    }
                    System.out.println();
                } else if ("json".equals(format)) {
                    System.out.println("[");
                }

                int rowCount = 0;
                boolean first = true;

                while (rs.next()) {
                    if ("csv".equals(format)) {
                        for (int i = 1; i <= columnCount; i++) {
                            if (i > 1) System.out.print(",");
                            String value = rs.getString(i);
                            if (value != null) {
                                // CSV escaping
                                if (value.contains(",") || value.contains("\"") || value.contains("\n")) {
                                    value = "\"" + value.replace("\"", "\"\"") + "\"";
                                }
                                System.out.print(value);
                            }
                        }
                        System.out.println();
                    } else if ("json".equals(format)) {
                        if (!first) System.out.println(",");
                        first = false;
                        System.out.print("  {");
                        for (int i = 1; i <= columnCount; i++) {
                            if (i > 1) System.out.print(", ");
                            System.out.print("\"" + meta.getColumnName(i) + "\": ");
                            String value = rs.getString(i);
                            if (value != null) {
                                System.out.print("\"" + value.replace("\"", "\\\"") + "\"");
                            } else {
                                System.out.print("null");
                            }
                        }
                        System.out.print("}");
                    } else {
                        // Table format
                        for (int i = 1; i <= columnCount; i++) {
                            System.out.printf("%-20s: %s%n", meta.getColumnName(i), rs.getString(i));
                        }
                        System.out.println("---");
                    }

                    rowCount++;
                    if (rowCount % 10 == 0) {
                        System.err.println("Fetched " + rowCount + " rows...");
                    }
                }

                if ("json".equals(format)) {
                    System.out.println();
                    System.out.println("]");
                }

                System.err.println("");
                System.err.println("✅ Query complete!");
                System.err.println("   Total rows: " + rowCount);
            }
        }
    }
}
EOJAVA

# Check if we need to get Oracle JDBC driver
ORACLE_JDBC_JAR="/Users/jamesfeehan/demo/rtd-gtfs-pipeline-refArch1/lib/ojdbc11-23.6.0.24.10.jar"

if [ ! -f "$ORACLE_JDBC_JAR" ]; then
    # Try to find it in Gradle cache
    echo -e "${YELLOW}Looking for Oracle JDBC driver...${NC}"
    ORACLE_JDBC_JAR=$(find ~/.gradle/caches -name "ojdbc11*.jar" 2>/dev/null | head -1)

    if [ -z "$ORACLE_JDBC_JAR" ]; then
        echo -e "${RED}❌ ERROR: Oracle JDBC driver not found${NC}"
        echo ""
        echo "Build the TransitStream project first to download dependencies:"
        echo "  cd /Users/jamesfeehan/demo/rtd-gtfs-pipeline-refArch1"
        echo "  ./gradlew build"
        echo ""
        exit 1
    fi
fi

echo -e "${GREEN}✅ Oracle JDBC driver found${NC}"
echo ""

# Compile and run Java program
echo -e "${BLUE}Compiling query program...${NC}"
javac -cp "$ORACLE_JDBC_JAR" "$JAVA_FILE"

if [ $? -ne 0 ]; then
    echo -e "${RED}❌ ERROR: Failed to compile Java program${NC}"
    rm -rf "$TEMP_DIR"
    exit 1
fi

echo -e "${GREEN}✅ Compiled successfully${NC}"
echo ""

echo -e "${BLUE}Querying Oracle TIES database...${NC}"
echo "   This may take 10-30 seconds..."
echo ""

# Run query and save output
cd "$TEMP_DIR"
java -cp ".:$ORACLE_JDBC_JAR" QueryOracleStops "$OUTPUT_FORMAT" > "$OUTPUT_FILE" 2>&1

QUERY_EXIT_CODE=$?

# Separate stdout and stderr
grep -v "Connecting\|Connected\|Executing\|Fetched\|Query complete\|Total rows" "$OUTPUT_FILE" > "${OUTPUT_FILE}.data" 2>/dev/null || true
grep "Connecting\|Connected\|Executing\|Fetched\|Query complete\|Total rows" "$OUTPUT_FILE" 2>/dev/null || true

mv "${OUTPUT_FILE}.data" "$OUTPUT_FILE" 2>/dev/null || true

if [ $QUERY_EXIT_CODE -ne 0 ]; then
    echo ""
    echo -e "${RED}❌ ERROR: Query failed${NC}"
    cat "$OUTPUT_FILE"
    rm -rf "$TEMP_DIR"
    exit 1
fi

# Move output file to original directory
mv "$OUTPUT_FILE" "/Users/jamesfeehan/projects/gtfs-static-stream/$OUTPUT_FILE"

# Cleanup
rm -rf "$TEMP_DIR"

echo ""
echo -e "${GREEN}╔══════════════════════════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║  Query Complete!                                             ║${NC}"
echo -e "${GREEN}╚══════════════════════════════════════════════════════════════╝${NC}"
echo ""
echo "Output saved to: $OUTPUT_FILE"
echo ""

# Show preview
echo -e "${BLUE}Preview (first 10 rows):${NC}"
head -11 "/Users/jamesfeehan/projects/gtfs-static-stream/$OUTPUT_FILE"
echo ""

# Show row count
ROW_COUNT=$(tail -n +2 "/Users/jamesfeehan/projects/gtfs-static-stream/$OUTPUT_FILE" | wc -l | tr -d ' ')
echo "Total stops: $ROW_COUNT"
echo ""
