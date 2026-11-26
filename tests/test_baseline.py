from __future__ import annotations

import ast
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
MAIN = ROOT / "src" / "agent-framework-agent-basic-responses" / "main.py"


class BaselineTests(unittest.TestCase):
    def test_agent_source_compiles(self) -> None:
        ast.parse(MAIN.read_text(encoding="utf-8"))

    def test_candidate_has_unambiguous_release_marker(self) -> None:
        source = MAIN.read_text(encoding="utf-8")
        self.assertIn('RELEASE_MARKER = "candidate-release"', source)
        self.assertIn("Deploy It rehearsal assistant", source)

    def test_fresh_conversation_safety_is_documented(self) -> None:
        runbook = (ROOT / "docs" / "FINAL_REHEARSAL_RUNBOOK.md").read_text(
            encoding="utf-8"
        )
        self.assertIn("--new-session --new-conversation", runbook)


if __name__ == "__main__":
    unittest.main()
