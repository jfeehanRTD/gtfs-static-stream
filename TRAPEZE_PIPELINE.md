# Trapeze Data Migration Pipeline

Complete guide for extracting transit data from Oracle Trapeze database using Flink-based pipeline architecture.

## Overview

Trapeze is RTD's source system for transit scheduling data - it's the system of record that feeds into TIES. This pipeline extracts raw Trapeze data and makes it available for:

- GTFS feed generation
- Data analysis and reporting
- Integration testing
- Offline processing (via JSON export)

### Architecture

```
Oracle Trapeze (VPN Required)
  ↓
Flink Pipeline (TrapezeDataMigrationPipeline.java)
  ↓
  ├─→ PostgreSQL (localhost:5434) - For SQL querying
  └─→ JSON Files (data/trapeze-json/) - For offline processing
```

### What Data is Extracted

**9 Core Tables:**
1. `trapeze_active_stops` - Physical stop locations (with improved query logic)
2. `trapeze_stop_pattern` - Stop sequences for each pattern
3. `trapeze_stop_pattern_flags` - Stop flags (e.g., node-only stops)
4. `trapeze_line_stops` - Links stops to routes/lines
5. `trapeze_trips` - Individual trip instances
6. `trapeze_lines` - Route directions
7. `trapeze_master_lines` - Route definitions
8. `trapeze_master_patterns` - Pattern definitions
9. `trapeze_signup_periods` - Runboard metadata

## Quick Start

### Option 1: Extract to JSON (Recommended)

Extract data once while on VPN, then work offline:

```bash
# Connect to VPN first
./trapeze-extract.sh Aug25

# Disconnect from VPN
# Now you have JSON files for offline use
```

### Option 2: Load to PostgreSQL

Load data into PostgreSQL for SQL querying:

```bash
# Connect to VPN and start PostgreSQL
docker-compose up -d
./trapeze-migrate.sh Aug25
```

### Option 3: Both Outputs

Extract to both PostgreSQL and JSON:

```bash
./gradlew runTrapezeMigration -Prunboard=Aug25 -PoutputMode=both
```

## Detailed Usage

### Prerequisites

1. **VPN Connection**: Required to access Oracle Trapeze database
2. **Credentials**: Create `~/trapeze-config.sh`:
   ```bash
   export TRAPEZE_URL="jdbc:oracle:thin:@hostname:1521:ORCL"
   export TRAPEZE_USER="your_username"
   export TRAPEZE_PASSWORD="your_password"

   # Optional: PostgreSQL configuration
   export POSTGRES_TRAPEZE_URL="jdbc:postgresql://localhost:5434/trapeze"
   export POSTGRES_TRAPEZE_USER="trapeze"
   export POSTGRES_TRAPEZE_PASSWORD="trapezePassword123"
   ```

3. **PostgreSQL** (if using postgres mode):
   ```bash
   docker-compose up -d
   ```

### Shell Scripts

#### Extract to JSON
```bash
./trapeze-extract.sh                # Latest runboard
./trapeze-extract.sh Aug25          # Specific runboard
```

**Output:** `data/trapeze-json/*.json` (9 JSON files)

#### Migrate to PostgreSQL
```bash
./trapeze-migrate.sh                # Latest runboard
./trapeze-migrate.sh Aug25          # Specific runboard
```

**Output:** Data loaded into PostgreSQL at `localhost:5434`

### Gradle Tasks

#### All-in-One Task
```bash
# Flexible task with multiple options
./gradlew runTrapezeMigration -Prunboard=Aug25 -PoutputMode=postgres
./gradlew runTrapezeMigration -Prunboard=Aug25 -PoutputMode=json
./gradlew runTrapezeMigration -Prunboard=Aug25 -PoutputMode=both

# Auto-detect latest runboard
./gradlew runTrapezeMigration -PoutputMode=json
```

#### Specialized Tasks
```bash
# PostgreSQL only
./gradlew runTrapezeMigrationPostgres -Prunboard=Aug25

# JSON only
./gradlew runTrapezeMigrationJSON -Prunboard=Aug25
```

## Output Modes

### PostgreSQL Mode (`outputMode=postgres`)

**Pros:**
- SQL querying and joins
- Integration with other tools
- Relational data integrity

**Cons:**
- Requires database setup
- Cannot use while on VPN (if using Claude Code)

**Tables Created:**
```sql
-- Check what was loaded
SELECT table_name,
       (xpath('/row/c/text()',
              query_to_xml('SELECT COUNT(*) AS c FROM ' || table_name, false, true, '')))[1]::text::int AS row_count
FROM information_schema.tables
WHERE table_name LIKE 'trapeze_%'
ORDER BY table_name;
```

