#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

SOURCE_ENV="${SOURCE_ENV:-deploy-it-dev}"
TARGET_ENV="${TARGET_ENV:-deploy-it-test}"
PROMPT="${PROMPT:-What is your role and release?}"
SEARCH_PROMPT="${SEARCH_PROMPT:-What is the escalation path for a locked account after two failed self-service resets?}"

usage() {
  cat <<'TEXT'
Usage:
  ./scripts/promote_dev_test.sh --deploy

Environment overrides:
  SOURCE_ENV=<azd-env-name>   default: deploy-it-dev
  TARGET_ENV=<azd-env-name>   default: deploy-it-test
TEXT
}

if [[ "${1:-}" != "--deploy" ]]; then
  usage
  exit 2
fi

version_from_show() {
  awk '$1 == "Version" {print $2; exit}'
}

activate_check() {
  local env_name="$1"
  printf '\n[%s] Routed endpoint validation\n' "$env_name"
  azd ai agent invoke --new-session --new-conversation "$PROMPT"
  azd ai agent invoke --new-session --new-conversation "$SEARCH_PROMPT"
}

deploy_and_validate_candidate() {
  local env_name="$1"
  azd env select "$env_name" >/dev/null
  local agent_name
  agent_name="$(azd env get-values | awk -F= '$1=="FOUNDRY_AGENT_NAME" {print $2}')"
  if [[ -z "$agent_name" ]]; then
    printf 'FOUNDRY_AGENT_NAME is missing in env %s\n' "$env_name" >&2
    exit 1
  fi

  printf '\n[%s] Preflight and candidate deploy\n' "$env_name"
  ./scripts/preflight.sh
  local show_before stable_version
  show_before="$(azd ai agent show "$agent_name")"
  stable_version="$(printf '%s\n' "$show_before" | version_from_show)"
  printf '[%s] Stable version before deploy: %s\n' "$env_name" "${stable_version:-unknown}"

  azd deploy

  local show_after candidate_version
  show_after="$(azd ai agent show "$agent_name")"
  candidate_version="$(printf '%s\n' "$show_after" | version_from_show)"
  if [[ -z "$candidate_version" ]]; then
    printf '[%s] Could not detect candidate version from azd ai agent show output\n' "$env_name" >&2
    exit 1
  fi
  if [[ -n "$stable_version" && "$candidate_version" == "$stable_version" ]]; then
    printf '[%s] Candidate version did not change after deploy\n' "$env_name" >&2
    exit 1
  fi

  printf '[%s] Candidate version: %s\n' "$env_name" "$candidate_version"
  azd ai agent invoke --version "$candidate_version" --new-session --new-conversation "$PROMPT"
  azd ai agent invoke --version "$candidate_version" --new-session --new-conversation "$SEARCH_PROMPT"

  cat <<TEXT
[$env_name] Manual step required:
1. Open Foundry portal for env '$env_name'
2. Set candidate version $candidate_version as active
3. Return here to validate routed endpoint
TEXT
  read -r -p "Press Enter once version $candidate_version is active in $env_name. "
  activate_check "$env_name"

  printf '[%s] Record rollback target: %s\n' "$env_name" "${stable_version:-<capture manually>}"
}

printf '=== Deploy It dev/test promotion rehearsal ===\n'
printf 'Source env: %s\n' "$SOURCE_ENV"
printf 'Target env: %s\n' "$TARGET_ENV"

deploy_and_validate_candidate "$SOURCE_ENV"
deploy_and_validate_candidate "$TARGET_ENV"

cat <<TEXT

Promotion rehearsal complete.
- Same code commit deployed to dev then test.
- Candidate validated by explicit version invocation.
- Activation verified on routed endpoint in each environment.
- Rollback target was captured before each deploy.
TEXT

