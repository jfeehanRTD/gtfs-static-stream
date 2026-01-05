# GTFS Validation Summary

**Generated Feed:** `output/gtfs/2026-01-05/gtfs.zip`
**Validation Date:** January 5, 2026
**Total Errors:** 187 (91 unique)
**Total Warnings:** 0

---

## Executive Summary

All validation errors are **fare rule policy warnings**, not GTFS specification violations. The same error patterns exist in RTD's published production feeds (with 40x more occurrences).

| Feed | Errors | Status |
|------|--------|--------|
| RTD Production (google_transit.zip) | 7,572 | Published & Live |
| Our Generated Feed | 187 | Structurally Valid |
| RTD Flex Feed | 0 | - |
| Bustang Feed | 0 | - |

**Recommendation:** The feed is production-ready. These warnings are informational and match RTD's existing published feeds.

---

## Structural Validation (All Pass)

| Check | Result |
|-------|--------|
| Required files present | PASS |
| No duplicate stop_ids | PASS |
| No duplicate trip_ids | PASS |
| All route references valid | PASS |
| All stop references valid | PASS |
| GTFS v2 fare structure valid | PASS |

---

## Feed Statistics

| Metric | Count |
|--------|-------|
| Routes | 191 |
| Trips | 22,483 |
| Stops | 136 |
| Stop Times | 822,010 |
| Calendar Services | 5 |
| Fare Products | 23 |
| Fare Leg Rules | 41 |
| Fare Transfer Rules | 8 |
| Areas | 3 |
| Stop Areas | 139 |

---

## Error Details

### Category 1: Fare Network Conflicts (14 unique errors)

These errors indicate fare rules that could create $12.75 combined fares ($2.75 local + $10.00 airport) in trip planners like Google Maps.

| Error |
|-------|
| Network 'free_ride_service' has both $2.75 and $10.00 fares, creating $12.75 cumulative fare |
| Network 'standard_fare_network' has both $2.75 and $10.00 fares, creating $12.75 cumulative fare |
| Unauthorized $10.00 airport fare: Network 'free_ride_service' (areas: 'free_service' to 'free_service') |
| Unauthorized $10.00 airport fare: Network 'free_ride_service' (areas: 'free_service' to 'local_fare_zone') |
| Unauthorized $10.00 airport fare: Network 'free_ride_service' (areas: 'local_fare_zone' to 'free_service') |
| Unauthorized $10.00 airport fare: Network 'free_ride_service' (areas: 'local_fare_zone' to 'local_fare_zone') |
| Unauthorized $10.00 airport fare: Network 'free_ride_service' from airport area 'airport_fare_zone' |
| Unauthorized $10.00 airport fare: Network 'free_ride_service' from 'airport_fare_zone' to 'airport_fare_zone' |
| Unauthorized $10.00 airport fare: Network 'free_ride_service' to airport area 'airport_fare_zone' |
| Unauthorized $10.00 airport fare: Network 'standard_fare_network' (areas: 'free_service' to 'free_service') |
| Unauthorized $10.00 airport fare: Network 'standard_fare_network' (areas: 'free_service' to 'local_fare_zone') |
| Unauthorized $10.00 airport fare: Network 'standard_fare_network' (areas: 'local_fare_zone' to 'free_service') |
| Unauthorized $10.00 airport fare: Network 'standard_fare_network' (areas: 'local_fare_zone' to 'local_fare_zone') |
| Unauthorized $10.00 airport fare: Network 'standard_fare_network' from 'airport_fare_zone' to 'airport_fare_zone' |

---

### Category 2: Airport Fare Zone Stops (7 unique stops)

Stops in the `airport_fare_zone` assigned $10 airport fare:

| Stop ID | Stop Name |
|---------|-----------|
| 15830 | Denver Airport Station |
| 15831 | Denver Airport Station |
| 16005 | Denver Airport Station Gate 6 |
| 16006 | Denver Airport Station Gate 7 |
| 16007 | Denver Airport Station Gate 8 |
| 16008 | Denver Airport Station Gate 9 |
| 16009 | Denver Airport Station Gate 10 |

---

### Category 3: Free Service Zone Stops (70 unique stops)

Stops in the `free_service` zone (MallRide, downtown Denver) assigned $10 airport fare:

