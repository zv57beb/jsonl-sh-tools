#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
failures=0

assert_eq() {
  local label="$1"
  local expected="$2"
  local actual="$3"
  if [ "$expected" != "$actual" ]; then
    printf 'FAIL %s: expected %s, got %s\n' "$label" "$expected" "$actual" >&2
    failures=$((failures + 1))
  else
    printf 'ok %s\n' "$label"
  fi
}

tmpdir="$(mktemp -d)"
trap 'rm -rf "$tmpdir"' EXIT
fixture="$tmpdir/webhooks.jsonl"
cat > "$fixture" <<'JSONL'
{"id":"evt_101","type":"invoice.paid","amount":4200}
{"id":"evt_102","type":"invoice.failed","amount":0}

{"id":"evt_103","type":"charge.succeeded","amount":1800}
{"id":"evt_104","type":"invoice.paid","amount":990}
JSONL

assert_eq "nonempty count" "4" "$("$ROOT/bin/jsonl-count" "$fixture")"
assert_eq "total count" "5" "$("$ROOT/bin/jsonl-count" -t "$fixture")"
assert_eq "key count" "4" "$("$ROOT/bin/jsonl-count" -k type "$fixture")"
assert_eq "head slice" "$(printf '%s\n' '{"id":"evt_102","type":"invoice.failed","amount":0}' '{"id":"evt_103","type":"charge.succeeded","amount":1800}')" "$("$ROOT/bin/jsonl-head" -s 1 -n 2 "$fixture")"

shopt -s nullglob
for test_file in "$ROOT"/tests/test_*.sh; do
  # shellcheck disable=SC1090
  source "$test_file"
done

if [ "$failures" -ne 0 ]; then
  exit 1
fi
printf 'all tests passed\n'
