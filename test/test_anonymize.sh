#!/bin/sh
# Test: Field anonymization (-A AnonAA, -A AnonAB, -A AnonAC)

. "${srcdir:-.}/test/test_common.sh"

FILE_FIXED="$TESTDIR/SD_001.DAT"
FILE_BIN="$TESTDIR/CF_001.DAT"

if [ ! -f "$FILE_FIXED" ] || [ ! -f "$FILE_BIN" ]; then
    echo "ERROR: Data files not found in $TESTDIR" >&2
    exit 99
fi

echo "Running test: Field anonymization"

# Test 1: MASK method on fixed-length structure (anonymize AnonAA on FieldAI)
orig_party=$("$FFE" -c "$RCFILE" -s StructAA -e "FieldAA=20" -f "FieldAI" "$FILE_FIXED" | grep "FieldAI=" | head -n 1 | sed 's/.*<//;s/>.*//')
anon_party=$("$FFE" -c "$RCFILE" -s StructAA -A AnonAA -e "FieldAA=20" -f "FieldAI" "$FILE_FIXED" | grep "FieldAI=" | head -n 1 | sed 's/.*<//;s/>.*//')

assert_equals "7275722777           " "$orig_party" "Original FieldAI value"
assert_equals "7275700000           " "$anon_party" "Anonymized FieldAI with MASK has '00000'"
assert_equals "${#orig_party}" "${#anon_party}" "Anonymized field length is preserved"

# Test 2: HASH method on binary structure (anonymize AnonAB on FieldAN)
orig_num=$("$FFE" -c "$RCFILE" -s StructAC -f "FieldAN" "$FILE_BIN" | grep "FieldAN=" | head -n 1 | sed 's/.*<//;s/>.*//')
anon_num1=$("$FFE" -c "$RCFILE" -s StructAC -A AnonAB -f "FieldAN" "$FILE_BIN" | grep "FieldAN=" | head -n 1 | sed 's/.*<//;s/>.*//')
anon_num2=$("$FFE" -c "$RCFILE" -s StructAC -A AnonAB -f "FieldAN" "$FILE_BIN" | grep "FieldAN=" | head -n 1 | sed 's/.*<//;s/>.*//')

assert_equals "123273602669" "$orig_num" "Original binary FieldAN value"
assert_equals "123644885878" "$anon_num1" "HASH anonymized FieldAN value"
assert_equals "$anon_num1" "$anon_num2" "HASH method is deterministic across runs"
assert_equals "${#orig_num}" "${#anon_num1}" "HASH anonymized field length is preserved"

# Verify prefix is preserved (start position was 4)
orig_prefix=$(echo "$orig_num" | cut -c 1-3)
anon_prefix=$(echo "$anon_num1" | cut -c 1-3)
assert_equals "$orig_prefix" "$anon_prefix" "Prefix (first 3 characters) preserved by HASH"

# Test 3: RANDOM method (anonymize AnonAC on FieldAN)
anon_rand=$("$FFE" -c "$RCFILE" -s StructAC -A AnonAC -f "FieldAN" "$FILE_BIN" | grep "FieldAN=" | head -n 1 | sed 's/.*<//;s/>.*//')
assert_equals "${#orig_num}" "${#anon_rand}" "RANDOM anonymized field length is preserved"

report_results
