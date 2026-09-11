#!/bin/sh
# Test: Verify all test data files can be processed without errors in strict mode

. "${srcdir:-.}/test/test_common.sh"

echo "Running test: Error-free processing of all data files"

run_and_verify() {
    file="$1"
    struct="$2"
    desc="$3"

    if [ ! -f "$file" ]; then
        echo "ERROR: Data file not found at $file" >&2
        exit 99
    fi

    # Run ffe in strict mode (without -l) capturing stdout and stderr separately
    stderr_file=$(mktemp)
    stdout_file=$(mktemp)

    "$FFE" -c "$RCFILE" -s "$struct" "$file" > "$stdout_file" 2> "$stderr_file"
    ret=$?

    assert_exit_code 0 $ret "$desc: exit code is 0"

    stderr_content=$(cat "$stderr_file")
    assert_equals "" "$stderr_content" "$desc: stderr is completely empty (no invalid input, warnings, or errors)"

    # Verify that file produced parsed output
    out_lines=$(wc -l < "$stdout_file")
    if [ "$out_lines" -gt 0 ]; then
        assert_equals "yes" "yes" "$desc: parsed output produced ($out_lines lines)"
    else
        assert_equals "yes" "no" "$desc: parsed output was empty"
    fi

    # Test processing with -p no (full scan without output generation)
    "$FFE" -c "$RCFILE" -s "$struct" -p no "$file" > "$stdout_file" 2> "$stderr_file"
    ret_no=$?
    stderr_no=$(cat "$stderr_file")
    assert_exit_code 0 $ret_no "$desc (-p no traversal): exit code is 0"
    assert_equals "" "$stderr_no" "$desc (-p no traversal): stderr is empty"

    rm -f "$stdout_file" "$stderr_file"
}

# 1. Fixed-length file (StructAA)
run_and_verify "$TESTDIR/SD_001.DAT" "StructAA" "SD_001.DAT (StructAA fixed)"

# 2. Separated CSV files (StructAB)
run_and_verify "$TESTDIR/RLO_001.TAS" "StructAB" "RLO_001.TAS (StructAB separated)"
run_and_verify "$TESTDIR/RLO_002.DAT" "StructAB" "RLO_002.DAT (StructAB separated)"

# 3. Binary files (StructAC) - specifically checks that trailing 0xFF padding is handled error-free
run_and_verify "$TESTDIR/CF_001.DAT" "StructAC" "CF_001.DAT (StructAC binary 32KB)"
run_and_verify "$TESTDIR/CF_002.DAT" "StructAC" "CF_002.DAT (StructAC binary 32KB)"

# 4. Multi-file processing without errors
stderr_multi=$(mktemp)
"$FFE" -c "$RCFILE" -s StructAC -p no "$TESTDIR/CF_001.DAT" "$TESTDIR/CF_002.DAT" 2> "$stderr_multi"
ret_multi=$?
assert_exit_code 0 $ret_multi "Multi-file binary processing (CF_001.DAT + CF_002.DAT): exit code is 0"
assert_equals "" "$(cat "$stderr_multi")" "Multi-file binary processing: stderr is empty"
rm -f "$stderr_multi"

stderr_multi_sep=$(mktemp)
"$FFE" -c "$RCFILE" -s StructAB -p no "$TESTDIR/RLO_001.TAS" "$TESTDIR/RLO_002.DAT" 2> "$stderr_multi_sep"
ret_multi_sep=$?
assert_exit_code 0 $ret_multi_sep "Multi-file separated processing (RLO_001.TAS + RLO_002.DAT): exit code is 0"
assert_equals "" "$(cat "$stderr_multi_sep")" "Multi-file separated processing: stderr is empty"
rm -f "$stderr_multi_sep"

report_results
