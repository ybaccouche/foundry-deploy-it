# Architecture and scope

## Agreed flow

```text
Platform team / MicroHack
  └─ pre-provisions Foundry dev + test projects, model, identity, tracing, AI Search
       └─ publishes environment contract (project endpoint, model, agent name, search connection/index)
            └─ application team deploys Agent Framework code to dev with azd
                 └─ Foundry creates numbered candidate version
                      └─ validate exact version + grounding behavior
                           └─ promote same commit to test
                                └─ activate / route stable endpoint
                                     └─ monitor and roll back if required
```

## Ownership boundary

- **Ksenija / platform segment:** hosting choice, Bicep foundation, identity, networking, project/model outputs.
- **Youssef / application segment:** `azure.yaml`, Agent Framework source, `azd deploy`, versions, fresh validation, dev/test promotion, activation, rollback, monitoring, and CI/CD connection.
- **Garima / evaluation segment:** datasets, evaluators, regression evidence, and quality-gate depth.
- **Later operations segment:** deep observability, cost, and runtime operations.

## AI Search scope in this repo

The repo is now wired for an AI Search-grounded scenario by configuration (`FOUNDRY_SEARCH_CONNECTION_NAME`, `FOUNDRY_SEARCH_INDEX_NAME`) and runbook steps. The live session still keeps Search provisioning out of scope; provisioning must be completed before the demo starts.
