# Prerequisites for Joran — copy/paste version

## Must have for the Deploy It follow-along

### Pre-provisioned per attendee/team

- One Microsoft Foundry project in a supported region, with its project endpoint available as a lab output.
- One deployed chat model named consistently for the lab (baseline: `gpt-5.4-mini`).
- A unique hosted-agent target/name per attendee or team, or an explicit sharing strategy, so concurrent deployments do not create confusing versions on one agent.
- Application Insights/tracing connected to the project, plus attendee permission to read traces if monitoring is part of the exercise.
- The attendee assigned **Foundry Project Manager** at project scope. If attendees must create the project themselves instead, they need **Owner** at resource-group scope; the preferred lab design is pre-provisioning.
- Public network access or approved outbound access for Microsoft Foundry/Azure endpoints, GitHub, and Python package retrieval.
- The platform outputs/hand-off contract documented: project endpoint, project name, model deployment name, tenant/subscription context, resource group, and region.

### Installed on the attendee workstation/dev container

- Git.
- Visual Studio Code or equivalent editor and a terminal.
- Python **3.13+** (the selected sample requires 3.13).
- Foundry Dev Pack, including Azure CLI (`az`) and Azure Developer CLI (`azd`); use an `azd` version compatible with the current Foundry agent extension.
- Authenticated sessions before the lab: `az login` and `azd auth login`.
- Browser access to the Foundry portal.
- **No local Docker requirement** for the Python code-deployment path used in this lab.

### Lab content to distribute

- This repository already cloned or available in the dev container.
- `azure.yaml` pre-aligned to the provisioned project/model naming.
- No populated `.env` or `.azure/` folder committed to source control.
- A stable V1 already deployed if we want attendees to focus on candidate validation, activation, and rollback rather than first-time provisioning.
- A one-command preflight and a fallback screenshot/video path.

## Please confirm before 4 December

1. Does the current MicroHack template provision the model deployment, or only the Foundry account/project?
2. Will every attendee/team receive an isolated Foundry project or isolated hosted-agent name?
3. Which exact `az`/`azd` versions are in the dev container?
4. Are project-level roles and trace-reading permissions assigned before the session?
5. Is outbound access to GitHub/PyPI/Foundry allowed from the lab environment?
6. Which shared repository should receive the Session 4 folder?

## Not required for tomorrow’s final rehearsal

- Azure AI Search, documents/index ingestion, and Search RBAC.
- Attendee-built GitHub Actions/OIDC configuration.
- Container Apps or local Docker.
- Full evaluation gates.

Those remain the production-oriented next increment after the basic deployment/version/rollback flow is stable at attendee scale.
