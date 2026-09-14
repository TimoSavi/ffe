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

# Relational operators (< and >)
cnt=$("$FFE" -c "$RCFILE" -s StructAA -e "FieldAA<20" -p raw "$DATAFILE" | wc -l)
assert_equals "1" "$cnt" "Numerical less than (FieldAA<20) yields 1 record"

cnt=$("$FFE" -c "$RCFILE" -s StructAA -e "FieldAA>20" -p raw "$DATAFILE" | wc -l)
assert_equals "1" "$cnt" "Numerical greater than (FieldAA>20) yields 1 record"

cnt=$("$FFE" -c "$RCFILE" -s StructAA -e "FieldAA<90" -p raw "$DATAFILE" | wc -l)
assert_equals "53" "$cnt" "Numerical less than boundary (FieldAA<90) yields 53 records"

cnt=$("$FFE" -c "$RCFILE" -s StructAA -e "FieldAA>10" -p raw "$DATAFILE" | wc -l)
assert_equals "53" "$cnt" "Numerical greater than boundary (FieldAA>10) yields 53 records"

cnt=$("$FFE" -c "$RCFILE" -s StructAA -e "FieldAA>2" -p raw "$DATAFILE" | wc -l)
assert_equals "54" "$cnt" "Numerical comparison correctly treats 10, 20, 90 as > 2 (all 54 records)"

cnt=$("$FFE" -c "$RCFILE" -s StructAA -a -e "FieldAA>10" -e "FieldAA<90" -p raw "$DATAFILE" | wc -l)
assert_equals "52" "$cnt" "Range comparison with -a (FieldAA>10 and FieldAA<90) yields 52 records"

cnt=$("$FFE" -c "$RCFILE" -s StructAA -e "FieldAB<C" -p raw "$DATAFILE" | wc -l)
assert_equals "43" "$cnt" "String comparison (FieldAB<C) yields 43 records"

cnt=$("$FFE" -c "$RCFILE" -s StructAA -e "FieldAB>C" -p raw "$DATAFILE" | wc -l)
assert_equals "11" "$cnt" "String comparison (FieldAB>C) yields 11 records"

# Validation aborts for comparison operators
"$FFE" -c "$RCFILE" -s StructAA -e "FieldAA<10" -e "FieldAA<20" "$DATAFILE" >/dev/null 2>&1
assert_equals "1" "$?" "Duplicate comparison operator on same field aborts with exit code 1"

"$FFE" -c "$RCFILE" -s StructAA -e "FieldAA<file:somefile.txt" "$DATAFILE" >/dev/null 2>&1
assert_equals "1" "$?" "Comparison operator with file: input aborts with exit code 1"

report_results
