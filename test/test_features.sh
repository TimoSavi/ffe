#!/bin/sh
# Test: Additional core features (-r replace, -p print formats, stdin piping)

. "${srcdir:-.}/test/test_common.sh"

DATAFILE="$TESTDIR/SD_001.DAT"

if [ ! -f "$DATAFILE" ]; then
    echo "ERROR: Data file not found at $DATAFILE" >&2
    exit 99
fi

echo "Running test: Additional core features"

# Test stdin reading (pipe into ffe)
stdin_cnt=$(cat "$DATAFILE" | "$FFE" -c "$RCFILE" -s StructAA -p raw | wc -l)
assert_equals "54" "$stdin_cnt" "Reading from standard input processes 54 records"

# Test -p no (suppresses all output)
no_out=$("$FFE" -c "$RCFILE" -s StructAA -p no "$DATAFILE" 2>&1)
assert_equals "" "$no_out" "-p no suppresses all output"

# Test -r (replace field content)
replaced_val=$("$FFE" -c "$RCFILE" -s StructAA -e "FieldAA=10" -r "FieldAB=CUSTOM" -f "FieldAB" "$DATAFILE" | grep "FieldAB=" | head -n 1 | sed 's/.*<//;s/>.*//')
assert_equals "CUSTOM" "$replaced_val" "-r FieldAB=CUSTOM replaces FieldAB field in output"

# Test multiple input files
multi_cnt=$("$FFE" -c "$RCFILE" -s StructAA -p raw "$DATAFILE" "$DATAFILE" | wc -l)
assert_equals "108" "$multi_cnt" "Processing multiple input files yields 108 records"

report_results
