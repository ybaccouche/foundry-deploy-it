# Dev/Test promotion runbook (client-facing)

## Demo objective

Show a realistic release flow across **two Foundry projects/environments**:

1. deploy candidate to **dev**
2. validate behavior and grounding with explicit version invocation
3. promote the same commit to **test**
4. activate and verify routed version
5. show rollback target and rollback path

Scenario used in this repo: **IT support policy assistant** grounded on internal KB content through Azure AI Search.

## Environment model

- `deploy-it-dev` azd environment -> Foundry dev project -> hosted agent `demo-agent-dev`
- `deploy-it-test` azd environment -> Foundry test project -> hosted agent `demo-agent-test`

Each environment must define:

- `FOUNDRY_PROJECT_ENDPOINT`
- `AZURE_AI_MODEL_DEPLOYMENT_NAME`
- `FOUNDRY_AGENT_NAME`
- `FOUNDRY_SCENARIO_NAME`
- `DEMO_RELEASE_MARKER`
- `FOUNDRY_SEARCH_CONNECTION_NAME`
- `FOUNDRY_SEARCH_INDEX_NAME`

## One-command flow

```bash
SOURCE_ENV=deploy-it-dev TARGET_ENV=deploy-it-test ./scripts/promote_dev_test.sh --deploy
```

The script:

- runs preflight in each environment
- captures the stable version before deploy
- deploys a candidate
- validates candidate with `--version <candidate>`
- pauses for manual activation in Foundry
- validates routed endpoint with fresh session + conversation
- records rollback target for each environment

## Demo prompts

Role/version:

```text
What is your role and release?
```

Grounding check:

```text
What is the escalation path for a locked account after two failed self-service resets?
```

Expected behavior:

- reply includes the configured release marker
- if AI Search is configured and the hosted agent can ground, the answer references source material
- if grounding is unavailable, the answer says so explicitly

## Rollback story to show live

1. Before each deploy, capture stable version from `azd ai agent show`.
2. After candidate activation, verify default endpoint behavior.
3. In Foundry portal, set the previous stable version active.
4. Re-run default endpoint invocation with fresh session + conversation.

Rollback changes routing only; no rebuild is required.

