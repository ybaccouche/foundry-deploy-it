#!/usr/bin/env python3
"""Dependency-free structural validation for the rehearsal repository."""

from __future__ import annotations

import ast
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
AGENT = ROOT / "src" / "demo_agent"

REQUIRED_FILES = [
    ROOT / "azure.yaml",
    AGENT / "main.py",
    AGENT / "pyproject.toml",
    ROOT / "labs" / "04-deploy" / "README.md",
    ROOT / "walkthrough" / "04-deploy-facilitator.md",
    ROOT / "challenges" / "challenge-04.md",
    ROOT / "docs" / "SIMPLE_EVALS.md",
    ROOT / "evals" / "simple_evals.tsv",
    ROOT / "docs" / "FINAL_REHEARSAL_RUNBOOK.md",
    ROOT / "docs" / "DEV_TEST_PROMOTION_RUNBOOK.md",
    ROOT / "docs" / "PREREQUISITES_FOR_JORAN.md",
    ROOT / "scripts" / "promote_dev_test.sh",
    ROOT / "scripts" / "run_simple_evals.sh",
]


def fail(message: str) -> None:
    print(f"FAIL: {message}", file=sys.stderr)
    raise SystemExit(1)


def main() -> None:
    for path in REQUIRED_FILES:
        if not path.is_file():
            fail(f"missing {path.relative_to(ROOT)}")

    source = (AGENT / "main.py").read_text(encoding="utf-8")
    ast.parse(source, filename="main.py")

    required_source_tokens = [
        "FoundryChatClient",
        "ResponsesHostServer",
        "DefaultAzureCredential",
        'default_options={"store": False}',
        "FOUNDRY_SCENARIO_NAME",
        "candidate-release",
    ]
    for token in required_source_tokens:
        if token not in source:
            fail(f"main.py is missing required token: {token}")

    azure_yaml = (ROOT / "azure.yaml").read_text(encoding="utf-8")
    required_yaml_tokens = [
        "host: azure.ai.project",
        "host: azure.ai.agent",
        "endpoint: ${FOUNDRY_PROJECT_ENDPOINT}",
        "kind: hosted",
        "name: ${FOUNDRY_AGENT_NAME}",
        "protocol: responses",
        "runtime: python_3_13",
        'PYTHONNOUSERSITE: "1"',
        "provider: microsoft.foundry",
    ]
    for token in required_yaml_tokens:
        if token not in azure_yaml:
            fail(f"azure.yaml is missing required token: {token}")

    tracked_text = "\n".join(
        p.read_text(encoding="utf-8", errors="ignore")
        for p in ROOT.rglob("*")
        if p.is_file()
        and ".git" not in p.parts
        and "__pycache__" not in p.parts
        and p.suffix.lower() not in {".png", ".zip", ".pyc", ".pyo"}
    )
    secret_patterns = {
        "Azure subscription id": r"\b[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}\b",
        "private key": r"-----BEGIN (?:RSA |EC |OPENSSH )?PRIVATE KEY-----",
        "connection string": r"(?i)Account" + r"Key=|SharedAccess" + r"Signature=",
    }
    for label, pattern in secret_patterns.items():
        if re.search(pattern, tracked_text):
            fail(f"possible {label} detected in tracked text")

    print("PASS: repository structure, Python syntax, deployment contract, and secret scan")


if __name__ == "__main__":
    main()
