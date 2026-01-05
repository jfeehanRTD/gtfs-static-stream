#!/usr/bin/env python3
"""
Reconciliation Script: Trapeze → TIES Stop Synchronization

This script analyzes the relationship between Trapeze (source) and TIES (published)
stop data and provides recommendations for syncing the two systems.

Key Findings:
1. Stop IDs are NOT reliable linking keys (same ID = different locations)
2. Coordinate matching finds 699 matches between 136 TIES and 9,950 Trapeze stops
3. Many-to-one relationship: Multiple Trapeze stops map to one TIES parent stop
4. TIES uses consolidated stops, Trapeze uses granular stops (gates, platforms)

Usage:
    python3 reconcile-trapeze-ties.py

    # With output files
    python3 reconcile-trapeze-ties.py --output-dir data/reconciliation
"""

import json
import math
import sys
import argparse
from collections import defaultdict
from pathlib import Path


def haversine_distance(lat1, lon1, lat2, lon2):
    """Calculate distance in meters between two lat/lon points"""
    R = 6371000  # Earth radius in meters
    phi1 = math.radians(lat1)
    phi2 = math.radians(lat2)
    delta_phi = math.radians(lat2 - lat1)
    delta_lambda = math.radians(lon2 - lon1)

    a = math.sin(delta_phi/2)**2 + math.cos(phi1) * math.cos(phi2) * math.sin(delta_lambda/2)**2
    c = 2 * math.atan2(math.sqrt(a), math.sqrt(1-a))

    return R * c


def load_stops(json_file):
    """Load stops from JSON file"""
    with open(json_file, 'r') as f:
        data = json.load(f)

    stops = []
    for stop in data:
        try:
            stops.append({
                'id': str(stop['stop_id']),
                'name': stop['stop_name'],
                'lat': float(stop['stop_lat']),
                'lon': float(stop['stop_lon']),
                'zone': stop.get('fare_zone') or stop.get('zone_id'),
                'raw': stop
            })
        except (KeyError, ValueError, TypeError) as e:
            print(f"Warning: Skipping malformed stop: {e}", file=sys.stderr)

    return stops


def find_coordinate_matches(ties_stops, trapeze_stops, threshold_meters=50):
    """Find stops that match by coordinate proximity"""
    matches = []

    for ties_stop in ties_stops:
        ties_matches = []
        for trapeze_stop in trapeze_stops:
            dist = haversine_distance(
                ties_stop['lat'], ties_stop['lon'],
                trapeze_stop['lat'], trapeze_stop['lon']
            )
            if dist < threshold_meters:
                ties_matches.append({
                    'ties_stop': ties_stop,
                    'trapeze_stop': trapeze_stop,
                    'distance_m': round(dist, 2)
                })

        if ties_matches:
            matches.append({
                'ties_stop': ties_stop,
                'trapeze_matches': ties_matches,
                'match_count': len(ties_matches)
            })

    return matches


def analyze_publication_criteria(trapeze_stops, matched_trapeze_ids):
    """Analyze which Trapeze stops should be published to TIES"""

    published = []
    unpublished = []

    for stop in trapeze_stops:
        if stop['id'] in matched_trapeze_ids:
            published.append(stop)
        else:
            unpublished.append(stop)

    print(f"\n{'='*60}")
    print("Publication Criteria Analysis")
    print(f"{'='*60}\n")

    print(f"Published to TIES: {len(published)} stops")
    print(f"Not published: {len(unpublished)} stops")
    print()

    # Analyze unpublished stops
    print("Sample unpublished stops (first 10):")
    for stop in unpublished[:10]:
        print(f"  {stop['id']:6s} - {stop['name'][:60]}")
    print()

    # Check for patterns in stop names
    print("Analyzing stop name patterns...")
    gate_count = sum(1 for s in unpublished if 'gate' in s['name'].lower())
    platform_count = sum(1 for s in unpublished if 'platform' in s['name'].lower())
    track_count = sum(1 for s in unpublished if 'track' in s['name'].lower())

    print(f"  Unpublished stops with 'Gate': {gate_count}")
    print(f"  Unpublished stops with 'Platform': {platform_count}")
    print(f"  Unpublished stops with 'Track': {track_count}")
    print()

    return {
        'published': published,
        'unpublished': unpublished,
        'criteria': {
            'has_gate': gate_count,
            'has_platform': platform_count,
            'has_track': track_count
        }
    }


