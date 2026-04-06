#!/usr/bin/env bash
source tests/ptyunit/assert.sh

PASSGEN="./passgen"

# ── Password output ────────────────────────────────────────────────────────────

describe "password output"
    test_that "quiet mode outputs exactly one line"
    run "$PASSGEN" -q
    assert_eq "0" "$status"
    assert_eq "1" "$(echo "$output" | wc -l | tr -d ' ')"

    test_that "generated password matches requested length"
    run "$PASSGEN" -l 32 -q
    assert_eq "0" "$status"
    assert_eq "32" "${#output}"

    test_that "default length is 24"
    run "$PASSGEN" -q
    assert_eq "24" "${#output}"

    test_that "minimum length (4) is respected"
    run "$PASSGEN" -l 4 -q
    assert_eq "0" "$status"
    assert_eq "4" "${#output}"

    test_that "maximum length (128) is respected"
    run "$PASSGEN" -l 128 -q
    assert_eq "0" "$status"
    assert_eq "128" "${#output}"

    test_that "-n flag suppresses trailing newline"
    result=$(./passgen -q -n | wc -c | tr -d ' ')
    assert_eq "24" "$result"
end_describe

# ── Character sets ─────────────────────────────────────────────────────────────

describe "character sets"
    test_that "default password contains mixed character classes"
    run "$PASSGEN" -l 32 -q
    assert_match '[a-z]' "$output"
    assert_match '[A-Z]' "$output"
    assert_match '[0-9]' "$output"

    test_that "simple mode produces alphanumeric-only output"
    run "$PASSGEN" -s -l 32 -q
    assert_eq "0" "$status"
    assert_false echo "$output" | grep -q '[^A-Za-z0-9]'

    test_that "DB-safe password contains only DB-safe special chars"
    run "$PASSGEN" -d -l 32 -q
    assert_eq "0" "$status"
    assert_false echo "$output" | grep -q '[^A-Za-z0-9_.\-]'

    test_that "DB-safe password never starts with - or ."
    for i in 1 2 3 4 5; do
        run "$PASSGEN" -d -l 24 -q
        first="${output:0:1}"
        assert_not_eq "-" "$first" "password should not start with -"
        assert_not_eq "." "$first" "password should not start with ."
    done

    test_that "password never starts with - or . in default mode"
    for i in 1 2 3 4 5; do
        run "$PASSGEN" -l 24 -q
        first="${output:0:1}"
        assert_not_eq "-" "$first"
        assert_not_eq "." "$first"
    done
end_describe

# ── Flag conflict: -d vs -s ────────────────────────────────────────────────────
# Bug: flag ordering determines winner. -d should always win over -s since
# DB-safe implies a specific charset requirement.

describe "flag conflicts"
    test_that "-d -s: DB-safe flag wins, password contains DB-safe special chars"
    run "$PASSGEN" -d -s -l 32 -q
    assert_eq "0" "$status"
    assert_match '[_.\-]' "$output"

    test_that "-s -d: DB-safe flag wins regardless of order"
    run "$PASSGEN" -s -d -l 32 -q
    assert_eq "0" "$status"
    assert_match '[_.\-]' "$output"
end_describe

# ── Error handling ─────────────────────────────────────────────────────────────

describe "error handling"
    test_that "-l without a value exits non-zero"
    run "$PASSGEN" -l
    assert_not_eq "0" "$status"

    test_that "length below minimum exits non-zero"
    run "$PASSGEN" -l 3 -q
    assert_not_eq "0" "$status"

    test_that "length above maximum exits non-zero"
    run "$PASSGEN" -l 129 -q
    assert_not_eq "0" "$status"

    test_that "unknown flag exits non-zero"
    run "$PASSGEN" --bogus
    assert_not_eq "0" "$status"
end_describe

# ── Non-quiet output structure ─────────────────────────────────────────────────

describe "verbose output"
    test_that "non-quiet output includes Password label"
    run "$PASSGEN" -l 16
    assert_eq "0" "$status"
    assert_contains "$output" "Password"

    test_that "non-quiet output includes Base64 line"
    run "$PASSGEN" -l 16
    assert_contains "$output" "Base64:"

    test_that "non-quiet output includes SHA-256 line"
    run "$PASSGEN" -l 16
    assert_contains "$output" "SHA-256:"

    test_that "DB-safe non-quiet output includes DB-safe label"
    run "$PASSGEN" -d -l 16
    assert_contains "$output" "DB-safe"
end_describe

ptyunit_test_summary
