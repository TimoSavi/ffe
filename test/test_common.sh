#!/bin/sh
# Common test environment and assertion helpers for ffe test suite

srcdir="${srcdir:-.}"
if [ -z "$FFE" ]; then
    if [ -n "$top_builddir" ] && [ -x "$top_builddir/src/ffe" ]; then
        FFE="$top_builddir/src/ffe"
    elif [ -x "./src/ffe" ]; then
        FFE="./src/ffe"
    elif [ -x "../src/ffe" ]; then
        FFE="../src/ffe"
    else
        FFE="ffe"
    fi
fi

TESTDIR="$srcdir/test"
RCFILE="$TESTDIR/fferc"

FFE_CMD=$(echo "$FFE" | awk '{print $1}')
if [ ! -x "$FFE_CMD" ] && ! command -v "$FFE_CMD" >/dev/null 2>&1; then
    echo "ERROR: ffe binary or runner not found at $FFE_CMD" >&2
    exit 99
fi

if [ ! -f "$RCFILE" ]; then
    echo "ERROR: Configuration file not found at $RCFILE" >&2
    exit 99
fi

pass_count=0
fail_count=0

assert_equals() {
    _expected="$1"
    _actual="$2"
    _desc="$3"
    if [ "$_expected" = "$_actual" ]; then
        echo "  [PASS] $_desc"
        pass_count=$((pass_count + 1))
    else
        echo "  [FAIL] $_desc"
        echo "         Expected: '$_expected'"
        echo "         Actual:   '$_actual'"
        fail_count=$((fail_count + 1))
    fi
}

assert_exit_code() {
    _expected="$1"
    _actual="$2"
    _desc="$3"
    if [ "$_expected" -eq "$_actual" ]; then
        echo "  [PASS] $_desc (exit code $_actual)"
        pass_count=$((pass_count + 1))
    else
        echo "  [FAIL] $_desc (expected $_expected, got $_actual)"
        fail_count=$((fail_count + 1))
    fi
}

report_results() {
    echo "  Summary: $((pass_count + fail_count)) tests, $pass_count passed, $fail_count failed"
    if [ "$fail_count" -gt 0 ]; then
        exit 1
    fi
    exit 0
}
