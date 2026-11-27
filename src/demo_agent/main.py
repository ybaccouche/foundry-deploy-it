# Copyright (c) Microsoft. All rights reserved.
"""Deploy It rehearsal candidate hosted with the Responses protocol."""

import os

from agent_framework import Agent
from agent_framework.foundry import FoundryChatClient
from agent_framework_foundry_hosting import ResponsesHostServer
from azure.identity import DefaultAzureCredential
from dotenv import load_dotenv

load_dotenv()

RELEASE_MARKER = "VERSION 5 - UPDATED AGENT"
ROLE_RESPONSE = (
    "I am the Deploy It rehearsal assistant for the Foundry Bootcamp "
    f"({RELEASE_MARKER})."
)


def build_agent() -> Agent:
    """Create the agent from environment-provided Foundry configuration."""
    model_name = os.getenv("AZURE_AI_MODEL_DEPLOYMENT_NAME") or os.getenv(
        "FOUNDRY_MODEL_NAME"
    )
    if not model_name:
        raise RuntimeError(
            "Model deployment name is not configured. Set "
            "AZURE_AI_MODEL_DEPLOYMENT_NAME or FOUNDRY_MODEL_NAME."
        )

    project_endpoint = os.getenv("FOUNDRY_PROJECT_ENDPOINT")
    if not project_endpoint:
        raise RuntimeError(
            "Foundry project endpoint is not configured. "
            "Set FOUNDRY_PROJECT_ENDPOINT."
        )

    client = FoundryChatClient(
        project_endpoint=project_endpoint,
        model=model_name,
        credential=DefaultAzureCredential(),
    )

    return Agent(
        client=client,
        instructions=(
            f"{ROLE_RESPONSE} "
            "Be concise, calm, and practical. "
            "If asked for your role or release, repeat the exact role statement above. "
            "Do not claim that a deployment, activation, or rollback succeeded unless "
            "the user provides evidence that it did."
        ),
        # Conversation history is managed by the hosting infrastructure.
        default_options={"store": False},
    )


def main() -> None:
    ResponsesHostServer(build_agent()).run()


if __name__ == "__main__":
    main()
