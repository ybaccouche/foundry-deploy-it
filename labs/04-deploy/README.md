# Lab 04: Deploy it

## Prerequisites

- An organizer-provided participant environment with access to the assigned Foundry **dev** and **test** projects.
- A workstation with `az`, `azd`, a browser, and network access to Azure + Foundry.
- Python is optional for participant flow in MicroHack (remote build path). Use Python 3.13+ only if you want full local tooling parity.
- Completed sign-in before the lab:
  - `az login`
  - `azd auth login`
- This repository cloned locally.
- The participant azd environments already configured with:
  - `FOUNDRY_PROJECT_ENDPOINT`
  - `AZURE_AI_MODEL_DEPLOYMENT_NAME`
  - `FOUNDRY_AGENT_NAME`
  - `FOUNDRY_SCENARIO_NAME`
  - `DEMO_RELEASE_MARKER`

No previous bootcamp lab output is required.

## Follow-along (40-45 minutes)

### 1. Confirm local baseline (5 minutes)

Run from the repository root:

```bash
make check
```

This verifies repository structure, tests, and script syntax before touching cloud resources.

### 2. Validate current deployed baseline (7 minutes)

Select your dev environment and run:

```bash
azd env select deploy-it-dev
./scripts/preflight.sh
azd ai agent invoke --new-session --new-conversation "What is your role and release?"
```

Record the returned role/release text and the currently active version shown by:

```bash
azd ai agent show "$FOUNDRY_AGENT_NAME"
```

### 3. Deploy and validate candidate in dev (10 minutes)

Run:

```bash
./scripts/rehearse.sh --deploy
```

The script will:
- capture the previous stable version
- run `azd deploy`
- validate candidate behavior via `--version <candidate>`
- pause for manual activation
- verify routed behavior
- pause for rollback
- verify rollback

Before activation, run simple evals on the candidate:

```bash
EVAL_VERSION=<candidate-version> ./scripts/run_simple_evals.sh
```

### 4. Promote the same flow to test (10-12 minutes)

Run:

```bash
SOURCE_ENV=deploy-it-dev TARGET_ENV=deploy-it-test ./scripts/promote_dev_test.sh --deploy
```

Repeat the same controls in test: candidate validation, manual activation, routed verification, rollback target capture.

Run routed evals after activation:

```bash
./scripts/run_simple_evals.sh
```

### 5. Monitoring and closeout (5-8 minutes)

In a second terminal for either environment:

```bash
azd ai agent monitor --follow
```

Trigger one fresh invocation and confirm logs correlate with the request.

## Checkpoints

- `make check` passes locally.
- Preflight succeeds for both dev and test environments.
- Candidate version is validated via explicit `--version`.
- Candidate evals pass before activation.
- Routed endpoint behavior changes only after manual activation.
- Rollback restores previous routed behavior without redeploying old code.
- Routed evals pass after activation (or rollback is executed).
- At least one monitored invocation appears in live logs.

## Troubleshooting

- **`no project exists; is there an azure.yaml?`**  
  Run commands from the repository root.

- **`azd ai agent show` cannot find the agent**  
  Ensure the selected azd environment has `FOUNDRY_AGENT_NAME` and the correct project endpoint.

- **Candidate appears unchanged**  
  Always invoke with `--new-session --new-conversation`; compare candidate `--version` and routed endpoint separately.

- **Portal activation looks inconsistent with CLI output**  
  Trust behavior checks from fresh invocations, not only metadata labels.

- **No monitor output**  
  Keep monitor running in one terminal and invoke from a second terminal in the same repo/environment context.
