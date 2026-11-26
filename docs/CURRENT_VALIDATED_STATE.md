# Current validated state — 26 November 2026

Evidence from the completed hands-on work:

- The existing reference agent `agent-framework-agent-basic-responses` deployed successfully to project `deploy-it-sesh`.
- Version 1 returned general-assistant wording.
- Version 2 returned customer-service-assistant wording.
- Version 2 was successfully targeted directly with `--version 2`.
- The default endpoint returned Version 2 behavior after activation.
- A misleading comparison was resolved by using both `--new-session` and `--new-conversation`.
- Foundry log streaming displayed an invocation for the hosted agent.

The repository's new lab agent is named `demo_agent`. It has passed local repository checks, but its first live deployment is still to be verified in the target Foundry project.

This file records observed rehearsal state; it is not cloud configuration and contains no credentials.
