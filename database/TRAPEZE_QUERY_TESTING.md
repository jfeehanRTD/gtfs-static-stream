# Trapeze Query Testing Guide

This directory contains scripts to test and compare the old vs. new Trapeze active stops query.

## The Problem

Claude Code doesn't work when VPN is connected, but Trapeze database requires VPN. This workflow allows you to:
1. Run queries while on VPN
2. Save results to files
3. Disconnect from VPN
4. Use Claude Code to analyze the comparison results

## Files

- `trapeze-query-old.sql` - Original query with old-style joins
- `trapeze-query-new.sql` - Improved query with modern JOIN syntax
- `compare-results.sh` - Bash script to compare results
- `TRAPEZE_QUERY_TESTING.md` - This file

## Workflow

### Step 1: Connect to VPN and Run Queries

```bash
# Connect to VPN first
# Then run both queries

# Run old query
sqlplus trapeze_user/password@trapeze @database/trapeze-query-old.sql

# Run new query
sqlplus trapeze_user/password@trapeze @database/trapeze-query-new.sql
```

This will create:
- `database/old_results.txt` - Output from original query
- `database/new_results.txt` - Output from improved query

### Step 2: Disconnect from VPN

Disconnect from VPN so Claude Code will work.

### Step 3: Compare Results

```bash
cd database
chmod +x compare-results.sh
./compare-results.sh
```

### Step 4: Share Results with Claude

After running the comparison, you can:
- Share the comparison output with Claude Code
- Ask Claude to analyze specific differences
- Get Claude's help investigating any discrepancies

## Expected Results

The new query **should** produce identical or very similar results to the old query, but:

### Potential Differences

1. **Node-only stops**: The new query uses `NOT EXISTS` instead of outer join for `stoppatternflags`. This should correctly exclude stops with `stopflag = 3`.

2. **Performance**: The new query should be faster due to:
   - Pre-filtering active patterns
   - Early application of route filters
   - Explicit join conditions

### If Results Match

If the comparison shows identical results:
- ✅ New query is validated
- ✅ Safe to use in production
- ✅ Better performance and readability

### If Results Differ

If there are differences, investigate:
1. Are the differences related to `stopflag = 3` (node-only stops)?
2. Are missing stops actually invalid?
3. Were extra stops incorrectly included before?

## Query Key Differences

### Old Query Issues
```sql
-- Problem 1: Old-style implicit joins
FROM signupperiods sup, stops s, linestop ls, ...

-- Problem 2: Oracle outer join syntax
AND a.patternid = c.patternid (+)
AND a.stopnum = c.stopnum (+)

-- Problem 3: All filtering in WHERE clause
-- Hard to understand which conditions filter vs join
```

### New Query Improvements
```sql
-- Fix 1: Explicit JOIN syntax
INNER JOIN signupperiods sup ON ...
LEFT JOIN station_stops station ON ...

-- Fix 2: Modern LEFT JOIN
LEFT JOIN station_stops station
    ON s.userlong10 = station.userlong10

-- Fix 3: NOT EXISTS for exclusion logic
WHERE NOT EXISTS (
    SELECT 1 FROM stoppatternflags spf
    WHERE spf.patternid = ps.patternid
        AND spf.stopnum = ps.stopnum
        AND spf.stopflag = 3
)
```

## Troubleshooting

### SQL*Plus Connection Issues
```bash
# If you get connection errors, check TNS names
tnsping trapeze

# Or use full connection string
sqlplus user/pass@//hostname:1521/service_name @trapeze-query-old.sql
```

### Missing Results Files
```bash
# Make sure spool files were created
ls -lh database/*.txt

# Check for SQL errors in output files
grep -i error database/old_results.txt
grep -i error database/new_results.txt
```

### Comparison Script Permission Denied
```bash
chmod +x database/compare-results.sh
```

## Next Steps After Testing

1. **If queries match**: Update Trapeze views/procedures to use new query
2. **If performance is better**: Document improvement metrics
3. **Add to TIES migration**: Consider using this pattern for other queries
4. **Update documentation**: Add query patterns to project standards

## Performance Testing (Optional)

To test query performance, add timing to the SQL scripts:

```sql
SET TIMING ON

-- Your query here

SET TIMING OFF
```

Then compare execution times:
- Old query: Check `old_results.txt` for timing
- New query: Check `new_results.txt` for timing

## Questions?

After running the comparison:
1. Disconnect from VPN
2. Share the comparison output with Claude Code
3. Ask specific questions about any differences or issues
