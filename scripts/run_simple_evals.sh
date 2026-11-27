#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

EVAL_FILE="${EVAL_FILE:-evals/simple_evals.tsv}"
PROMPT_FLAG="${PROMPT_FLAG:---new-session --new-conversation}"
VERSION_FLAG=""
if [[ -n "${EVAL_VERSION:-}" ]]; then
  VERSION_FLAG="--version ${EVAL_VERSION}"
fi

if [[ ! -f "$EVAL_FILE" ]]; then
  printf 'Eval file not found: %s\n' "$EVAL_FILE" >&2
  exit 1
fi

total=0
passed=0
failed=0

printf '=== Running simple evals (%s) ===\n' "$EVAL_FILE"
if [[ -n "$VERSION_FLAG" ]]; then
  printf 'Version override: %s\n' "${EVAL_VERSION}"
else
  printf 'Version override: none (routed endpoint)\n'
fi

while IFS= read -r line || [[ -n "$line" ]]; do
  [[ -z "$line" || "${line:0:1}" == "#" ]] && continue

  id="${line%%|*}"
  rest="${line#*|}"
  prompt="${rest%%|*}"
  required_regex="${rest#*|}"

  total=$((total + 1))
  printf '\n[%s] %s\n' "$id" "$prompt"

  if ! output="$(azd ai agent invoke $VERSION_FLAG $PROMPT_FLAG "$prompt" 2>&1)"; then
    failed=$((failed + 1))
    printf '  FAIL: invoke command failed\n'
    printf '%s\n' "$output" | sed -n '1,12p'
    continue
  fi

  if printf '%s\n' "$output" | grep -Eiq "$required_regex"; then
    passed=$((passed + 1))
    printf '  PASS: matched /%s/\n' "$required_regex"
  else
    failed=$((failed + 1))
    printf '  FAIL: expected regex not found /%s/\n' "$required_regex"
    printf '%s\n' "$output" | sed -n '1,20p'
  fi
done <"$EVAL_FILE"

printf '\n=== Simple eval summary ===\n'
printf 'Total:  %d\n' "$total"
printf 'Passed: %d\n' "$passed"
printf 'Failed: %d\n' "$failed"

if ((failed > 0)); then
  exit 1
fi

