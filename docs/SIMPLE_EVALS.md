# Simple evals (participant baseline)

This lab includes a lightweight eval pack to decide if a candidate is safe to promote.

## What it checks

The default eval file (`evals/simple_evals.tsv`) checks:

1. role/release identity is present
2. role statement consistency
3. evidence discipline (the agent should not claim deployment/rollback success without evidence)

## Run on routed endpoint

```bash
./scripts/run_simple_evals.sh
```

## Run on a specific candidate version

```bash
EVAL_VERSION=<candidate-version> ./scripts/run_simple_evals.sh
```

## Expected usage in release flow

1. Run evals on candidate version before activation.
2. If all pass, activate candidate.
3. Run evals on routed endpoint after activation.
4. If routed checks fail, roll back to stable version.

## Extend cases

Edit `evals/simple_evals.tsv` with format:

```text
id|prompt|required_regex
```

Lines starting with `#` are ignored.

