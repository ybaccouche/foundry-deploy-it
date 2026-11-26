# Deploy It — final-rehearsal baseline

A small, demonstrable repository for the **Foundry Bootcamp “Deploy It”** final rehearsal. It packages the flow that has already been proven on the live environment:

**existing Foundry project → Agent Framework code → `azd deploy` → version-specific validation → activation → rollback → monitoring**

The goal is not to finish the full December lab tonight. The goal is to have a calm, credible 30-minute walkthrough on the real environment.

## What is included

- Microsoft Agent Framework agent using the Foundry Responses protocol.
- `azure.yaml` for a Foundry project, model deployment, and hosted agent.
- A deliberately distinct `candidate-release` response so version tests are unambiguous.
- Dependency-free repository validation and unit tests.
- Cloud preflight and two rehearsal modes.
- A 30-minute presenter runbook, fallback path, troubleshooting notes, and a copyable prerequisite list for Joran.
- A lightweight CI workflow that validates the repository; cloud deployment is intentionally not automated for this rehearsal.

## Scope boundary for tomorrow

**Show now:** inspect configuration, invoke the current endpoint, deploy a candidate if the room agrees, test a specific version with a fresh conversation, activate, roll back, and point to monitoring.

**Explain, do not build live:** platform Bicep hand-off and CI/CD.

**Next iteration:** Azure AI Search, managed-identity/RBAC failure and recovery, full evaluation gate, and attendee-scale automation.

## Local repository check

```bash
python3 scripts/validate_repo.py
python3 -m unittest discover -s tests -v
bash -n scripts/preflight.sh scripts/rehearse.sh
```

These checks do not need Azure credentials or Python dependencies.

## Tonight: lowest-risk path

Your already-working project folder contains the `.azure` binding. Use that folder for the live smoke test; do **not** start from the parent `foundry-bootcamp` directory.

```bash
cd ~/foundry-bootcamp/agent-framework-agent-basic-responses
pwd
test -f azure.yaml && echo "correct folder"

az login
azd auth login
azd ai agent show agent-framework-agent-basic-responses
azd ai agent invoke --new-session --new-conversation "What is your role?"
```

In a second terminal, from the same project folder:

```bash
azd ai agent monitor --follow
```

If those commands pass, you have enough for tomorrow. The controlled deploy/rollback exercise is documented in [`docs/FINAL_REHEARSAL_RUNBOOK.md`](docs/FINAL_REHEARSAL_RUNBOOK.md).

## Using this checkout with Azure

A fresh checkout does not contain `.azure/` by design. Either:

1. bind it interactively to the existing Foundry project using `azd ai agent init`, or
2. merge these source/docs files into the original working project while preserving that project’s local `.azure/` folder.

For a fresh binding, use the official template initialization flow and select **Use an existing Foundry project** plus the existing model deployment:

```bash
azd ai agent init \
  --template "https://github.com/microsoft-foundry/foundry-samples/blob/main/samples/python/hosted-agents/agent-framework/responses/01-basic/azure.yaml" \
  --deploy-mode code \
  --src . \
  --model-deployment gpt-5.4-mini \
  --agent-name agent-framework-agent-basic-responses
```

Review `azure.yaml` before provisioning. For tomorrow’s already-provisioned environment, application-only changes use `azd deploy`; do not re-provision infrastructure during the rehearsal.

## Commands

```bash
# Repository only
python3 scripts/validate_repo.py

# Cloud checks after this folder is bound
./scripts/preflight.sh
./scripts/rehearse.sh --smoke-only

# Controlled new version + manual activation + rollback
./scripts/rehearse.sh --deploy
```

## Source basis

The hosted-agent structure follows Microsoft’s current basic Agent Framework sample and Microsoft Foundry guidance:

- https://github.com/microsoft-foundry/foundry-samples/tree/main/samples/python/hosted-agents/agent-framework/responses/01-basic
- https://learn.microsoft.com/azure/foundry/agents/quickstarts/quickstart-hosted-agent?pivots=azd
- https://learn.microsoft.com/azure/foundry/agents/how-to/manage-hosted-agent
- https://learn.microsoft.com/azure/foundry/agents/how-to/set-up-ci-cd-cli
