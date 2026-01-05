#!/bin/bash

# Test Trapeze Schema
# Quick script to query the actual Trapeze database schema
# This helps us understand what columns are available

set -e

# Load credentials
if [[ -f ~/trapeze-config.sh ]]; then
    source ~/trapeze-config.sh
fi

echo "========================================"
echo "Trapeze Schema Test"
echo "========================================"
echo ""

# Create a temporary SQL file
cat > /tmp/trapeze-schema-test.sql << 'EOF'
-- Test basic tables exist and show first few rows

-- 1. SIGNUPPERIODS (runboards)
SELECT 'SIGNUPPERIODS' as table_name, COUNT(*) as row_count FROM signupperiods;
SELECT * FROM signupperiods WHERE ROWNUM <= 3;

-- 2. MASTERLINE (routes)
SELECT 'MASTERLINE' as table_name, COUNT(*) as row_count FROM masterline WHERE ROWNUM <= 5;
DESCRIBE masterline;

-- 3. STOPS (check columns)
SELECT 'STOPS' as table_name, COUNT(*) as row_count FROM stops WHERE ROWNUM <= 5;
DESCRIBE stops;

-- 4. Show available columns in STOPS
SELECT column_name, data_type, data_length
FROM user_tab_columns
WHERE table_name = 'STOPS'
ORDER BY column_id;

EOF

echo "Running schema test queries..."
echo ""

# Run the test (adjust connection string as needed)
sqlplus -S ${TRAPEZE_USER}/${TRAPEZE_PASSWORD}@//ep02-scan.rtd-denver.com:1521/MMSP @/tmp/trapeze-schema-test.sql

rm /tmp/trapeze-schema-test.sql

echo ""
echo "========================================"
echo "Schema test complete!"
echo "========================================"
