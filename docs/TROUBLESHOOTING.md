# Troubleshooting

## `no project exists; is there an azure.yaml?`

You are in the parent folder. Run from the folder that contains `azure.yaml`:

```bash
cd <repo-root>
pwd
ls azure.yaml
```

## Shell shows `dquote>` or `quote>`

Press **Ctrl+C**. Re-run the command with straight quotes. Avoid contractions inside single-quoted prompts.

```bash
azd ai agent invoke --new-session --new-conversation "What is your role?"
```

## Candidate looks like the old version

Use all three controls together:

```bash
azd ai agent invoke --version <version> --new-session --new-conversation \
  "What is your role and release?"
```

A new session without a new conversation can preserve misleading context.

## Portal says V1 is active but `azd ai agent show` reports V2

`show` can report the latest deployed version. Validate the routed version by invoking the default endpoint with a fresh session and conversation. Treat observed behavior and endpoint routing as the check, not the latest-version label alone.

## `FOUNDRY_AGENT_NAME` is missing

The scripts resolve the agent from azd environment values. Add it and rerun preflight:

```bash
azd env set FOUNDRY_AGENT_NAME demo-agent-dev
./scripts/preflight.sh
```

## Monitoring terminal shows nothing

Keep `azd ai agent monitor --follow` running in one terminal and invoke from a second terminal. Both terminals must be inside the project folder.

## `azd` is old

Update before the session, then run the preflight again. Do not update during the live rehearsal unless the current version blocks the required command.
