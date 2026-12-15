# DevOps Production Platform

A containerized application platform built to demonstrate practical DevOps, SRE, and infrastructure engineering workflows.

## Architecture

- **API:** FastAPI with Python 3.12
- **Database:** PostgreSQL 16
- **Containerization:** Docker and Docker Compose
- **Application server:** Uvicorn
- **Code quality:** Ruff
- **Testing:** Pytest

## Project Structure

```text
app/       Application source, tests, dependencies
docker/    Dockerfile, Compose, database initialization
docs/      Project documentation
scripts/   Automation scripts
```

## Prerequisites

- Docker Engine
- Docker Compose
- Python 3.12 (for local development)

## Getting Started

1. Create the environment file:

   ```bash
   cp .env.example .env
   ```

2. Update the credentials in `.env`.

3. Start the application:

   ```bash
   docker compose -f docker/docker-compose.yml up -d --build
   ```

4. Check service health:

   ```bash
   docker compose -f docker/docker-compose.yml ps
   ```

The API is exposed locally at `http://localhost:8000`.

## API Endpoints

| Method | Endpoint | Purpose |
|---|---|---|
| GET | `/` | Application information |
| GET | `/health/live` | Liveness check |
| GET | `/health/ready` | Database readiness check |
| GET | `/api/v1/tasks` | List tasks |
| POST | `/api/v1/tasks` | Create a task |

## Local Development

Create and activate a Python 3.12 virtual environment:

```bash
python3.12 -m venv .venv
source .venv/bin/activate
```

Install development dependencies:

```bash
python -m pip install -r requirements-dev.txt
```

Run quality checks and tests:

```bash
ruff check app/
ruff format --check app/
python -m pytest -v
```

## Current Status

- FastAPI and PostgreSQL running with Docker Compose.
- Container health checks configured.
- PostgreSQL data persisted using a Docker volume.
- Application runs as a non-root container user.
- Python 3.12 development and production environments validated.
- Linting and automated tests passing.

## Roadmap

- GitHub Actions CI/CD
- Docker image publishing to GHCR
- Infrastructure provisioning with Terraform
- Configuration management with Ansible
- Kubernetes deployment with Helm
- Monitoring and alerting with Prometheus and Grafana
- Backup and restore automation
- Failure and recovery testing
