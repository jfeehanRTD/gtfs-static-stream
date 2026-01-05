# Quick Start: Trapeze Data Pipeline

Get up and running with Trapeze data extraction in 5 minutes.

## What You Have

✅ **3 PostgreSQL Databases** (via Docker):
- **GTFS** (`localhost:5432`) - Legacy standalone mode
- **TIES** (`localhost:5433`) - GTFS source data
- **Trapeze** (`localhost:5434`) - Raw scheduling data

✅ **Database Management Tool** (`db-manage.sh`):
```bash
./db-manage.sh status              # Show all database status
./db-manage.sh start trapeze       # Start Trapeze database
./db-manage.sh connect trapeze     # Connect to database
```

✅ **Trapeze Schema** - Already loaded in `trapeze-postgres` container

## Quick Start Commands

### 1. Check Database Status
```bash
./db-manage.sh status
```

**Output:**
```
✓ Running     TIES Database (ties-postgres:5433)
✓ Running     TRAPEZE Database (trapeze-postgres:5434)
✗ Not Created GTFS Database (gtfs-postgres:5432)
```

### 2. Start All Databases
```bash
./db-manage.sh start all

# Or individually
./db-manage.sh start trapeze
./db-manage.sh start ties
./db-manage.sh start gtfs
```

### 3. Connect to Trapeze Database
```bash
./db-manage.sh connect trapeze

# Inside psql:
\dt trapeze_*                           # List tables
SELECT * FROM trapeze_signup_periods;   # View runboards
\q                                       # Exit
```

### 4. Verify Schema
```bash
docker exec trapeze-postgres psql -U trapeze -d trapeze -c "\dt trapeze_*"
```

**Expected Output: 9 tables**
- trapeze_active_stops
- trapeze_line_stops
- trapeze_lines
- trapeze_master_lines
- trapeze_master_patterns
- trapeze_signup_periods
- trapeze_stop_pattern
- trapeze_stop_pattern_flags
- trapeze_trips

## Extract Trapeze Data (Requires VPN)

### Option 1: JSON Export (Recommended)
```bash
# 1. Setup credentials
cp trapeze-config.sh.example ~/trapeze-config.sh
# Edit ~/trapeze-config.sh with your credentials

# 2. Connect VPN

# 3. Extract to JSON
./trapeze-extract.sh Aug25

# 4. Disconnect VPN

# 5. View JSON data
ls -lh data/trapeze-json/
jq '.[0]' data/trapeze-json/trapeze_active_stops.json
```

### Option 2: PostgreSQL Load
```bash
# 1. Setup credentials (same as above)

# 2. Connect VPN

# 3. Start PostgreSQL
./db-manage.sh start trapeze

# 4. Load data
./trapeze-migrate.sh Aug25

# 5. Query data
./db-manage.sh connect trapeze
```

## Database Management Cheat Sheet

```bash
# Status
./db-manage.sh status                    # Show all databases

# Start/Stop
./db-manage.sh start all                 # Start all
./db-manage.sh start trapeze            # Start one
./db-manage.sh stop all                  # Stop all

# Connect
./db-manage.sh connect trapeze          # Connect via psql

# Logs
./db-manage.sh logs trapeze             # Show container logs

# Reset (⚠️ DELETES ALL DATA)
./db-manage.sh reset trapeze            # Recreate database
```

## Docker Compose Commands

```bash
# Start all databases
docker-compose up -d

# Start specific database
docker-compose up -d trapeze-postgres
docker-compose up -d ties-postgres
docker-compose up -d postgres          # GTFS database

# Stop all
docker-compose down

# View logs
docker-compose logs trapeze-postgres

# List running containers
docker ps
```

## Verify Everything Works

### 1. Check Containers
```bash
docker ps --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"
```

**Expected:**
```
NAMES               STATUS          PORTS
trapeze-postgres    Up X minutes    0.0.0.0:5434->5432/tcp
ties-postgres       Up X minutes    0.0.0.0:5433->5432/tcp
```

### 2. Check Tables
```bash
./db-manage.sh connect trapeze
```

