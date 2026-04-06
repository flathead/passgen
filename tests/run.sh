#!/usr/bin/env bash
# Run the passgen test suite via ptyunit.
# Usage: bash tests/run.sh [ptyunit run.sh flags]
#   e.g. bash tests/run.sh --unit
#        bash tests/run.sh --filter cli
exec bash tests/ptyunit/run.sh "$@"
