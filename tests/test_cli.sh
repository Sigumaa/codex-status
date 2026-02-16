#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"

source "$ROOT_DIR/tests/helpers/assert.sh"

tmp_dir="$(mktemp -d)"
trap 'rm -rf "$tmp_dir"' EXIT
mock_bin="$tmp_dir/bin"
mkdir -p "$mock_bin"

cat >"$mock_bin/codex" <<'EOF'
#!/usr/bin/env bash
set -euo pipefail

mode="${MOCK_CODEX_MODE:-ok}"

case "$mode" in
  ok)
    echo 'SSE event: {"type":"response.created","response":{"model":"gpt-5.3-codex"}}'
    ;;
  rerouted)
    echo 'SSE event: {"type":"response.created","response":{"model":"gpt-5.2-codex"}}'
    ;;
  unknown)
    echo 'SSE event: {"type":"response.completed"}'
    ;;
  *)
    echo 'unexpected mode' >&2
    exit 2
    ;;
esac
EOF

chmod +x "$mock_bin/codex"

chmod +x "$ROOT_DIR/bin/codex-status"

ok_output="$(
  PATH="$mock_bin:$PATH" MOCK_CODEX_MODE=ok "$ROOT_DIR/bin/codex-status" --timeout 3 --model gpt-5.3-codex
)"
assert_contains "status=OK" "$ok_output" "CLI should report OK"
assert_contains "actual=gpt-5.3-codex" "$ok_output" "CLI should print matching actual model"

rerouted_json="$(
  PATH="$mock_bin:$PATH" MOCK_CODEX_MODE=rerouted "$ROOT_DIR/bin/codex-status" --timeout 3 --model gpt-5.3-codex --json
)"
rerouted_status="$(jq -r '.status' <<<"$rerouted_json")"
rerouted_actual="$(jq -r '.actual' <<<"$rerouted_json")"
assert_eq "REROUTED" "$rerouted_status" "CLI JSON should report REROUTED"
assert_eq "gpt-5.2-codex" "$rerouted_actual" "CLI JSON should report actual model"

unknown_output="$(
  PATH="$mock_bin:$PATH" MOCK_CODEX_MODE=unknown "$ROOT_DIR/bin/codex-status" --timeout 3 --model gpt-5.3-codex
)"
assert_contains "status=UNKNOWN" "$unknown_output" "CLI should report UNKNOWN when model is missing"
assert_contains "actual=(no model)" "$unknown_output" "CLI should print (no model) fallback"

echo "PASS: test_cli"
