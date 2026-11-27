#!/usr/bin/env bash
set -euo pipefail

AGENT_NAME="${FOUNDRY_AGENT_NAME:-demo-agent-dev}"
SCENARIO_NAME="${FOUNDRY_SCENARIO_NAME:-IT support policy assistant}"
PROMPT="What is your role and release?"
SEARCH_PROMPT="What is the escalation path for a locked account after two failed self-service resets?"
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
MODE="${1:---smoke-only}"
cd "$ROOT"

version_from_show() {
  awk '$1 == "Version" {print $2; exit}'
}

printf '\n=== Deploy It rehearsal (%s) ===\n' "$MODE"
./scripts/preflight.sh

printf '\n[1/3] Verify the currently routed version with a fresh conversation\n'
azd ai agent invoke --new-session --new-conversation "$PROMPT"
printf '\nOptional grounding check for %s:\n' "$SCENARIO_NAME"
azd ai agent invoke --new-session --new-conversation "$SEARCH_PROMPT"

if [[ "$MODE" == "--smoke-only" ]]; then
  cat <<'TEXT'

Smoke test complete. For the safest rehearsal tonight, stop here.
Optional monitoring in a second terminal:
  azd ai agent monitor --follow

For the controlled candidate -> activate -> rollback exercise:
  ./scripts/rehearse.sh --deploy
TEXT
  exit 0
fi

if [[ "$MODE" != "--deploy" ]]; then
  printf 'Usage: %s [--smoke-only|--deploy]\n' "$0" >&2
  exit 2
fi

printf '\n[2/3] Capture the current version, then deploy the candidate\n'
SHOW_BEFORE="$(azd ai agent show "$AGENT_NAME")"
STABLE_VERSION="$(printf '%s\n' "$SHOW_BEFORE" | version_from_show)"
printf 'Current latest version before deploy: %s\n' "${STABLE_VERSION:-unknown}"
printf 'About to run azd deploy. This creates a new hosted-agent version.\n'
read -r -p 'Press Enter to deploy, or Ctrl+C to stop safely. '
azd deploy

SHOW_AFTER="$(azd ai agent show "$AGENT_NAME")"
printf '%s\n' "$SHOW_AFTER" | sed -n '1,18p'
CANDIDATE_VERSION="$(printf '%s\n' "$SHOW_AFTER" | version_from_show)"
if [[ -z "$CANDIDATE_VERSION" ]]; then
  read -r -p 'Enter the candidate version shown above: ' CANDIDATE_VERSION
fi
if [[ -n "$STABLE_VERSION" && "$CANDIDATE_VERSION" == "$STABLE_VERSION" ]]; then
  printf 'No new version was detected; stop and inspect the deploy output.\n' >&2
  exit 1
fi

printf '\nValidate candidate version %s directly (production routing is unchanged until activation).\n' "$CANDIDATE_VERSION"
azd ai agent invoke --version "$CANDIDATE_VERSION" --new-session --new-conversation "$PROMPT"
azd ai agent invoke --version "$CANDIDATE_VERSION" --new-session --new-conversation "$SEARCH_PROMPT"

printf '\n[3/3] Activate, verify, then roll back in Foundry\n'
cat <<TEXT
Open the Foundry agent page and set version ${CANDIDATE_VERSION} active.
Then return here. Always test with a new session AND a new conversation.
TEXT
read -r -p 'Press Enter after the candidate is active. '
azd ai agent invoke --new-session --new-conversation "$PROMPT"

cat <<TEXT
Rollback: set the previous stable version ${STABLE_VERSION:-<recorded-before-deploy>} active in Foundry.
TEXT
read -r -p 'Press Enter after rollback. '
azd ai agent invoke --new-session --new-conversation "$PROMPT"

printf '\nRehearsal complete. The previous stable version should be active again.\n'
printf 'Optional: azd ai agent monitor --follow\n'
