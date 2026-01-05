# GTFS Pipeline - Quick Reference

## 🚀 Most Common Commands

### Daily GTFS Generation (No VPN, Fast)
```bash
./sync-and-extract.sh --skip-sync
# Uses cached JSON data → generates GTFS in 2 seconds
```

### Full Sync + Extract (Every Few Months)
```bash
# Prerequisites: Connect VPN first!
./sync-and-extract.sh
# Does: Oracle → PostgreSQL → JSON → GTFS → Validate
```

### Quick Flink Extract Only
```bash
./flink-extract.sh
# Output: output/gtfs/YYYY-MM-DD/gtfs.zip
```

---

## 📊 Data Sync Commands

### Option 1: Automated Full Sync (Recommended)
```bash
# One command: Oracle → PostgreSQL → JSON
# Requires: VPN + Oracle credentials
./sync-from-oracle.sh
```

### Option 2: Manual Two-Step Sync
```bash
# Step 1: Oracle → PostgreSQL (requires VPN)
source ~/ties-oracle-config.sh
./gradlew runTIESMigrationRTD

# Step 2: PostgreSQL → JSON (disconnect VPN first!)
./sync-from-postgres.sh
```

### Option 3: PostgreSQL → JSON Only
```bash
# No VPN needed, just export PostgreSQL to JSON
./sync-from-postgres.sh
```

---

## 🔍 Validation & Comparison

```bash
# Validate generated GTFS
./validate-gtfs.sh output/gtfs/$(date +%Y-%m-%d)/gtfs.zip

# Compare with RTD published feed
./compare-with-rtd-published.sh

# Check if sync is needed
./check-for-changes.sh
```

---

## 🔧 Database Management

```bash
# Start PostgreSQL TIES
docker-compose up -d ties-postgres

# Stop PostgreSQL TIES
docker-compose down

# Connect to database
docker exec -it ties-postgres psql -U ties -d ties

# Check stop count
docker exec ties-postgres psql -U ties -d ties -c \
  "SELECT COUNT(*) FROM ties_google_stops_vw"
```

---

## 📁 Key Files & Locations

| What | Where | Size |
|------|-------|------|
| JSON Data | `data/gtfs-json/` | ~200MB, 16 files |
| GTFS Output | `output/gtfs/YYYY-MM-DD/` | ~7MB zip |
| Oracle Config | `~/ties-oracle-config.sh` | Credentials |
| Docker Compose | `docker-compose.yml` | PostgreSQL containers |

---

## ⏱️ Timing

| Operation | Time | VPN Required |
|-----------|------|--------------|
| Oracle → PostgreSQL | 3-8 min (local), 15-25 min (remote) | ✅ Yes |
| PostgreSQL → JSON | ~10 seconds | ❌ No |
| JSON → GTFS (Flink) | ~2 seconds | ❌ No |
| GTFS Validation | ~5 seconds | ❌ No |

---

## 🔄 When to Sync Data

**Sync every few months when:**
- RTD announces schedule changes
- New routes or stops are added
- Service patterns change (holidays, etc.)

**Don't sync if:**
- Just generating GTFS for testing
- No schedule changes announced
- Recently synced (within last month)

---

## 💡 Pro Tips

### Fast Daily Workflow (No VPN)
```bash
./sync-and-extract.sh --skip-sync  # 2 seconds!
```

### Check Before Syncing
```bash
./check-for-changes.sh
# Shows if Oracle/PostgreSQL/JSON differ
```

### Monitor Continuously
```bash
# Check every hour
./monitor-ties-changes.sh 60

# Auto-sync when changes detected
AUTO_SYNC=true ./monitor-ties-changes.sh 60
```

### Compare Specific Data
```bash
./inspect-data-changes.sh stops
./inspect-data-changes.sh routes
./inspect-data-changes.sh trips
```

---

## 🐛 Troubleshooting

### "Cannot connect to Oracle"
```bash
# 1. Connect VPN
# 2. Check credentials
source ~/ties-oracle-config.sh
echo $ORACLE_TIES_URL
# Should be: jdbc:oracle:thin:@10.1.77.23:1521/ops2p

# 3. Test connection
ping 10.1.77.23
```

### "ties-postgres not running"
```bash
cd /Users/jamesfeehan/demo/rtd-gtfs-pipeline-refArch1
docker-compose up -d ties-postgres
docker ps | grep ties-postgres
```

### "Claude Code not working"
```bash
# Disconnect from VPN!
# Claude Code requires internet access without VPN
```

### "JSON files out of date"
```bash
# Check what changed
./check-for-changes.sh

# Then sync
./sync-from-oracle.sh  # Full sync (VPN required)
# OR
./sync-from-postgres.sh  # PostgreSQL only (no VPN)
```

---

## 📚 Full Documentation

- **Complete Guide**: [PIPELINE_GUIDE.md](PIPELINE_GUIDE.md)
- **Data Sync Workflow**: [docs/DATA_SYNC_WORKFLOW.md](docs/DATA_SYNC_WORKFLOW.md)
- **Oracle VPN Setup**: [ORACLE_VPN_SETUP.md](ORACLE_VPN_SETUP.md)
- **TIES Migration**: [TIES_MIGRATION_GUIDE.md](TIES_MIGRATION_GUIDE.md)
- **Claude Instructions**: [CLAUDE.md](CLAUDE.md)

---

## 🎯 Decision Tree

**Need GTFS feed right now?**
- → `./sync-and-extract.sh --skip-sync` (2 seconds)

**RTD announced schedule changes?**
- → Connect VPN → `./sync-and-extract.sh` (8-10 minutes)

**Want to check if sync is needed?**
- → `./check-for-changes.sh`

**Just want to test extraction?**
- → `./flink-extract.sh`

**Need to validate existing GTFS?**
- → `./validate-gtfs.sh output/gtfs/YYYY-MM-DD/gtfs.zip`

---

## 📦 Data Flow Summary

```
┌─────────────────────────────────────────────────────────────┐
│  FULL SYNC (Every Few Months)                               │
├─────────────────────────────────────────────────────────────┤
│                                                             │
│  Oracle TIES (VPN) ──→ PostgreSQL TIES ──→ JSON Files      │
│     10.1.77.23:1521        5433/ties          200MB         │
│     ops2p service          14 tables          16 files      │
│     ~7,500 stops           GTFS views         version ctrl  │
│                                                             │
└─────────────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────────────┐
│  DAILY GENERATION (Anytime, No VPN)                         │
├─────────────────────────────────────────────────────────────┤
│                                                             │
│  JSON Files ──→ Flink Processing ──→ GTFS Feed             │
│   200MB            2 seconds           gtfs.zip             │
│   16 files         Pure Flink 2.0      16 .txt files       │
│   Offline OK       No database         7,512 stops          │
│                                                             │
└─────────────────────────────────────────────────────────────┘
```
