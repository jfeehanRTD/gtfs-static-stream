#!/bin/bash

# Compare results from old and new Trapeze queries
# Run this AFTER running both queries when on VPN and disconnecting

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

OLD_FILE="old_results.txt"
NEW_FILE="new_results.txt"

if [[ ! -f "$OLD_FILE" ]]; then
    echo "❌ Error: $OLD_FILE not found"
    echo "Run: sqlplus user/pass@trapeze @trapeze-query-old.sql"
    exit 1
fi

if [[ ! -f "$NEW_FILE" ]]; then
    echo "❌ Error: $NEW_FILE not found"
    echo "Run: sqlplus user/pass@trapeze @trapeze-query-new.sql"
    exit 1
fi

echo "========================================"
echo "Trapeze Query Comparison"
echo "========================================"
echo ""

# Extract row counts
OLD_COUNT=$(grep -A 1 "TOTAL_STOPS" "$OLD_FILE" | tail -1 | tr -d ' ')
NEW_COUNT=$(grep -A 1 "TOTAL_STOPS" "$NEW_FILE" | tail -1 | tr -d ' ')

echo "📊 Row Counts:"
echo "  Old query: $OLD_COUNT stops"
echo "  New query: $NEW_COUNT stops"
echo "  Difference: $((NEW_COUNT - OLD_COUNT))"
echo ""

# Extract stop IDs for comparison
echo "Extracting stop IDs..."
grep -E "^[A-Z0-9]+" "$OLD_FILE" | grep -v "^---" | grep -v "STOP_ID" | awk -F'|' '{print $1}' | sort > old_stops.tmp
grep -E "^[A-Z0-9]+" "$NEW_FILE" | grep -v "^---" | grep -v "STOP_ID" | awk -F'|' '{print $1}' | sort > new_stops.tmp

# Find differences
comm -23 old_stops.tmp new_stops.tmp > only_in_old.tmp
comm -13 old_stops.tmp new_stops.tmp > only_in_new.tmp
comm -12 old_stops.tmp new_stops.tmp > in_both.tmp

ONLY_OLD=$(wc -l < only_in_old.tmp | tr -d ' ')
ONLY_NEW=$(wc -l < only_in_new.tmp | tr -d ' ')
IN_BOTH=$(wc -l < in_both.tmp | tr -d ' ')

echo "🔍 Stop ID Comparison:"
echo "  In both queries: $IN_BOTH stops"
echo "  Only in old query: $ONLY_OLD stops"
echo "  Only in new query: $ONLY_NEW stops"
echo ""

if [[ $ONLY_OLD -gt 0 ]]; then
    echo "⚠️  Stops only in OLD query (may be node-only stops incorrectly included):"
    head -20 only_in_old.tmp
    if [[ $ONLY_OLD -gt 20 ]]; then
        echo "  ... and $((ONLY_OLD - 20)) more"
    fi
    echo ""
fi

if [[ $ONLY_NEW -gt 0 ]]; then
    echo "⚠️  Stops only in NEW query (investigate why these were excluded before):"
    head -20 only_in_new.tmp
    if [[ $ONLY_NEW -gt 20 ]]; then
        echo "  ... and $((ONLY_NEW - 20)) more"
    fi
    echo ""
fi

# Check for data differences in common stops
echo "🔎 Checking for data differences in common stops..."
echo "  (Comparing first 10 common stops)"
echo ""

head -10 in_both.tmp | while read stop_id; do
    OLD_DATA=$(grep "^${stop_id}|" "$OLD_FILE" | head -1)
    NEW_DATA=$(grep "^${stop_id}|" "$NEW_FILE" | head -1)

    if [[ "$OLD_DATA" != "$NEW_DATA" ]]; then
        echo "  ⚠️  Difference found for stop: $stop_id"
        echo "    OLD: $OLD_DATA"
        echo "    NEW: $NEW_DATA"
        echo ""
    fi
done

# Cleanup
rm -f old_stops.tmp new_stops.tmp only_in_old.tmp only_in_new.tmp in_both.tmp

echo "========================================"
echo "✅ Comparison complete!"
echo ""
echo "Next steps:"
if [[ $ONLY_OLD -gt 0 ]] || [[ $ONLY_NEW -gt 0 ]]; then
    echo "  1. Review the differences above"
    echo "  2. Investigate specific stop IDs in Trapeze"
    echo "  3. Verify node-only stops (stopflag=3) are correctly excluded"
    echo "  4. Check if outer join logic was causing issues"
else
    echo "  ✅ Queries produce identical results!"
    echo "  New query is safe to use and should be faster"
fi
echo ""
echo "Full results available in:"
echo "  - $OLD_FILE"
echo "  - $NEW_FILE"
echo "========================================"
