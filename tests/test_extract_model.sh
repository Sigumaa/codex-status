#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"

source "$ROOT_DIR/src/codex_status_lib.sh"
source "$ROOT_DIR/tests/helpers/assert.sh"

tmp_dir="$(mktemp -d)"
trap 'rm -rf "$tmp_dir"' EXIT

log_file="$tmp_dir/out.log"
cat >"$log_file" <<'EOF'
some line
SSE event: {"type":"response.created","response":{"model":"gpt-5.3-codex"}}
SSE event: {"type":"response.completed"}
EOF

model="$(codex_status_extract_model_from_log "$log_file")"
assert_eq "gpt-5.3-codex" "$model" "response.created model should be extracted"

cat >"$log_file" <<'EOF'
SSE event: {"type":"response.in_progress"}
SSE event: {"type":"response.completed"}
EOF

model="$(codex_status_extract_model_from_log "$log_file")"
assert_eq "" "$model" "missing response.created should return empty"

cat >"$log_file" <<'EOF'
SSE event: not json
EOF

model="$(codex_status_extract_model_from_log "$log_file")"
assert_eq "" "$model" "malformed json should return empty"

echo "PASS: test_extract_model"
