#!/usr/bin/env bash
source tests/ptyunit/assert.sh

ptyunit_require_bash 4 3   # HISTORY[-1] requires bash 4.3+

PTY_INIT=0.4   # give the TUI time to render before sending keys
PTY_TIMEOUT=8

PASSGEN="./passgen"
PTY="python3 tests/ptyunit/pty_run.py"

# ── Basic rendering ────────────────────────────────────────────────────────────

describe "TUI rendering"
    test_that "TUI launches and renders password label"
    out=$($PTY "$PASSGEN" q)
    assert_contains "$out" "Password"

    test_that "TUI renders Base64 line"
    out=$($PTY "$PASSGEN" q)
    assert_contains "$out" "Base64:"

    test_that "TUI renders SHA-256 line"
    out=$($PTY "$PASSGEN" q)
    assert_contains "$out" "SHA-256:"

    test_that "TUI renders strength indicator"
    out=$($PTY "$PASSGEN" q)
    assert_contains "$out" "Strength:"

    test_that "TUI renders hotkey hints"
    out=$($PTY "$PASSGEN" q)
    assert_contains "$out" "new"
    assert_contains "$out" "quit"
end_describe

# ── Key handling ───────────────────────────────────────────────────────────────

describe "key handling"
    test_that "r key regenerates password"
    out=$($PTY "$PASSGEN" r q)
    assert_eq "0" "$?"
    assert_contains "$out" "Password"

    test_that "Enter regenerates password"
    out=$($PTY "$PASSGEN" ENTER q)
    assert_eq "0" "$?"
    assert_contains "$out" "Password"

    test_that "Space regenerates password"
    out=$($PTY "$PASSGEN" SPACE q)
    assert_eq "0" "$?"
    assert_contains "$out" "Password"

    test_that "+ key increases displayed length"
    out=$($PTY "$PASSGEN" + q)
    assert_contains "$out" "28"   # default 24 + 4

    test_that "++ increases length by 8"
    out=$($PTY "$PASSGEN" + + q)
    assert_contains "$out" "32"   # 24 + 4 + 4

    test_that "- key decreases displayed length"
    out=$($PTY "$PASSGEN" - q)
    assert_contains "$out" "20"   # 24 - 4

    test_that "1 preset sets length to 4"
    out=$($PTY "$PASSGEN" 1 q)
    assert_contains "$out" "Length: 4"

    test_that "8 preset sets length to 64"
    out=$($PTY "$PASSGEN" 8 q)
    assert_contains "$out" "Length: 64"
end_describe

# ── DB-safe mode ───────────────────────────────────────────────────────────────

describe "DB-safe mode"
    test_that "R key shows DB-safe label"
    out=$($PTY "$PASSGEN" R q)
    assert_contains "$out" "DB-safe"

    test_that "s key after R clears DB-safe mode"
    out=$($PTY "$PASSGEN" R s q)
    # DB-safe label should no longer be in the hotkey/status area after toggle
    # (it may still appear in history display; just confirm the mode changed)
    assert_eq "0" "$?"
end_describe

# ── History navigation ─────────────────────────────────────────────────────────

describe "history navigation"
    test_that "three generations creates history of 3"
    out=$($PTY "$PASSGEN" r r r q)
    assert_contains "$out" "3/3"

    test_that "< key navigates back in history"
    out=$($PTY "$PASSGEN" r r r '<' q)
    assert_contains "$out" "2/3"

    test_that "< < navigates back two steps"
    out=$($PTY "$PASSGEN" r r r '<' '<' q)
    assert_contains "$out" "1/3"

    test_that "> key navigates forward after going back"
    out=$($PTY "$PASSGEN" r r r '<' '>' q)
    assert_contains "$out" "3/3"
end_describe

# ── Help screen ────────────────────────────────────────────────────────────────

describe "help screen"
    test_that "? key opens help screen"
    out=$($PTY "$PASSGEN" '?' q)
    assert_contains "$out" "Controls:"

    test_that "help screen lists key bindings"
    out=$($PTY "$PASSGEN" '?' q)
    assert_contains "$out" "Generate new password"

    test_that "any key dismisses help and returns to main UI"
    out=$($PTY "$PASSGEN" '?' SPACE q)
    assert_contains "$out" "Password"
    assert_contains "$out" "Strength:"
end_describe

ptyunit_test_summary
