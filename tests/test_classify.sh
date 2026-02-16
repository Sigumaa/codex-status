#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"

source "$ROOT_DIR/src/codex_status_lib.sh"
source "$ROOT_DIR/tests/helpers/assert.sh"

status="$(codex_status_classify "gpt-5.3-codex" "gpt-5.3-codex")"
assert_eq "OK" "$status" "same model should be OK"

status="$(codex_status_classify "gpt-5.3-codex" "gpt-5.2-codex")"
assert_eq "REROUTED" "$status" "different model should be REROUTED"

status="$(codex_status_classify "gpt-5.3-codex" "")"
assert_eq "UNKNOWN" "$status" "empty model should be UNKNOWN"

status="$(codex_status_classify "gpt-5.3-codex" "null")"
assert_eq "UNKNOWN" "$status" "null model should be UNKNOWN"

echo "PASS: test_classify"
