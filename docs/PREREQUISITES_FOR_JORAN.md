# Pre-provisioning checklist (client-facing, no AI Search dependency)

This session is client-facing and must run predictably. Pre-provision everything below so the live demo focuses on release decisions, not setup/debug.

## 1) Azure platform pre-provisioning (mandatory)

1. Two separate Foundry projects or fully isolated project scopes:
   - one for **dev**
   - one for **test**
2. One chat model deployment per environment with the same deployment name (for example `gpt-5.4-mini`).
3. One hosted agent per environment (`demo-agent-dev`, `demo-agent-test`) or equivalent isolated naming.
4. Application Insights / tracing connected to both projects.
5. RBAC already assigned:
   - presenter account can deploy/update agent versions in both environments
   - presenter account can read traces in both environments
6. Outbound/network access validated for:
   - Foundry endpoints
   - GitHub and Python package retrieval

## 2) Attendee machine / demo machine pre-provisioning

1. Azure CLI (`az`) and Azure Developer CLI (`azd`) compatible with current Foundry extension
3. Authenticated before session start:
   - `az login`
   - `azd auth login`
4. Browser access to Foundry portal
5. This repository pre-cloned
6. Optional: Python 3.13+ for full local-tooling parity (not required for MicroHack remote build participant flow)

## 3) Environment contract to distribute

Each azd environment must contain these values:

- `FOUNDRY_PROJECT_ENDPOINT`
- `AZURE_AI_MODEL_DEPLOYMENT_NAME`
- `FOUNDRY_AGENT_NAME`
- `FOUNDRY_SCENARIO_NAME`
- `DEMO_RELEASE_MARKER`

## 4) Things to validate before going live

1. `./scripts/preflight.sh` passes for dev and test.
2. `azd ai agent invoke --new-session --new-conversation "What is your role and release?"` returns expected marker in both environments.
3. Rollback target version is documented for each environment before any live deploy.
