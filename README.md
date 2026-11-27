# Foundry Deploy It Lab (participant package)

This repository is packaged as a **participant-facing Deploy It lab** for the bootcamp session.

## Where to start

- Participant lab guide: [`labs/04-deploy/README.md`](labs/04-deploy/README.md)
- Instructor runbook: [`walkthrough/04-deploy-facilitator.md`](walkthrough/04-deploy-facilitator.md)
- Challenge entry: [`challenges/challenge-04.md`](challenges/challenge-04.md)
- Pre-provisioning checklist: [`docs/PREREQUISITES_FOR_JORAN.md`](docs/PREREQUISITES_FOR_JORAN.md)
- Simple evals guide: [`docs/SIMPLE_EVALS.md`](docs/SIMPLE_EVALS.md)

## Lab scope

Participants practice a safe release loop across dev/test:

1. verify baseline
2. deploy candidate
3. validate explicit version
4. activate routed version
5. roll back to previous stable version
6. verify via fresh conversations and monitoring

## Environment contract

Each azd environment must define:

- `FOUNDRY_PROJECT_ENDPOINT`
- `AZURE_AI_MODEL_DEPLOYMENT_NAME`
- `FOUNDRY_AGENT_NAME`
- `FOUNDRY_SCENARIO_NAME`
- `DEMO_RELEASE_MARKER`

See `src/demo_agent/.env.example`.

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
