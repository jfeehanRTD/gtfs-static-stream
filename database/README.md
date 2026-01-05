# Database Scripts and Testing

This directory contains database schemas, test scripts, and query optimization tools for the GTFS Static Stream project.

## Directory Structure

```
database/
├── init/
│   └── 01-create-views.sql          # PostgreSQL TIES views for GTFS transformation
├── sample-data/                      # CSV sample data (32MB, for standalone mode)
├── trapeze-query-old.sql            # Original Trapeze active stops query
├── trapeze-query-new.sql            # Improved Trapeze active stops query
├── compare-results.sh               # Compare old vs new query results
├── TRAPEZE_QUERY_TESTING.md         # Query testing guide
└── README.md                         # This file
```

## Key Files

### PostgreSQL Views
- **`init/01-create-views.sql`** - Transforms TIES internal schema to GTFS schema
  - 10 source tables (ties_*)
  - 16 GTFS views (ties_google_*_vw)
  - Used by both Flink and standalone modes

### Trapeze Query Testing
See [TRAPEZE_QUERY_TESTING.md](TRAPEZE_QUERY_TESTING.md) for complete testing workflow.

**Quick Start:**
1. Connect to VPN
2. Run queries: `sqlplus user/pass@trapeze @trapeze-query-old.sql`
3. Run queries: `sqlplus user/pass@trapeze @trapeze-query-new.sql`
4. Disconnect from VPN
5. Compare: `./compare-results.sh`

**Files:**
- `trapeze-query-old.sql` - Original query with implicit joins
- `trapeze-query-new.sql` - Improved query with modern JOIN syntax
- `compare-results.sh` - Automated comparison script

## Usage by Mode

### Flink Mode (Recommended)
```bash
# Uses JSON data sinks, no direct database access needed
./flink-extract.sh
```

### Standalone Mode (Legacy)
```bash
# Requires PostgreSQL with views from init/01-create-views.sql
docker-compose up -d
./extract-standalone.sh
```

### TIES Migration
```bash
# Migrates Oracle TIES → PostgreSQL TIES
# Creates tables that init/01-create-views.sql references
./gradlew runTIESMigrationALL
```

### Trapeze Migration
```bash
# Migrates Oracle Trapeze → PostgreSQL/JSON
# Uses improved query from trapeze-query-new.sql
./trapeze-extract.sh Aug25
```

## PostgreSQL Databases

The project uses multiple PostgreSQL databases:

| Database | Port | Purpose | Docker Container |
|----------|------|---------|------------------|
| TIES | 5433 | TIES data (source for GTFS) | ties-postgres |
| Trapeze | 5434 | Trapeze data (source for TIES) | trapeze-postgres |
| GTFS | 5432 | Legacy standalone mode | gtfs-postgres |

## View Definitions

The `init/01-create-views.sql` file defines 16 GTFS views:

**Core GTFS Views:**
1. ties_google_agency_vw
2. ties_google_routes_vw
3. ties_google_trips_vw
4. ties_google_stops_vw
5. ties_google_stop_times_vw
6. ties_google_calendar_vw
7. ties_google_calendar_dates_vw
8. ties_google_feed_info_vw

**Fare Views (GTFS v2):**
9. ties_google_fare_media_vw
10. ties_google_fare_products_vw
11. ties_google_fare_leg_rules_vw
12. ties_google_fare_transfer_rules_vw
13. ties_google_areas_vw
14. ties_google_stop_areas_vw

**Network Views:**
15. ties_google_networks_vw
16. ties_google_route_networks_vw

## Testing Queries

### Test TIES Views
```bash
# Connect to TIES database
docker exec -it ties-postgres psql -U ties -d ties

# Test views
SELECT COUNT(*) FROM ties_google_routes_vw;
SELECT COUNT(*) FROM ties_google_stops_vw;
SELECT COUNT(*) FROM ties_google_trips_vw;
```

### Test Trapeze Queries
See [TRAPEZE_QUERY_TESTING.md](TRAPEZE_QUERY_TESTING.md)

### Compare Query Performance
```bash
# Enable timing in psql
\timing on

# Run old query
\i trapeze-query-old.sql

# Run new query
\i trapeze-query-new.sql
```

## Schema Management

### Create TIES Views
```bash
docker exec -i ties-postgres psql -U ties -d ties < database/init/01-create-views.sql
```

### Create Trapeze Tables
```bash
# TODO: Create trapeze-schema.sql
docker exec -i trapeze-postgres psql -U trapeze -d trapeze < database/trapeze-schema.sql
```

### Backup Database
```bash
# Backup TIES data
docker exec ties-postgres pg_dump -U ties -d ties > ties-backup.sql

# Backup Trapeze data
docker exec trapeze-postgres pg_dump -U trapeze -d trapeze > trapeze-backup.sql
```

### Restore Database
```bash
# Restore TIES data
docker exec -i ties-postgres psql -U ties -d ties < ties-backup.sql
```

## Development Workflow

### 1. Update TIES Views
```bash
# Edit init/01-create-views.sql
# Recreate views
docker exec -i ties-postgres psql -U ties -d ties < database/init/01-create-views.sql

# Test changes
./flink-extract.sh
```

### 2. Test Trapeze Queries
```bash
# Connect to VPN
# Run comparison (see TRAPEZE_QUERY_TESTING.md)
./compare-results.sh

# Review differences
# Update TrapezeSourceConnector.java if needed
```

### 3. Migrate New Data
```bash
# TIES migration
./gradlew runTIESMigrationALL

# Trapeze migration
./trapeze-extract.sh Aug25
```

## Troubleshooting

### Views Not Found
```bash
# Recreate views
docker exec -i ties-postgres psql -U ties -d ties < database/init/01-create-views.sql
```

### Permission Denied
```bash
# Check user permissions
docker exec ties-postgres psql -U ties -d ties -c "\du"
```

### Connection Refused
```bash
# Check containers are running
docker ps | grep postgres

# Start if needed
docker-compose up -d
```

## Related Documentation

- [TRAPEZE_QUERY_TESTING.md](TRAPEZE_QUERY_TESTING.md) - Query testing workflow
- [../TRAPEZE_PIPELINE.md](../TRAPEZE_PIPELINE.md) - Trapeze migration guide
- [../TIES_MIGRATION_GUIDE.md](../TIES_MIGRATION_GUIDE.md) - TIES migration guide
- [../DATA_SYNC_WORKFLOW.md](../DATA_SYNC_WORKFLOW.md) - Complete sync workflow
