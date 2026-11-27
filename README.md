# Foundry Deploy It Demo (client-facing)

This repository demonstrates a **safe release flow for hosted agents** across two Foundry environments (**dev** and **test**) with:

- versioned deployments (`azd deploy`)
- explicit candidate validation (`--version`)
- manual activation and rollback
- AI Search-grounded behavior checks

The scenario is intentionally simple and real-world: **IT support policy assistant** (password reset, MFA reset, VPN, escalation policy).

## What this repo is for

Use this repo to demo:

1. modify agent behavior (release marker + instructions)
2. deploy candidate to dev
3. validate exact candidate version
4. promote same code to test
5. activate routed version
6. demonstrate rollback to previous stable version
7. observe logs/monitoring

## Pre-provisioning (mandatory for client demos)

Full checklist: [`docs/PREREQUISITES_FOR_JORAN.md`](docs/PREREQUISITES_FOR_JORAN.md)

Minimum:

- two Foundry environments/projects: dev + test
- model deployment in both envs (same deployment name)
- hosted agent target per env
- AI Search service/index ingested and connected in Foundry
- RBAC + tracing permissions validated before the session

## Environment contract

Each azd environment must define:

- `FOUNDRY_PROJECT_ENDPOINT`
- `AZURE_AI_MODEL_DEPLOYMENT_NAME`
- `FOUNDRY_AGENT_NAME`
- `FOUNDRY_SCENARIO_NAME`
- `DEMO_RELEASE_MARKER`
- `FOUNDRY_SEARCH_CONNECTION_NAME`
- `FOUNDRY_SEARCH_INDEX_NAME`

See `src/demo_agent/.env.example` for shape.

## Local checks

```bash
make check
```

Equivalent:

```bash
python3 scripts/validate_repo.py
python3 -m unittest discover -s tests -v
bash -n scripts/preflight.sh scripts/rehearse.sh scripts/promote_dev_test.sh
```

## Single-environment rehearsal

```bash
./scripts/preflight.sh
./scripts/rehearse.sh --smoke-only
./scripts/rehearse.sh --deploy
```

`--deploy` walks through candidate deploy, version-specific validation, manual activation, and rollback verification.

## Dev/Test promotion rehearsal

```bash
SOURCE_ENV=deploy-it-dev TARGET_ENV=deploy-it-test ./scripts/promote_dev_test.sh --deploy
```

Detailed flow: [`docs/DEV_TEST_PROMOTION_RUNBOOK.md`](docs/DEV_TEST_PROMOTION_RUNBOOK.md)

## Repository structure

- `src/demo_agent/main.py` — Agent Framework hosted-agent entry point
- `azure.yaml` — Foundry project + hosted-agent deployment contract
- `scripts/preflight.sh` — environment and binding checks
- `scripts/rehearse.sh` — single-environment release/rollback demo
- `scripts/promote_dev_test.sh` — cross-environment promotion demo
- `docs/` — presenter runbooks, architecture scope, troubleshooting, prerequisites

## Important notes

- This repo intentionally keeps activation/rollback as **manual Foundry portal steps** so decision points are visible to the audience.
- Fresh validation must always use `--new-session --new-conversation` to avoid stale context.
- Do not commit populated `.env` or `.azure/`.

