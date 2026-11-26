# Final rehearsal runbook — 30 minutes

## Objective

Show a complete, understandable release loop on the real environment without pretending the full December lab is finished.

## Before the meeting

```bash
cd ~/foundry-bootcamp/agent-framework-agent-basic-responses
test -f azure.yaml
azd ai agent show agent-framework-agent-basic-responses
azd ai agent invoke --new-session --new-conversation "What is your role?"
```

Keep the Foundry agent page open. Also keep a second terminal ready for:

```bash
azd ai agent monitor --follow
```

## 0:00–0:03 — Frame the session

Say:

> “Deploy It has two connected layers. The platform layer provisions the Foundry project, model, identity, networking and monitoring. The application layer packages and releases Agent Framework code as numbered hosted-agent versions. Today I’ll show the application release loop on the real environment and point to the platform hand-off.”

## 0:03–0:07 — Inspect the deployment contract

Open `azure.yaml` and point out only:

- `azure.ai.project` — platform target and model deployment.
- `azure.ai.agent` — application source, runtime, entry point and protocol.
- code deployment — source is uploaded and built remotely; attendees do not need local Docker.
- stable agent name/endpoint with numbered versions behind it.

Do not walk line by line through Bicep or YAML.

## 0:07–0:11 — Prove the current baseline

```bash
azd ai agent show agent-framework-agent-basic-responses
azd ai agent invoke --new-session --new-conversation "What is your role?"
```

Explain that **new session alone is not enough when comparing versions**; reset the conversation too.

## 0:11–0:18 — Deploy and validate a candidate

If the room and environment are healthy, show the candidate marker in `main.py`, then:

```bash
azd deploy
azd ai agent show agent-framework-agent-basic-responses
azd ai agent invoke --version <candidate-version> --new-session --new-conversation \
  "What is your role and release?"
```

Expected candidate wording includes:

> “I am the Deploy It rehearsal assistant for the Foundry Bootcamp (candidate-release).”

Key message: deploy creates a new version; direct version invocation validates it independently of default routing.

## 0:18–0:23 — Activate and verify

In Foundry, select the candidate version as active. Then test the default endpoint:

```bash
azd ai agent invoke --new-session --new-conversation \
  "What is your role and release?"
```

Do not infer activation from `azd ai agent show` merely reporting the latest version. Verify behavior at the default endpoint.

## 0:23–0:26 — Roll back

In Foundry, set the previous stable version active, then repeat the fresh invocation:

```bash
azd ai agent invoke --new-session --new-conversation "What is your role?"
```

State clearly: rollback changes routing; it does not require rebuilding the earlier version.

## 0:26–0:28 — Monitoring

Show the log stream already running, or run:

```bash
azd ai agent monitor --follow
```

Point out request, execution, errors/warnings, and trace correlation. Do not turn this into the observability session.

## 0:28–0:30 — Connect to CI/CD and close

Say:

> “We executed the release loop manually so each control is visible. In CI/CD, the same source revision is tested, evaluated, deployed as a candidate, validated, approved, and then routed. Garima’s session owns evaluation depth; this session owns deployment and recovery.”

Then name the next increment: Azure AI Search plus a managed-identity/RBAC failure-and-recovery demonstration.

# Tonight’s one-pass plan

## Pass A — enough to sleep

From the original, already-bound project folder:

```bash
azd ai agent show agent-framework-agent-basic-responses
azd ai agent invoke --new-session --new-conversation "What is your role?"
```

If both pass, stop. Your live baseline is healthy.

## Pass B — only if calm and you have 20 minutes

Use this repository after it is bound to the same project:

```bash
./scripts/rehearse.sh --deploy
```

The script deploys a candidate, invokes that exact version, pauses for manual activation, verifies the default route, pauses for rollback, and verifies again.

# Fallback path if deployment fails tomorrow

1. Do not debug authentication live for more than two minutes.
2. Show `azure.yaml` and explain the platform/application hand-off.
3. Invoke the already-active agent.
4. Use the evidence screenshots in `docs/evidence/` to explain version activation, rollback, and logs.
5. State the failed precondition precisely and record it as the rehearsal’s access/environment finding.

That outcome still satisfies the purpose of the rehearsal: catch the issue before 4 December.
