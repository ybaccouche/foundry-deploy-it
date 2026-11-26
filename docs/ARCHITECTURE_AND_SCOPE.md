# Architecture and scope

## Agreed flow

```text
Platform team / MicroHack
  └─ provisions Foundry account + project + model + identity + tracing
       └─ publishes project endpoint and model name
            └─ application team deploys Agent Framework code with azd
                 └─ Foundry creates numbered agent version
                      └─ validate exact candidate version
                           └─ activate / route stable endpoint
                                └─ monitor and roll back if required
```

## Ownership boundary

- **Ksenija / platform segment:** hosting choice, Bicep foundation, identity, networking, project/model outputs.
- **Youssef / application segment:** `azure.yaml`, Agent Framework source, `azd deploy`, versions, fresh validation, activation, rollback, monitoring, and CI/CD connection.
- **Garima / evaluation segment:** datasets, evaluators, regression evidence, and quality-gate depth.
- **Later operations segment:** deep observability, cost, and runtime operations.

## Why the baseline does not include Azure AI Search yet

Azure AI Search remains the right production-oriented use case because it makes managed identity and RBAC tangible. It is intentionally deferred from tomorrow’s baseline because the current MicroHack Bicep only guarantees a Foundry account and project; adding Search, index/data ingestion, connection configuration, and roles tonight would increase rehearsal risk without improving the core release demonstration.
