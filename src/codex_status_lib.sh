#!/usr/bin/env bash

set -euo pipefail

codex_status_extract_model_from_log() {
  local log_file
  log_file="${1:-}"
  local line payload model

  if [[ -z "$log_file" || ! -f "$log_file" ]]; then
    return 0
  fi

  while IFS= read -r line; do
    if [[ "$line" != *"SSE event: "* ]]; then
      continue
    fi

    payload="${line#*SSE event: }"
    model="$(
      jq -r 'try (select(.type=="response.created") | .response.model) catch empty' <<<"$payload" 2>/dev/null || true
    )"

    if [[ -n "$model" && "$model" != "null" ]]; then
      echo "$model"
      return 0
    fi
  done <"$log_file"
}

codex_status_classify() {
  local requested_model actual_model
  requested_model="${1:-}"
  actual_model="${2:-}"

  if [[ -z "$actual_model" || "$actual_model" == "null" ]]; then
    echo "UNKNOWN"
    return 0
  fi

  if [[ "$actual_model" == "$requested_model" ]]; then
    echo "OK"
    return 0
  fi

  echo "REROUTED"
}

codex_status_now() {
  date '+%Y-%m-%d %H:%M:%S'
}

codex_status_print_plain() {
  local requested_model actual_model status updated_at
  requested_model="${1:-}"
  actual_model="${2:-}"
  status="${3:-UNKNOWN}"
  updated_at="${4:-$(codex_status_now)}"

  if [[ -z "$actual_model" || "$actual_model" == "null" ]]; then
    actual_model="(no model)"
  fi

  echo "status=$status requested=$requested_model actual=$actual_model updated=$updated_at"
}
