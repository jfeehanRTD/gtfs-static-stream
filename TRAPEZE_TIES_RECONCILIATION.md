# Trapeze-TIES Stop Reconciliation Guide

## Overview

This document explains the relationship between Trapeze (source scheduling system) and TIES (published GTFS data) stop databases, and provides a reconciliation strategy for synchronizing them.

## Key Findings

### 1. **Stop IDs Are NOT Reliable Linking Keys** ⚠️

The same `stop_id` can refer to completely different physical locations in each system:

**Example - Stop ID "10073":**
- **TIES**: "Union Station Loop" at (39.755, -105.003)
- **Trapeze**: "W 10th Ave & Raleigh St" at (39.733, -105.042)
- **Distance**: ~2.2 km apart - completely different locations!

**Conclusion**: DO NOT use `stop_id` as a linking key between systems.

### 2. **Many-to-One Relationship**

- **TIES**: 136 stops (curated, parent stops for public GTFS)
- **Trapeze**: 9,950 stops (comprehensive, includes all gates/platforms)
- **Matches**: 699 Trapeze stops map to 104 TIES stops (within 50m)

**Coverage**:
- 76.5% of TIES stops have at least one Trapeze match
- Only 7.0% of Trapeze stops are published to TIES
- 93 TIES stops have multiple Trapeze matches (one-to-many)

**Example - Union Station:**
- 1 TIES stop: "Wewatta St & 17th St"
- Maps to 40+ Trapeze stops: Gate B17, Gate B18, Gate B4, etc.

### 3. **Data Model Differences**

**TIES (Public GTFS)**:
- Consolidated parent stops for public consumption
- Simpler, user-friendly naming
- Focused on passenger information

**Trapeze (Operations)**:
- Detailed granular stops (gates, platforms, tracks)
- Internal routing and scheduling precision
- Includes non-passenger stops (nodes, timing points)

## Reconciliation Strategy

### Use Coordinate-Based Matching

The most reliable way to link stops between systems:

```python
# Match stops within 50 meters
if haversine_distance(ties_lat, ties_lon, trapeze_lat, trapeze_lon) < 50:
    # These stops are related
```

**Why 50 meters?**
- Accounts for GPS accuracy variations
- Captures parent/child relationships (station + gates)
- Excludes unrelated stops at different intersections

### Generated Files

Run the reconciliation script to generate mapping files:

```bash
python3 reconcile-trapeze-ties.py
```

**Output files** (in `data/reconciliation/`):

1. **`trapeze_ties_mapping.json`** (278KB)
   - 699 mapping entries linking Trapeze to TIES
   - Includes coordinates, distances, relationship types

2. **`trapeze_unpublished_stops.json`** (4.8MB)
   - 9,251 Trapeze stops NOT published to TIES
   - For analysis of what should be published

3. **`reconciliation_summary.json`** (434B)
   - Statistics and coverage metrics
   - One-to-one vs one-to-many relationships

### Mapping Table Format

```json
{
  "ties_stop_id": "15740",
  "ties_stop_name": "Wewatta St & 17th St",
  "trapeze_stop_id": "34312",
  "trapeze_stop_name": "Union Station Gate B17",
  "distance_meters": 25.54,
  "ties_coordinates": {"lat": 39.753, "lon": -105.001},
  "trapeze_coordinates": {"lat": 39.753, "lon": -105.001},
  "relationship": "parent-child"
}
```

## Publication Criteria

### What Gets Published to TIES?

Based on analysis of the 699 matched stops:

**Published stops** (7% of Trapeze):
- Major stations and transit centers
- Public-facing passenger stops
- Parent stops representing multiple gates/platforms
- Stops with valid coordinates in GTFS views

**NOT published** (93% of Trapeze):
- Internal gates and platforms (536 stops)
- Track-specific stops (39 stops)
- Node/timing points not for passenger boarding
- Duplicate stop locations with different IDs
- Infrastructure/maintenance stops

### Stop Name Patterns

**Gates/Platforms** (not individually published):
- "Union Station Gate B13"
- "Civic Center Station Gate 7"
- "Denver Airport Station Gate 8"

**Consolidated in TIES** (published as parent):
- "Union Station Loop"
- "Civic Center Mall Loop"
- "Denver Airport Station"

## Synchronization Workflow

### Manual Reconciliation Process

1. **Export TIES data**:
   ```bash
   docker exec ties-postgres psql -U ties -d ties -t -A -c \
     "SELECT json_agg(row_to_json(t)) FROM (
       SELECT stop_id, stop_name, stop_lat, stop_lon, zone_id as fare_zone
       FROM ties_google_stops_vw ORDER BY stop_id
     ) t" | jq '.' > /tmp/ties_stops_export.json
   ```

