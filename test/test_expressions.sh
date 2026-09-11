#!/bin/sh
# Test: Expression evaluation, regexes, and matching options (-e, -v, -a, -X)

. "${srcdir:-.}/test/test_common.sh"

DATAFILE="$TESTDIR/SD_001.DAT"

if [ ! -f "$DATAFILE" ]; then
    echo "ERROR: Data file not found at $DATAFILE" >&2
    exit 99
fi

echo "Running test: Expressions and matching options"

# Equality (=)
cnt=$("$FFE" -c "$RCFILE" -s StructAA -e "FieldAA=20" -p raw "$DATAFILE" | wc -l)
assert_equals "52" "$cnt" "Equality (FieldAA=20) yields 52 records"

# Prefix (^)
cnt=$("$FFE" -c "$RCFILE" -s StructAA -e "FieldAA^2" -p raw "$DATAFILE" | wc -l)
assert_equals "52" "$cnt" "Prefix (FieldAA^2) yields 52 records"

cnt=$("$FFE" -c "$RCFILE" -s StructAA -e "FieldAA^1" -p raw "$DATAFILE" | wc -l)
assert_equals "1" "$cnt" "Prefix (FieldAA^1) yields 1 record"

# Contains (~)
cnt=$("$FFE" -c "$RCFILE" -s StructAA -e "FieldAB~RL" -p raw "$DATAFILE" | wc -l)
assert_equals "2" "$cnt" "Contains (FieldAB~RL) matches RecordAA and RecordAC (2 records)"

# Invert match (-v)
cnt=$("$FFE" -c "$RCFILE" -s StructAA -e "FieldAA=20" -v -p raw "$DATAFILE" | wc -l)
assert_equals "2" "$cnt" "Invert match (-v) with FieldAA=20 yields 2 records (10 and 90)"

# Regex match (?)
cnt=$("$FFE" -c "$RCFILE" -s StructAA -e "FieldAA?^[19]0" -p raw "$DATAFILE" | wc -l)
assert_equals "2" "$cnt" "Regex match (FieldAA?^[19]0) yields 2 records"

# Logical AND (-a)
cnt=$("$FFE" -c "$RCFILE" -s StructAA -a -e "FieldAA=20" -e "FieldAC=5" -p raw "$DATAFILE" | wc -l)
assert_equals "29" "$cnt" "Logical AND (-a) with FieldAA=20 and FieldAC=5 yields 29 records"

cnt=$("$FFE" -c "$RCFILE" -s StructAA -a -e "FieldAA=20" -e "FieldAC=999" -p raw "$DATAFILE" | wc -l)
assert_equals "0" "$cnt" "Logical AND (-a) with non-matching condition yields 0 records"

# Case-insensitive matching (-X)
cnt_exact=$("$FFE" -c "$RCFILE" -s StructAA -e "FieldAB=finrl" -p raw "$DATAFILE" | wc -l)
assert_equals "0" "$cnt_exact" "Case-sensitive FieldAB=finrl matches 0 records"

cnt_casecmp=$("$FFE" -c "$RCFILE" -s StructAA -X -e "FieldAB=finrl" -p raw "$DATAFILE" | wc -l)
assert_equals "2" "$cnt_casecmp" "Case-insensitive (-X) FieldAB=finrl matches 2 records"

report_results