```sql
-- Inside psql
\dt trapeze_*

-- Should show 9 tables:
--   trapeze_active_stops
--   trapeze_line_stops
--   trapeze_lines
--   trapeze_master_lines
--   trapeze_master_patterns
--   trapeze_signup_periods
--   trapeze_stop_pattern
--   trapeze_stop_pattern_flags
--   trapeze_trips
```

### 3. Check Row Counts (After Loading Data)
```sql
SELECT
    'trapeze_active_stops' as table_name,
    COUNT(*) as rows
FROM trapeze_active_stops
UNION ALL
SELECT 'trapeze_trips', COUNT(*) FROM trapeze_trips
UNION ALL
SELECT 'trapeze_stop_pattern', COUNT(*) FROM trapeze_stop_pattern
ORDER BY 1;
```

## Troubleshooting

### Container Not Found
```bash
# Problem: "No such container: trapeze-postgres"

# Solution:
docker-compose up -d trapeze-postgres

# Verify:
docker ps | grep trapeze
```

### Schema Not Loaded
```bash
# Problem: Tables don't exist

# Solution:
docker exec -i trapeze-postgres psql -U trapeze -d trapeze < database/trapeze-schema.sql

# Verify:
docker exec trapeze-postgres psql -U trapeze -d trapeze -c "\dt trapeze_*"
```

### Port Already in Use
```bash
# Problem: "port is already allocated"

# Solution 1: Stop conflicting service
lsof -i :5434
kill <PID>

# Solution 2: Change port in docker-compose.yml
# Edit: "5434:5432" → "5435:5432"
```

### Can't Connect to Database
```bash
# Check if container is running
docker ps | grep trapeze

# Check logs
docker logs trapeze-postgres

# Wait for initialization
docker exec trapeze-postgres pg_isready -U trapeze
```

## Files Reference

| File | Purpose |
|------|---------|
| `db-manage.sh` | Database management tool |
| `docker-compose.yml` | Container definitions |
| `database/trapeze-schema.sql` | PostgreSQL schema |
| `trapeze-extract.sh` | Extract to JSON |
| `trapeze-migrate.sh` | Load to PostgreSQL |
| `trapeze-config.sh.example` | Credentials template |

## Next Steps

1. **Setup Trapeze Credentials**
   ```bash
   cp trapeze-config.sh.example ~/trapeze-config.sh
   chmod 600 ~/trapeze-config.sh
   # Edit with your Oracle Trapeze credentials
   ```

2. **First Data Extraction** (requires VPN)
   ```bash
   ./trapeze-extract.sh Oct25
   ```

3. **Explore Data**
   ```bash
   # JSON files
   jq '.[0]' data/trapeze-json/trapeze_active_stops.json

   # Or PostgreSQL
   ./db-manage.sh connect trapeze
   ```

4. **Read Full Documentation**
   - `TRAPEZE_PIPELINE.md` - Complete guide
   - `TRAPEZE_TABLES.md` - Table reference
   - `database/TRAPEZE_QUERY_TESTING.md` - Query testing

## Common Workflows

### Daily Development (No VPN)
```bash
# Work with pre-extracted JSON data
jq '.[] | select(.stop_id == "16TH")' data/trapeze-json/trapeze_active_stops.json

# Or query PostgreSQL (if data already loaded)
./db-manage.sh connect trapeze
```

### Monthly Data Refresh (Requires VPN)
```bash
# Connect VPN
./trapeze-extract.sh Nov25

# Disconnect VPN
# Continue working offline with new data
```

### Compare Runboards
```bash
# Extract multiple runboards
./trapeze-extract.sh Aug25
mv data/trapeze-json data/trapeze-json-aug25

./trapeze-extract.sh Oct25
mv data/trapeze-json data/trapeze-json-oct25

# Compare
diff <(jq '.[].stop_id' data/trapeze-json-aug25/trapeze_active_stops.json) \
     <(jq '.[].stop_id' data/trapeze-json-oct25/trapeze_active_stops.json)
```

## Success!

You now have:
- ✅ 3 PostgreSQL databases running
- ✅ Trapeze schema loaded
- ✅ Management tools ready
- ✅ Ready to extract data from Oracle Trapeze

**Questions?** See `TRAPEZE_PIPELINE.md` for the complete guide.
