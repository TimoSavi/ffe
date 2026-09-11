#!/bin/sh
# Test: Fixed-length record parsing (structure StructAA)

. "${srcdir:-.}/test/test_common.sh"

DATAFILE="$TESTDIR/SD_001.DAT"

if [ ! -f "$DATAFILE" ]; then
    echo "ERROR: Data file not found at $DATAFILE" >&2
    exit 99
fi

echo "Running test: Fixed-length parsing (structure StructAA)"

# Test raw parsing record count
total_records=$("$FFE" -c "$RCFILE" -s StructAA -p raw "$DATAFILE" | wc -l)
assert_equals "54" "$total_records" "StructAA total records parsed is 54"

# Test record RecordAA (id 1 10, FieldAA=10)
header_count=$("$FFE" -c "$RCFILE" -s StructAA -e "FieldAA=10" -p raw "$DATAFILE" | wc -l)
assert_equals "1" "$header_count" "StructAA RecordAA count is 1"

# Test record RecordAB (id 1 20, FieldAA=20)
detail_count=$("$FFE" -c "$RCFILE" -s StructAA -e "FieldAA=20" -p raw "$DATAFILE" | wc -l)
assert_equals "52" "$detail_count" "StructAA RecordAB count is 52"

# Test record RecordAC (id 1 90, FieldAA=90)
trailer_count=$("$FFE" -c "$RCFILE" -s StructAA -e "FieldAA=90" -p raw "$DATAFILE" | wc -l)
assert_equals "1" "$trailer_count" "StructAA RecordAC count is 1"

# Test specific field extraction from RecordAA
val_ab=$("$FFE" -c "$RCFILE" -s StructAA -e "FieldAA=10" -f "FieldAB" "$DATAFILE" | grep "FieldAB=" | head -n 1 | sed 's/.*<//;s/>.*//')
assert_equals "FINRL" "$val_ab" "RecordAA FieldAB value is FINRL"

val_ac=$("$FFE" -c "$RCFILE" -s StructAA -e "FieldAA=10" -f "FieldAC" "$DATAFILE" | grep "FieldAC=" | head -n 1 | sed 's/.*<//;s/>.*//')
assert_equals "FINRL" "$val_ac" "RecordAA FieldAC value is FINRL"

# Test scrambled field on RecordAB
scrambled_id=$("$FFE" -c "$RCFILE" -s StructAA -e "FieldAA=20" -f "FieldAD" "$DATAFILE" | grep "FieldAD=" | head -n 1 | sed 's/.*<//;s/>.*//')
assert_equals "988727477771769" "$scrambled_id" "RecordAB FieldAD has scrambled value 988727477771769"

report_results