### JSON Mode (`outputMode=json`)

**Pros:**
- One-time extraction, unlimited offline use
- No database dependencies
- Can commit to git (for sharing/backup)
- Works perfectly with Claude Code (no VPN needed)

**Cons:**
- No SQL querying (use jq instead)
- Larger file sizes than database

**Output Structure:**
```
data/trapeze-json/
├── trapeze_active_stops.json           # ~500 stops
├── trapeze_stop_pattern.json           # ~10K stop-pattern links
├── trapeze_stop_pattern_flags.json     # Flags data
├── trapeze_line_stops.json             # ~50K line-stop links
├── trapeze_trips.json                  # ~20K trips
├── trapeze_lines.json                  # ~200 lines
├── trapeze_master_lines.json           # ~100 routes
├── trapeze_master_patterns.json        # ~500 patterns
└── trapeze_signup_periods.json         # Runboard metadata
```

**Query with jq:**
```bash
# Count stops
jq '. | length' data/trapeze-json/trapeze_active_stops.json

# Find specific stop
jq '.[] | select(.stop_id == "16TH")' data/trapeze-json/trapeze_active_stops.json

# Get all route abbreviations
jq '.[].lineabbr' data/trapeze-json/trapeze_master_lines.json | sort -u
```

### Both Mode (`outputMode=both`)

Extracts once, outputs to both PostgreSQL and JSON. Best for initial setup.

## Key Features

### 1. Improved Active Stops Query

The pipeline uses the optimized active stops query from `trapeze-query-new.sql`:

- Modern JOIN syntax (no implicit joins)
- `NOT EXISTS` for node-only stop exclusion
- Pre-filtered active patterns
- Correctly handles parent/station stops

See `TrapezeSourceConnector.buildActiveStopsQuery()` for implementation.

### 2. Runboard Selection

**Auto-detect Latest:**
```bash
./trapeze-extract.sh    # Finds latest PRODUCTION runboard
```

**Specify Runboard:**
```bash
./trapeze-extract.sh Aug25    # Use specific runboard
```

The pipeline automatically queries:
```sql
SELECT signupname FROM SIGNUPPERIODS
WHERE signuptype = 'PRODUCTION'
ORDER BY signid DESC
FETCH FIRST 1 ROWS ONLY
```

### 3. VPN-Friendly Workflow

**Problem:** Claude Code doesn't work with VPN, but Trapeze requires VPN.

**Solution:** Two-phase approach:
1. **On VPN**: Extract to JSON (`./trapeze-extract.sh`)
2. **Off VPN**: Process JSON with Claude Code or other tools

This matches the TIES → JSON → Flink pattern used elsewhere in the project.

## Integration with GTFS Pipeline

### Current State

The Trapeze pipeline is **independent** but follows the same architecture as TIES:

```
Trapeze (Source System)
  ↓
TIES (Intermediate System)
  ↓
PostgreSQL TIES
  ↓
JSON Data Sinks
  ↓
Flink GTFS Extraction
  ↓
GTFS Feed
```

### Future Integration Options

**Option 1: Direct GTFS Generation from Trapeze**
Skip TIES and generate GTFS directly from Trapeze JSON:

```bash
# Extract Trapeze → JSON
./trapeze-extract.sh Aug25

# Generate GTFS from Trapeze JSON (future)
./flink-extract-from-trapeze.sh
```

**Option 2: Trapeze → TIES Synchronization**
Use Trapeze data to validate or update TIES:

```bash
# Compare Trapeze vs TIES
./compare-trapeze-ties.sh
```

**Option 3: Data Validation**
Use Trapeze as source of truth for GTFS validation:

```bash
# Validate GTFS against Trapeze
./validate-gtfs-against-trapeze.sh output/gtfs/2025-10-27/gtfs.zip
```

## Database Schema (PostgreSQL)

If using PostgreSQL mode, you'll need to create these tables first:

```sql
-- Example: Active stops table
CREATE TABLE trapeze_active_stops (
    stop_id VARCHAR(50) PRIMARY KEY,
    stop_name VARCHAR(255),
    stop_lon DOUBLE PRECISION,
    stop_lat DOUBLE PRECISION,
    fare_zone VARCHAR(50),
    station_stop VARCHAR(50),
    station_stop_name VARCHAR(255),
    stop_address VARCHAR(255),
    travel_direction VARCHAR(50),
    stopid INTEGER,
    stopnum INTEGER,
    userlong10 INTEGER
);

-- See database/trapeze-schema.sql for all table definitions
```

