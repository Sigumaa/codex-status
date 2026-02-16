#!/usr/bin/env bash

set -euo pipefail

assert_eq() {
  local expected actual message
  expected="${1:-}"
  actual="${2:-}"
  message="${3:-assert_eq failed}"

  if [[ "$expected" != "$actual" ]]; then
    echo "FAIL: $message"
    echo "  expected: $expected"
    echo "  actual:   $actual"
    exit 1
  fi
}

assert_contains() {
  local needle haystack message
  needle="${1:-}"
  haystack="${2:-}"
  message="${3:-assert_contains failed}"

  if [[ "$haystack" != *"$needle"* ]]; then
    echo "FAIL: $message"
    echo "  needle: $needle"
    echo "  haystack: $haystack"
    exit 1
  fi
}
