#!/bin/sh
# Test: Configuration parsing and structure information (-I)

. "${srcdir:-.}/test/test_common.sh"

echo "Running test: fferc configuration parsing and structure info"

output=$("$FFE" -c "$RCFILE" -I 2>&1)
ret=$?
assert_exit_code 0 $ret "ffe -c fferc -I returns success"

struct_count=$(echo "$output" | grep -c "^Structure ")
assert_equals "3" "$struct_count" "Structure count in stripped fferc is exactly 3"

for name in StructAA StructAB StructAC; do
    echo "$output" | grep -q "^Structure $name "
    assert_exit_code 0 $? "Structure $name is defined in fferc"
done

# Verify anonymized field naming (FieldAA, FieldAB, etc.)
echo "$output" | grep -q "Field FieldAA"
assert_exit_code 0 $? "Field names are anonymized as FieldAA/FieldAB"

report_results
