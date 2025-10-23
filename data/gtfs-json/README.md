# GTFS JSON Data Sinks

This directory contains JSON data files exported from the TIES PostgreSQL database.

## Files

The following 16 JSON files are generated:
- gtfs_agency.json
- gtfs_routes.json
- gtfs_trips.json
- gtfs_stops.json
- gtfs_stop_times.json (194 MB - largest file)
- gtfs_calendar.json
- gtfs_calendar_dates.json
- gtfs_feed_info.json
- gtfs_fare_media.json
- gtfs_fare_products.json
- gtfs_fare_leg_rules.json
- gtfs_fare_transfer_rules.json
- gtfs_areas.json
- gtfs_stop_areas.json
- gtfs_networks.json
- gtfs_route_networks.json

**Total size:** ~200 MB (835,798 rows)

## Generate JSON Files

### One-Time Export from PostgreSQL TIES

```bash
# Ensure ties-postgres is running (port 5433)
docker ps | grep ties-postgres

# Export data to JSON
./database/export-to-json.sh
```

This will create all 16 JSON files in this directory.

## Why JSON Files Are Not in Git

These files exceed GitHub's file size limit (gtfs_stop_times.json is 194 MB).

**Alternative included:** The project includes CSV sample data (32 MB) in `database/sample-data/` which can be used with standalone mode.

## Usage

Once generated, the JSON files are used by:
- `./flink-extract.sh` - Main Flink GTFS extraction
- `./check-for-changes.sh` - Change detection
- `./sync-from-oracle.sh` - Data synchronization

## More Information

See [DATA_SYNC_WORKFLOW.md](../docs/DATA_SYNC_WORKFLOW.md) for complete documentation.
