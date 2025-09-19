# Local Ory Stack

[![License: Apache-2.0](https://img.shields.io/badge/License-Apache_2.0-blue.svg)](LICENSE)
[![Docker Compose](https://img.shields.io/badge/Docker-Compose-2496ED?logo=docker&logoColor=white)](https://docs.docker.com/compose/)
![Ory Hydra v2.3.0](https://img.shields.io/badge/Ory%20Hydra-v2.3.0-informational)
![Ory Kratos v1.3.1](https://img.shields.io/badge/Ory%20Kratos-v1.3.1-informational)
[![PRs Welcome](https://img.shields.io/badge/PRs-welcome-brightgreen.svg)](.#contributing)

A complete, batteries‑included Docker Compose stack for running Ory Hydra (OAuth2/OIDC) and Ory Kratos (user identity & authentication) locally. It mirrors production defaults closely while remaining easy to start, inspect, and iterate on — ideal for development, demos, and integration testing.

---

## Table of Contents
- [Project Description](#project-description)
- [Target Audience](#target-audience)
- [Features & Benefits](#features--benefits)
- [Architecture & Components](#architecture--components)
- [Installation / Quick Start](#installation--quick-start)
  - [Required Tools](#required-tools)
  - [Verify prerequisites](#verify-prerequisites)
  - [Start / Stop / Reset](#start--stop--reset)
- [CLI Usage](#cli-usage)
- [Credentials](#credentials)
- [Common URLs](#common-urls)
- [Troubleshooting](#troubleshooting)
- [Contributing](#contributing)
- [License](#license)
- [References](#references)

## Project Description
This repository provides a local Ory stack powered by Docker Compose:
- Ory Hydra acts as the OAuth2/OIDC authorization server.
- Ory Kratos provides identity, user management, and authentication flows.
- Self‑service UI and a development mail server are included for end‑to‑end testing.

Why this exists:
- Develop and test OAuth2/OIDC and identity flows locally, without cloud dependencies.
- Keep configuration differences from production to a minimum so behavior matches what you will deploy.
- Pre‑provisioned sample identities and OAuth2 clients reduce setup time and enable immediate testing.

Relation to the Ory ecosystem:
- Hydra and Kratos are official Ory projects. This stack wires them together with sensible defaults, SQLite for easy persistence, and helper containers to migrate databases and provision clients/users.

Note on provenance and Ory Network project configs
- This codebase is a modification of how we run this stack in our other project.
- If you provision an [Ory Network](https://www.ory.sh/docs/ory-network) project, add a small [Ory project configuration](https://www.ory.sh/docs/guides/cli/project-config) generator step that modifies the project config to match this local setup (callback URLs, public/admin base URLs, cookie/CSRF settings, etc.). See also the [Ory CLI](https://www.ory.sh/docs/guides/cli/ory), the local ports and URLs in [docker-compose.yml](docker-compose.yml), and the [Architecture & Components](#architecture--components) section.

## Target Audience
- Application developers implementing login, signup, session management, or OAuth2/OIDC.
- DevOps/SREs evaluating Ory for production and needing a realistic local mirror.
- QA and integration engineers running end‑to‑end tests against identity/OAuth flows.
- Open‑source contributors who want a fast feedback loop while working on Ory‑integrated apps.

Common use cases:
- Prototyping OAuth2/OIDC authorization code with PKCE and M2M flows.
- Trying Kratos self‑service flows (registration, login, recovery, verification).
- Local integration testing of services that depend on Hydra/Kratos.
- Demos and workshops where attendees need a working stack in minutes.

## Features & Benefits
- Near‑production defaults: minimal divergence from recommended Ory configurations.
- End‑to‑end stack: Hydra, Kratos, self‑service UI, mail server, and SQLite persistence.
- One command up: `docker compose up -d` brings the entire stack online.
- Pre‑provisioned data: sample users and OAuth2 clients for instant testing.
- Health checks: services expose readiness endpoints for reliable orchestration.
- Developer‑friendly: verbose logs, reset scripts, and clear URLs/ports.

## Architecture & Components
The compose stack defines the following services:
- hydra-migrate, kratos-migrate: one‑shot jobs to run database migrations.
- hydra: OAuth2/OIDC server (public and admin ports exposed).
- kratos: identity service (public and admin ports exposed).
- hydra-client-provisioner, kratos-user-provisioner: initialize OAuth2 clients and seed test users.
- selfservice-ui: example UI to exercise Kratos flows locally.
- mailslurper: development SMTP + web UI to capture emails for verification/recovery flows.

Ports and service roles:
- Hydra Public: http://localhost:4444
- Hydra Admin: http://localhost:4445
- OAuth2 User (Hydra token helper): http://localhost:5555
- Kratos Public: http://localhost:4433
- Kratos Admin: http://localhost:4434
- Kratos Self‑Service UI: http://localhost:4455
- MailSlurper UI: http://localhost:4436
- MailSlurper (additional endpoint): http://localhost:4437

Data & persistence:
- SQLite volumes are mounted for Hydra and Kratos to persist data between restarts.
- A tiny helper container adjusts permissions on the mounted volumes.

## Installation / Quick Start

### Required Tools
Ensure the following tools are installed on your system:
- Docker (with Docker Compose)
- [Ory Hydra CLI](https://www.ory.sh/docs/hydra/self-hosted/install) (optional, for manual admin operations)
- [Ory Kratos CLI](https://www.ory.sh/docs/kratos/install) (optional, for manual admin operations)

### Verify prerequisites
- Docker engine running: `docker info`
- Docker Compose available: `docker compose version`
- Ports 4433, 4434, 4444, 4445, 4455, 4436, 4437, 5555 are free on your machine.

### Start / Stop / Reset
Start:

```bash
docker compose up -d
# or to create the local Dockerfile images:
docker compose up -d --force-recreate
```

Stop:

```bash
docker compose down
```

Stop and remove existing containers, networks, and volumes (cleanup):

```bash
docker compose down --rmi local -v 
```

Stop existing, force recreate for dev of these containers:

```bash
docker compose down --rmi local -v 
#docker image rm ory-local-kratos-config-generator:latest
docker image rm ory-local-hydra-client-provisioner:latest
docker compose up -d --force-recreate
```

Post‑start checks:
- Visit Hydra Admin: http://localhost:4445/health/ready (should return ok)
- Visit Kratos Admin: http://localhost:4434/admin/health/ready (should return ok)
- Open Self‑Service UI: http://localhost:4455
- Open Mail UI: http://localhost:4436

## CLI Usage
Export the following environment variables before running the Ory CLI commands:

```bash
export KRATOS_ADMIN_URL=http://localhost:4434
export ORY_SDK_URL=http://localhost:4445
```

You may then use the CLI like this:
```bash
hydra list oauth2-clients
kratos list identities
```

## Credentials
Some identities have been provisioned for testing purposes:
- admin@example.com password: Password123!
- user@example.com  password: Password123!

## Common URLs
- Hydra Public: http://localhost:4444/
- Hydra Admin: http://localhost:4445/
- Hydra Token User access: http://localhost:5555/
- Kratos Public: http://localhost:4433/
- Kratos Admin: http://localhost:4434/
- Kratos Selfservice: http://localhost:4455/
- Mailserver (UI): http://localhost:4436/
- Mailserver (extra): http://localhost:4437/

## Troubleshooting
- Ports already in use: stop conflicting services or change mappings in docker-compose.yml.
- Permission issues on SQLite volumes: rerun with `docker compose down -v` then `docker compose up -d` (a helper sets permissions).
- Services unhealthy: check logs with `docker compose logs -f hydra kratos` and ensure migrations completed (`hydra-migrate`, `kratos-migrate`).
- Reset to a clean slate: `docker compose down --rmi local -v` to remove containers, networks, images (local) and volumes.
- Network/DNS issues on corporate networks: try `docker compose pull` first or switch to a different network.

### Spring Boot OAuth2 Resource Server: issuer URL mismatch
When running Spring Boot resource servers locally against this stack, you may see JWT validation failures due to an issuer mismatch. Inside Docker, Hydra advertises itself as `http://hydra:4444` and will issue tokens with `iss` set accordingly. But during local development your Spring Boot app typically configures the issuer as `http://localhost:4444`. Spring Security then rejects tokens because the configured issuer does not match the token’s `iss` claim.

Symptoms:
- Errors like `InvalidIssuerException`, `JwtValidationException`, or `The iss claim is not valid` when using `spring.security.oauth2.resourceserver.jwt.issuer-uri`.

Quick fix:
- Configure Spring Boot to use only the JWKS endpoint so it validates signatures without enforcing the issuer. In `application.yml`:

```yaml
spring:
  security:
    oauth2:
      resourceserver:
        jwt:
          jwk-set-uri: http://localhost:4444/.well-known/jwks.json
```

Equivalent in `application.properties`:

```
spring.security.oauth2.resourceserver.jwt.jwk-set-uri=http://localhost:4444/.well-known/jwks.json
```

Note: This bypasses issuer validation and is suitable for local development only.

Better fix (PRs welcome):
- Align the issuer between Hydra and your app so tokens and configuration agree (for example by adjusting Hydra’s public base URL/issuer to `http://localhost:4444`, or by developing against a resolvable hostname that both Docker and your app use). If you have a robust, developer-friendly approach, please open a PR.

## Contributing
Contributions are very welcome! To contribute:
1. Open an issue describing the change or bug fix you propose.
2. Fork the repo and create a feature branch.
3. Make your changes with clear commit messages.
4. Test locally by bringing the stack up and verifying health endpoints and basic flows.
5. Open a pull request referencing the issue and describing your approach, trade‑offs, and testing done.

Guidelines:
- Keep the developer experience simple and the production parity high.
- Update docs when behavior, ports, or defaults change.
- For larger changes, please discuss in an issue first.

Code of Conduct:
- This project follows the spirit of the [Contributor Covenant](https://www.contributor-covenant.org/version/2/1/code_of_conduct/). Be kind, inclusive, and respectful. By participating, you agree to uphold these standards.

## License
This project is licensed under the Apache License 2.0 — see the [LICENSE](LICENSE) file for details.

## References
- https://github.com/shodgson/ory-kratos-hydra-integration-demo/blob/main/quickstart.yml
- https://www.ory.sh/docs/hydra/self-hosted/quickstart
- https://www.ory.sh/docs/kratos/quickstart#clone-ory-kratos-and-run-it-in-docker
- https://www.ory.sh/docs
- https://github.com/ory