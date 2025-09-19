# Local Ory

This directory contains a setup for running Ory locally.
The configuration differences from the production setup are kept to a minimum, allowing for easy testing and
development.

## Required Tools

Ensure the following tools are installed on your system:

- [Docker](https://www.docker.com/)
- [Ory Hydra cli](https://www.ory.sh/docs/hydra/self-hosted/install)
- [Ory Kratos cli](https://www.ory.sh/docs/kratos/install)

### CLI Usage

Export the following environment variables before running the Ory CLI commands:

```bash
export KRATOS_ADMIN_URL=http://localhost:4434
export ORY_SDK_URL=http://localhost:4445
```

## Credentials

Some identities have been provisioned for testing purposes:
- admin@example.com password: Password123!
- user@example.com password: Password123!

## Common URLs

- Hydra Public: http://localhost:4444/
- Hydra Admin: http://localhost:4445/
- Hydra Token User access: http://localhost:55555/
- Hydra Consent UI: http://localhost:4460/
- Kratos Public: http://localhost:4433/
- Kratos Admin: http://localhost:4434/
- Kratos Selfservice: http://localhost:4455/
- Mailserver: http://localhost:4436/

## Running Ory Locally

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

## References

- https://github.com/shodgson/ory-kratos-hydra-integration-demo/blob/main/quickstart.yml
- https://www.ory.sh/docs/hydra/self-hosted/quickstart
- https://www.ory.sh/docs/kratos/quickstart#clone-ory-kratos-and-run-it-in-docker