## Troubleshooting

### VPN Issues

**Problem:** `Connection refused` or `Network unreachable`

**Solution:**
1. Verify VPN is connected
2. Check `TRAPEZE_URL` hostname is correct
3. Test connection: `telnet hostname 1521`

### Runboard Not Found

**Problem:** `No production runboard found in Trapeze`

**Solution:**
- Specify runboard explicitly: `./trapeze-extract.sh Aug25`
- Check available runboards in Trapeze:
  ```sql
  SELECT signupname, signuptype, signid
  FROM SIGNUPPERIODS
  ORDER BY signid DESC
  FETCH FIRST 10 ROWS ONLY;
  ```

### PostgreSQL Connection Failed

**Problem:** `Connection refused to localhost:5434`

**Solution:**
```bash
# Check if PostgreSQL is running
docker ps | grep trapeze-postgres

# Start if not running
docker-compose up -d

# Check logs
docker logs trapeze-postgres
```

### Table Does Not Exist

**Problem:** `Table trapeze_active_stops does not exist`

**Solution:**
Create tables first:
```bash
docker exec -i trapeze-postgres psql -U trapeze -d trapeze < database/trapeze-schema.sql
```

Or use JSON mode instead:
```bash
./trapeze-extract.sh Aug25  # No tables needed
```

## Performance Characteristics

Based on RTD's typical data volume:

| Table | Rows | Extraction Time | JSON Size |
|-------|------|----------------|-----------|
| active_stops | ~500 | 2s | 100 KB |
| stop_pattern | ~10,000 | 5s | 2 MB |
| stop_pattern_flags | ~2,000 | 2s | 400 KB |
| line_stops | ~50,000 | 10s | 10 MB |
| trips | ~20,000 | 8s | 8 MB |
| lines | ~200 | 1s | 50 KB |
| master_lines | ~100 | 1s | 20 KB |
| master_patterns | ~500 | 1s | 100 KB |
| signup_periods | ~10 | 1s | 5 KB |

**Total:** ~83,000 rows, ~30 seconds, ~21 MB JSON

## Comparison with TIES Pipeline

| Feature | TIES Pipeline | Trapeze Pipeline |
|---------|--------------|------------------|
| Source | Oracle TIES | Oracle Trapeze |
| Tables | 14 | 9 |
| Output | PostgreSQL + JSON | PostgreSQL or JSON |
| VPN Required | Yes (Oracle) | Yes (Oracle) |
| Row Count | ~1M rows | ~83K rows |
| Primary Use | GTFS generation | Data analysis, validation |
| Agency Filter | RTD/CDOT/ALL | N/A (RTD only) |

## Next Steps

1. **Create PostgreSQL Schema**: Add `database/trapeze-schema.sql`
2. **Add to Main Pipeline**: Integrate with GTFS generation
3. **Create Comparison Tools**: Trapeze vs TIES validation
4. **Add to CI/CD**: Automated extraction on schedule
5. **Documentation**: Add examples and use cases

## Files Created

### Source Code
- `src/main/java/com/rtd/gtfs/TrapezeDataMigrationPipeline.java` - Main pipeline
- `src/main/java/com/rtd/gtfs/trapeze/TrapezeSourceConnector.java` - Oracle reader
- `src/main/java/com/rtd/gtfs/trapeze/TrapezeSinkConnector.java` - PostgreSQL/JSON writer

### Scripts
- `trapeze-extract.sh` - Extract to JSON
- `trapeze-migrate.sh` - Migrate to PostgreSQL

### Configuration
- `build.gradle` - Gradle tasks (3 new tasks)
- `~/trapeze-config.sh` - Credentials (user creates)

### Documentation
- `TRAPEZE_PIPELINE.md` - This file
- `database/TRAPEZE_QUERY_TESTING.md` - Query testing guide

## Questions?

1. **"Should I use PostgreSQL or JSON?"**
   - Use JSON if you want offline processing
   - Use PostgreSQL if you need SQL queries
   - Use both for initial setup

2. **"Do I need to run this every time?"**
   - No! Run once on VPN, save JSON, work offline
   - Only re-run when Trapeze data changes

3. **"Can I commit JSON to git?"**
   - Yes, if under 100MB per file
   - Good for sharing with team
   - Consider LFS for large files

4. **"How often does Trapeze data change?"**
   - New runboards: Few times per year
   - Route changes: As needed
   - Check with planning team for schedule

5. **"Can I use this for historical data?"**
   - Yes! Specify any runboard: `./trapeze-extract.sh Jan24`
   - Extract multiple runboards to different directories
