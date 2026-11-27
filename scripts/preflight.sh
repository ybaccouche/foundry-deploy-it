#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"
AGENT_NAME="${FOUNDRY_AGENT_NAME:-demo-agent-dev}"

failures=0
ok() { printf '  [ok] %s\n' "$1"; }
warn() { printf '  [!!] %s\n' "$1"; failures=$((failures + 1)); }
note() { printf '  [--] %s\n' "$1"; }

printf 'Deploy It preflight\n'
for command_name in git python3 az azd; do
  if command -v "$command_name" >/dev/null 2>&1; then
    ok "$command_name is installed"
  else
    warn "$command_name is missing"
  fi
done

if [[ -f azure.yaml ]]; then ok "running from repository root"; else warn "azure.yaml not found"; fi

if command -v python3 >/dev/null 2>&1; then
  if python3 - <<'PY'
import sys
raise SystemExit(0 if sys.version_info >= (3, 13) else 1)
PY
  then
    ok "Python is 3.13+"
  else
    note "Python is below 3.13 (acceptable for MicroHack remote build; 3.13+ only needed for full local parity)"
  fi
  python3 scripts/validate_repo.py
fi

if command -v az >/dev/null 2>&1; then
  if az account show >/dev/null 2>&1; then ok "Azure CLI session is authenticated"; else warn "run: az login"; fi
fi

if command -v azd >/dev/null 2>&1; then
  if ENV_VALUES="$(azd env get-values 2>/tmp/deploy-it-env.err)"; then
    for required_name in FOUNDRY_PROJECT_ENDPOINT AZURE_AI_MODEL_DEPLOYMENT_NAME FOUNDRY_AGENT_NAME; do
      if printf '%s\n' "$ENV_VALUES" | grep -q "^${required_name}="; then
        ok "azd env has ${required_name}"
      else
        warn "azd env is missing ${required_name}"
      fi
    done
  else
    warn "azd env values are unavailable from this folder"
    sed -n '1,8p' /tmp/deploy-it-env.err || true
  fi

  if azd ai agent show "$AGENT_NAME" >/tmp/deploy-it-agent-show.txt 2>/tmp/deploy-it-agent-show.err; then
    ok "azd is bound to the hosted agent"
    sed -n '1,16p' /tmp/deploy-it-agent-show.txt
  else
    warn "azd cannot resolve the hosted agent from this folder"
    sed -n '1,8p' /tmp/deploy-it-agent-show.err || true
    printf '       Use the original working project folder, or bind this checkout to the existing Foundry project.\n'
  fi
fi

if (( failures > 0 )); then
  printf '\nPreflight found %d issue(s). Fix them before the live deploy path.\n' "$failures"
  exit 1
fi
printf '\nPreflight passed.\n'
