#!/bin/sh
# Test: Binary record parsing (structure StructAC)

. "${srcdir:-.}/test/test_common.sh"

FILE1="$TESTDIR/CF_001.DAT"
FILE2="$TESTDIR/CF_002.DAT"

if [ ! -f "$FILE1" ] || [ ! -f "$FILE2" ]; then
    echo "ERROR: Data files not found in $TESTDIR" >&2
    exit 99
fi

echo "Running test: Binary parsing (structure StructAC)"

# Test total records in CF_001.DAT (18 records)
rec_count1=$("$FFE" -c "$RCFILE" -s StructAC "$FILE1" | grep -c "^ StructAC")
assert_equals "18" "$rec_count1" "CF_001.DAT parsed exactly 18 binary records"

# Test total records in CF_002.DAT (29 records)
rec_count2=$("$FFE" -c "$RCFILE" -s StructAC "$FILE2" | grep -c "^ StructAC")
assert_equals "29" "$rec_count2" "CF_002.DAT parsed exactly 29 binary records"

# Test field extraction on RecordAF from CF_001.DAT
fmt_ver=$("$FFE" -c "$RCFILE" -s StructAC -f "FieldAK" "$FILE1" | grep "FieldAK=" | head -n 1 | sed 's/.*<//;s/>.*//')
assert_equals "MR" "$fmt_ver" "RecordAF FieldAK is MR"

exch_id=$("$FFE" -c "$RCFILE" -s StructAC -f "FieldAF" "$FILE1" | grep "FieldAF=" | head -n 1 | sed 's/.*<//;s/>.*//')
assert_equals "1232736094" "$exch_id" "RecordAF FieldAF is scrambled 1232736094"

# Test BCD field extraction on RecordAL
call_num=$("$FFE" -c "$RCFILE" -s StructAC -f "FieldAN" "$FILE1" | grep "FieldAN=" | head -n 1 | sed 's/.*<//;s/>.*//')
assert_equals "123273602669" "$call_num" "RecordAL FieldAN decoded as scrambled 123273602669"

report_results
