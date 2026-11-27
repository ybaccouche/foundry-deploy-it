from __future__ import annotations

import ast
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
MAIN = ROOT / "src" / "demo_agent" / "main.py"


class BaselineTests(unittest.TestCase):
    def test_agent_source_compiles(self) -> None:
        ast.parse(MAIN.read_text(encoding="utf-8"))

    def test_candidate_has_unambiguous_release_marker(self) -> None:
        source = MAIN.read_text(encoding="utf-8")
        self.assertIn('"candidate-release"', source)
        self.assertIn("FOUNDRY_SCENARIO_NAME", source)

    def test_fresh_conversation_safety_is_documented(self) -> None:
        runbook = (ROOT / "docs" / "FINAL_REHEARSAL_RUNBOOK.md").read_text(
            encoding="utf-8"
        )
        self.assertIn("--new-session --new-conversation", runbook)

    def test_dev_test_promotion_runbook_exists(self) -> None:
        runbook = ROOT / "docs" / "DEV_TEST_PROMOTION_RUNBOOK.md"
        self.assertTrue(runbook.is_file())

    def test_participant_lab_package_exists(self) -> None:
        participant = ROOT / "labs" / "04-deploy" / "README.md"
        facilitator = ROOT / "walkthrough" / "04-deploy-facilitator.md"
        challenge = ROOT / "challenges" / "challenge-04.md"
        eval_doc = ROOT / "docs" / "SIMPLE_EVALS.md"
        eval_cases = ROOT / "evals" / "simple_evals.tsv"
        self.assertTrue(participant.is_file())
        self.assertTrue(facilitator.is_file())
        self.assertTrue(challenge.is_file())
        self.assertTrue(eval_doc.is_file())
        self.assertTrue(eval_cases.is_file())


if __name__ == "__main__":
    unittest.main()