def generate_mapping_table(matches):
    """Generate a mapping table between TIES and Trapeze stops"""
    mapping = []

    for match in matches:
        ties_stop = match['ties_stop']
        for trapeze_match in match['trapeze_matches']:
            trapeze_stop = trapeze_match['trapeze_stop']
            distance = trapeze_match['distance_m']

            mapping.append({
                'ties_stop_id': ties_stop['id'],
                'ties_stop_name': ties_stop['name'],
                'trapeze_stop_id': trapeze_stop['id'],
                'trapeze_stop_name': trapeze_stop['name'],
                'distance_meters': distance,
                'ties_coordinates': {'lat': ties_stop['lat'], 'lon': ties_stop['lon']},
                'trapeze_coordinates': {'lat': trapeze_stop['lat'], 'lon': trapeze_stop['lon']},
                'relationship': 'parent-child' if distance < 50 else 'nearby'
            })

    return mapping


def main():
    parser = argparse.ArgumentParser(description='Reconcile Trapeze and TIES stop data')
    parser.add_argument('--trapeze-json', default='data/trapeze-json/trapeze_active_stops.json',
                       help='Path to Trapeze stops JSON file')
    parser.add_argument('--ties-json', default='/tmp/ties_stops_export.json',
                       help='Path to TIES stops JSON file')
    parser.add_argument('--output-dir', default='data/reconciliation',
                       help='Output directory for reconciliation files')
    parser.add_argument('--threshold', type=int, default=50,
                       help='Distance threshold in meters for matching (default: 50)')

    args = parser.parse_args()

    print(f"\n{'='*60}")
    print("Trapeze → TIES Stop Reconciliation")
    print(f"{'='*60}\n")

    # Load data
    print(f"Loading Trapeze stops from: {args.trapeze_json}")
    trapeze_stops = load_stops(args.trapeze_json)
    print(f"  Loaded {len(trapeze_stops)} Trapeze stops")

    print(f"Loading TIES stops from: {args.ties_json}")
    ties_stops = load_stops(args.ties_json)
    print(f"  Loaded {len(ties_stops)} TIES stops")
    print()

    # Find coordinate matches
    print(f"Finding coordinate matches (within {args.threshold}m)...")
    matches = find_coordinate_matches(ties_stops, trapeze_stops, args.threshold)

    total_trapeze_matches = sum(m['match_count'] for m in matches)
    print(f"  Found {len(matches)} TIES stops with matches")
    print(f"  Total Trapeze stops matched: {total_trapeze_matches}")
    print()

    # Calculate coverage
    ties_coverage = (len(matches) / len(ties_stops)) * 100
    trapeze_coverage = (total_trapeze_matches / len(trapeze_stops)) * 100

    print(f"📊 Coverage Statistics:")
    print(f"  TIES stops with Trapeze match: {len(matches)}/{len(ties_stops)} ({ties_coverage:.1f}%)")
    print(f"  Trapeze stops matched to TIES: {total_trapeze_matches}/{len(trapeze_stops)} ({trapeze_coverage:.1f}%)")
    print()

    # Show many-to-one relationships
    print("🔍 Many-to-One Relationships (TIES stops with multiple Trapeze matches):")
    multi_match = [m for m in matches if m['match_count'] > 1]
    multi_match.sort(key=lambda x: x['match_count'], reverse=True)

    for match in multi_match[:10]:
        ties_stop = match['ties_stop']
        print(f"\n  TIES {ties_stop['id']} - {ties_stop['name']}")
        print(f"  ({match['match_count']} Trapeze stops within {args.threshold}m):")
        for tm in match['trapeze_matches'][:5]:
            trapeze_stop = tm['trapeze_stop']
            print(f"    → Trapeze {trapeze_stop['id']:6s} - {trapeze_stop['name'][:50]} ({tm['distance_m']}m)")
        if match['match_count'] > 5:
            print(f"    ... and {match['match_count'] - 5} more")
    print()

    # Generate mapping table
    print("Generating stop mapping table...")
    mapping = generate_mapping_table(matches)
    print(f"  Created {len(mapping)} mapping entries")
    print()

    # Analyze publication criteria
    matched_trapeze_ids = set()
    for match in matches:
        for tm in match['trapeze_matches']:
            matched_trapeze_ids.add(tm['trapeze_stop']['id'])

    analysis = analyze_publication_criteria(trapeze_stops, matched_trapeze_ids)

    # Save output files
    output_dir = Path(args.output_dir)
    output_dir.mkdir(parents=True, exist_ok=True)

    print(f"\n{'='*60}")
    print("Saving Output Files")
    print(f"{'='*60}\n")

    # Save mapping table
    mapping_file = output_dir / 'trapeze_ties_mapping.json'
    with open(mapping_file, 'w') as f:
        json.dump(mapping, f, indent=2)
    print(f"✓ Mapping table: {mapping_file}")

    # Save unpublished stops
    unpublished_file = output_dir / 'trapeze_unpublished_stops.json'
    with open(unpublished_file, 'w') as f:
        json.dump(analysis['unpublished'], f, indent=2)
    print(f"✓ Unpublished stops: {unpublished_file}")

    # Save summary report
    summary = {
        'summary': {
            'trapeze_total': len(trapeze_stops),
            'ties_total': len(ties_stops),
            'ties_with_match': len(matches),
            'trapeze_matched': total_trapeze_matches,
            'trapeze_unmatched': len(trapeze_stops) - total_trapeze_matches,
            'ties_coverage_percent': round(ties_coverage, 1),
            'trapeze_coverage_percent': round(trapeze_coverage, 1)
        },
        'relationships': {
            'one_to_one': sum(1 for m in matches if m['match_count'] == 1),
            'one_to_many': sum(1 for m in matches if m['match_count'] > 1),
            'max_matches_per_ties_stop': max(m['match_count'] for m in matches) if matches else 0
        },
        'publication_criteria': analysis['criteria']
    }

    summary_file = output_dir / 'reconciliation_summary.json'
    with open(summary_file, 'w') as f:
        json.dump(summary, f, indent=2)
    print(f"✓ Summary report: {summary_file}")

    print(f"\n{'='*60}")
    print("Recommendations")
    print(f"{'='*60}\n")

    print("1. Stop ID Linking:")
    print("   - DO NOT use stop_id as a linking key")
    print("   - Use coordinate-based matching (within 50m threshold)")
    print("   - Consider the many-to-one relationship")
    print()

    print("2. Data Synchronization:")
    print(f"   - {len(analysis['unpublished'])} Trapeze stops are not published to TIES")
    print("   - Many appear to be gates/platforms/tracks (detailed stops)")
    print("   - TIES consolidates these into parent stops")
    print()

    print("3. Publication Strategy:")
    print("   - Keep TIES as curated subset for public GTFS")
    print("   - Use Trapeze for internal operations and detailed routing")
    print("   - Maintain mapping table for cross-reference")
    print()

    print("4. Next Steps:")
    print(f"   - Review unpublished stops: {unpublished_file}")
    print(f"   - Validate mapping table: {mapping_file}")
    print("   - Consider creating parent_station relationships in GTFS")
    print("   - Implement automated sync process using coordinate matching")
    print()


if __name__ == '__main__':
    main()
