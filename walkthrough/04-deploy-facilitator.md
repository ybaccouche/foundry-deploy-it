# Deploy It facilitator runbook (instructor only)

## Session objective

Lead participants through a complete release loop: baseline -> candidate deploy -> version validation -> activation -> rollback -> monitoring.

## Timing plan (60 minutes total session / 40-45 minutes follow-along)

1. 0:00-0:05 Intro and preflight intent.
2. 0:05-0:12 Participant baseline validation.
3. 0:12-0:24 Dev candidate deploy + validation + activation.
4. 0:24-0:35 Dev rollback + explanation of controls.
5. 0:35-0:45 Test promotion path.
6. 0:45-0:50 Monitoring + key learning points.

## Instructor notes

- Keep all participant commands anchored to `labs/04-deploy/README.md`.
- Emphasize that `--new-session --new-conversation` is required for trustworthy comparisons.
- Keep activation/rollback manual in the portal so release decisions are visible.
- Do not debug one participant for long in plenary; move blockers to side support quickly.

## Fallback path if deploy fails live

1. Keep participants on preflight + baseline invoke.
2. Demonstrate candidate/activation/rollback from a known healthy environment.
3. Use troubleshooting section in the participant lab and have blocked attendees continue as observers.
4. Close with the control points (candidate validation, routed verification, rollback target discipline).