2. **Extract Trapeze data**:
   ```bash
   ./trapeze-extract.sh Aug25 json
   ```

3. **Run reconciliation**:
   ```bash
   python3 reconcile-trapeze-ties.py \
     --trapeze-json data/trapeze-json/trapeze_active_stops.json \
     --ties-json /tmp/ties_stops_export.json \
     --output-dir data/reconciliation
   ```

4. **Review outputs**:
   - Check `trapeze_ties_mapping.json` for stop relationships
   - Analyze `trapeze_unpublished_stops.json` for missing data
   - Validate coverage in `reconciliation_summary.json`

### Automated Sync (Future)

Recommended approach for keeping systems in sync:

1. **Use Trapeze as Source of Truth**
   - Extract all active stops from Trapeze Oracle database
   - Apply publication criteria (exclude gates, internal stops)
   - Generate new TIES entries using coordinate matching

2. **Maintain Mapping Table**
   - Store many-to-one relationships in database
   - Update when Trapeze data changes (new runboard)
   - Preserve TIES stop_ids to avoid breaking GTFS consumers

3. **Coordinate-Based Deduplication**
   - Consolidate Trapeze stops within 50m into single TIES stop
   - Use most common name or shortest name for parent stop
   - Create GTFS `parent_station` relationships for gates

## Common Questions

### Q: Why do the same stop IDs refer to different locations?

**A**: Stop IDs have been reused over time as stops are deactivated and new ones created. The ID space is limited and gets recycled. Always use coordinate matching.

### Q: Should we sync all Trapeze stops to TIES?

**A**: No. TIES should remain a curated subset for public GTFS. Internal gates, platforms, and timing points are operational details that confuse passengers.

### Q: How often should we reconcile?

**A**: After each new runboard release (typically 2-4 times per year) or when significant stop changes occur.

### Q: What about stop codes (stop_abbreviation in TIES)?

**A**: Also not reliable. Stop codes in TIES (like "23022") don't match Trapeze stop_ids (like "10023"). Use coordinates.

### Q: How do we handle the many-to-one relationships in GTFS?

**A**: Use the GTFS `parent_station` field:
- TIES stop = parent station (location_type = 1)
- Trapeze gates = child stops (location_type = 0, parent_station = TIES stop_id)

## Statistics Summary

| Metric | Value |
|--------|-------|
| Trapeze stops (total) | 9,950 |
| TIES stops (total) | 136 |
| TIES stops with matches | 104 (76.5%) |
| Trapeze stops matched | 699 (7.0%) |
| Trapeze stops unpublished | 9,251 (93.0%) |
| One-to-one relationships | 11 |
| One-to-many relationships | 93 |
| Max matches per TIES stop | 40 |

## Recommendations

1. **Data Linking**:
   - ✅ Use coordinate-based matching (within 50m)
   - ❌ Do NOT use stop_id as linking key
   - ✅ Maintain mapping table in database

2. **Publication Strategy**:
   - Keep TIES as curated subset for GTFS
   - Use Trapeze for operational/internal purposes
   - Consider implementing parent_station in GTFS v2

3. **Synchronization**:
   - Run reconciliation after each new runboard
   - Review unpublished stops for new stations
   - Automate sync using mapping table + coordinate logic

4. **Data Quality**:
   - Validate coordinate accuracy in both systems
   - Investigate stops with large coordinate differences
   - Document publication criteria for future runboards

## Files and Scripts

| File | Purpose |
|------|---------|
| `reconcile-trapeze-ties.py` | Main reconciliation script |
| `compare-ties-trapeze-stops.sh` | Quick comparison script |
| `data/reconciliation/trapeze_ties_mapping.json` | Stop mapping table |
| `data/reconciliation/trapeze_unpublished_stops.json` | Unpublished stops list |
| `data/reconciliation/reconciliation_summary.json` | Statistics summary |

## Examples

### Finding Trapeze Stops for a TIES Stop

```bash
# Find all Trapeze stops near TIES stop 10073
jq '[.[] | select(.ties_stop_id == "10073")]' \
  data/reconciliation/trapeze_ties_mapping.json
```

### Finding TIES Parent for Trapeze Stop

```bash
# Find TIES parent for Trapeze stop 34312
jq '[.[] | select(.trapeze_stop_id == "34312")]' \
  data/reconciliation/trapeze_ties_mapping.json | jq '.[0].ties_stop_name'
```

### Checking Publication Status

```bash
# Is Trapeze stop 10007 published to TIES?
jq '.[] | select(.stop_id == "10007")' \
  data/reconciliation/trapeze_unpublished_stops.json
```

## Contact

For questions about this reconciliation process, see:
- Trapeze extraction: `TRAPEZE_PIPELINE.md`
- TIES migration: `TIES_MIGRATION_GUIDE.md`
- GTFS generation: `CLAUDE.md`
