#!/bin/sh
# Test: Separated record parsing (structure StructAB)

. "${srcdir:-.}/test/test_common.sh"

FILE1="$TESTDIR/RLO_001.TAS"
FILE2="$TESTDIR/RLO_002.DAT"

if [ ! -f "$FILE1" ] || [ ! -f "$FILE2" ]; then
    echo "ERROR: Data files not found in $TESTDIR" >&2
    exit 99
fi

echo "Running test: Separated parsing (structure StructAB)"

# Test raw parsing record count on FILE1
rec_cnt1=$("$FFE" -c "$RCFILE" -s StructAB -p raw "$FILE1" | wc -l)
assert_equals "100" "$rec_cnt1" "StructAB parsed 100 records in RLO_001.TAS"

# Test raw parsing record count on FILE2
rec_cnt2=$("$FFE" -c "$RCFILE" -s StructAB -p raw "$FILE2" | wc -l)
assert_equals "1703" "$rec_cnt2" "StructAB parsed 1703 records in RLO_002.DAT"

# Test field extraction on first record of FILE1
first_field_aa=$("$FFE" -c "$RCFILE" -s StructAB -f "FieldAA" "$FILE1" | grep "FieldAA=" | head -n 1 | sed 's/.*<//;s/>.*//')
assert_equals "1" "$first_field_aa" "First record FieldAA is 1"

first_field_ae=$("$FFE" -c "$RCFILE" -s StructAB -f "FieldAE" "$FILE1" | grep "FieldAE=" | head -n 1 | sed 's/.*<//;s/>.*//')
assert_equals "5340773326" "$first_field_ae" "First record FieldAE is 5340773326"

# Test expression filter on FILE1
rec1_count=$("$FFE" -c "$RCFILE" -s StructAB -e "FieldAA=1" -p raw "$FILE1" | wc -l)
if [ "$rec1_count" -gt 0 ]; then
    assert_equals "yes" "yes" "Expression FieldAA=1 matched records (found $rec1_count)"
else
    assert_equals ">0" "$rec1_count" "Expression FieldAA=1 matched records"
fi

report_results