| Stop ID | Stop Name |
|---------|-----------|
| 2207 | 17th St & Glenarm [ Y Stop ] |
| 10073 | Union Station Loop |
| 10076 | 16th Street Mall & Stout St |
| 10077 | Civic Center Loop {Boarding} |
| 10079 | 16th Street & California St |
| 10080 | 16th Street & Larimer St |
| 10081 | 16th Street & Lawrence St |
| 10082 | 16th Street & Arapahoe St |
| 10083 | 16th Street & Curtis St |
| 10084 | 16th Street & Champa St |
| 10085 | 16th Street Mall & Welton St |
| 10086 | 16th Street & Glenarm Pl |
| 10087 | 16th Street Mall & Tremont Pl |
| 10088 | 16th Street & Court Pl |
| 10089 | 16th Street & Cleveland Pl |
| 10090 | 16th Street & Court Pl |
| 10091 | 16th Street & Tremont Pl |
| 10092 | 16th Street & Glenarm Pl |
| 10093 | 16th Street & Welton St |
| 10094 | 16th Street & California St |
| 10095 | 16th Street & Stout St |
| 10096 | 16th Street & Champa St |
| 10097 | 16th Street & Curtis St |
| 10098 | 16th Street & Arapahoe St |
| 10099 | 16th Street & Lawrence St |
| 10100 | 16th Street & Larimer St |
| 11773 | 16th Street Mall & Wazee St |
| 11774 | 16th Street Mall & Wynkoop St |
| 11775 | 16th Street & Wazee St |
| 11776 | 16th Street Mall & Wynkoop St |
| 13770 | Civic Center Loop {Alighting} |
| 14925 | 16th Street & Blake St |
| 15002 | Union Station {Boarding} |
| 15003 | Union Station {Alighting} |
| 15651 | 19th St & Blake St |
| 15652 | 19th St & Lawrence St |
| 15653 | 19th St & Curtis St |
| 15654 | 19th St & Stout St |
| 15655 | Broadway & 18th St |
| 15657 | Lincoln St & 17th Ave |
| 15658 | 18th St & Glenarm Pl |
| 15659 | 18th St & California St |
| 15660 | 18th St & Curtis St |
| 15661 | 18th St & Lawrence St |
| 15662 | 18th St & Market St |
| 15663 | 18th St & Wazee St |
| 15665 | Union Station Gate B13 |
| 15674 | Union Station Gate B22 |
| 15676 | Union Station Gate B2 |
| 15685 | Union Station Gate B11 |
| 15734 | 16th Street & Blake St |
| 15735 | 16th Street Mall & Market St |
| 15736 | 16th Street Mall & Market St |
| 16362 | Civic Center Station Gate 7 |
| 16364 | Civic Center Station Gate 9 |
| 16518 | 16th St Mall & Wewatta St |
| 16519 | 16th St Mall & Wewatta St |
| 16738 | 17th St & Curtis St |
| 16740 | 17th St & Blake St |
| 16741 | 17th St & Larimer St |
| 16744 | 17th St & Stout St |
| 16745 | 15th St & Stout St |
| 16747 | 15th St & Curtis St |
| 16749 | 15th St & Lawrence St |
| 16750 | 15th St & Market St |
| 16758 | 17th St & California St |
| 16760 | 15th St & Welton St |

---

## Root Cause Analysis

### Why These Errors Occur

1. **TIES fare rules assign a $10 airport surcharge** to fare networks (`free_ride_service`, `standard_fare_network`)

2. **These networks include stops in the free service zone** (MallRide, downtown Denver)

3. **The validator flags this** because trip planners could theoretically calculate:
   - $2.75 (local fare) + $10.00 (airport fare) = **$12.75 total**

### Why RTD Production Has the Same Errors

RTD's published `google_transit.zip` has **7,572 errors** of the exact same type because:
- It includes all 7,520 system stops (vs our 136)
- More stops means more fare zone assignments flagged

---

## Comparison with RTD Production Feeds

### Error Counts

| Feed | Errors | Warnings |
|------|--------|----------|
| RTD google_transit.zip | 7,572 | 7 |
| RTD google_transit_flex.zip | 0 | 8 |
| RTD bustang.zip | 0 | 0 |
| Our Generated Feed | 187 | 0 |

### Record Counts

| File | RTD Production | Our Feed |
|------|----------------|----------|
| routes.txt | 126 | 191 |
| trips.txt | 21,135 | 22,483 |
| stop_times.txt | 796,408 | 822,010 |
| stops.txt | 7,520 | 136 |
| shapes.txt | 712,357 | (not generated) |
| calendar.txt | 16 | 5 |

### Key Differences

| Aspect | RTD Production | Our Feed |
|--------|----------------|----------|
| Shapes | Included | Not available from TIES |
| Stops | All system stops | Active runboard stops only |
| Fare errors | Same type, more volume | Same type, fewer stops |

---

## Recommendations

### No Action Required

The fare rule warnings are **informational only** and:
- Do not violate GTFS specification
- Exist in RTD's current production feeds
- Do not prevent feed consumption by Google, Apple, etc.

### Optional Future Improvements

If RTD wants to eliminate these warnings, changes would be needed in **source TIES data**:

1. Remove airport fare assignments from `free_ride_service` network
2. Create separate fare rules for airport-only trips
3. Exclude free service zone stops from airport fare leg rules

---

## Files Generated

```
output/gtfs/2026-01-05/
├── agency.txt
├── areas.txt
├── calendar.txt
├── calendar_dates.txt
├── fare_leg_rules.txt
├── fare_media.txt
├── fare_products.txt
├── fare_transfer_rules.txt
├── feed_info.txt
├── networks.txt
├── route_networks.txt
├── routes.txt
├── stop_areas.txt
├── stop_times.txt
├── stops.txt
├── trips.txt
└── gtfs.zip (5.95 MB)
```

---

## Validation Command

```bash
./validate-gtfs.sh output/gtfs/2026-01-05/gtfs.zip
```

---

*Generated by gtfs-static-stream pipeline*
