# DevOps Production Platform

A production-oriented containerized application platform demonstrating practical DevOps, SRE, and infrastructure engineering workflows.

The project covers application development, containerization, CI/CD automation, container image publishing, infrastructure provisioning, and service health monitoring.

## Architecture

### Technology Stack

| Component | Technology |
|---|---|
| API | FastAPI |
| Runtime | Python 3.12 |
| Database | PostgreSQL 16 |
| Application server | Uvicorn |
| Containerization | Docker |
| Orchestration | Docker Compose |
| Infrastructure as Code | Terraform |
| Terraform provider | kreuzwerker/docker |
| CI/CD | GitHub Actions |
| Container Registry | GitHub Container Registry (GHCR) |
| Linting | Ruff |
| Testing | Pytest |

### Architecture Overview

### Architecture Overview

```text
                  Developer
                      |
                      v
                 GitHub Repo
                      |
                      v
               GitHub Actions
                      |
          +-----------+-----------+
          |           |           |
      Lint/Test  Terraform    Docker Build
                  Validate         |
                                  v
                           Publish to GHCR
                                  |
                                  v
                         Container Registry
                                  |
                   +--------------+--------------+
                   |                             |
                   v                             v
             Docker Compose                  Terraform
                   |                             |
                   v                             v
              FastAPI API                   FastAPI API
              Port 8000                     Port 18000
                   |                             |
                   +-------------+---------------+
                                 |
                                 v
                             PostgreSQL
```

## Project Structure

```text
.
├── .github/
│   └── workflows/       # GitHub Actions CI/CD
├── ansible/             # Ansible configuration management
├── app/                 # Application source and tests
├── docker/              # Dockerfile, Compose, database initialization
├── helm/                # Kubernetes Helm chart and deployment guide
├── terraform/           # Infrastructure as Code
├── requirements-dev.txt
└── README.md
```

## Prerequisites

- Ubuntu/Linux environment
- Docker Engine
- Docker Compose
- Python 3.12 (local development)
- Terraform >= 1.10.0, < 2.0.0 (Terraform deployment)
- Git

## Deployment with Docker Compose

### 1. Configure environment

```bash
cp .env.example .env
```

Update the database credentials and connection string in `.env`.

Do not commit `.env` or expose its credentials.

### 2. Start the platform

```bash
docker compose -f docker/docker-compose.yml up -d --build
```

### 3. Verify services

```bash
docker compose -f docker/docker-compose.yml ps
```

API endpoint:

```text
http://127.0.0.1:8000
```

## Deployment with Terraform

Terraform provisions a separate API container using an image published to GitHub Container Registry (GHCR).

The default image reference is pinned to a specific Git commit SHA to ensure reproducible deployments. Update `container_image` in `terraform/variables.tf` when deploying a newer application image.

Terraform uses the local Docker daemon through `/var/run/docker.sock`. Ensure the deployment user has permission to access the Docker socket. Access to the Docker socket effectively grants administrative control over the Docker host.

The PostgreSQL service and Docker network must already exist. Start the Compose stack first because Terraform connects the API container to the existing `docker_backend` network.

### 1. Configure Terraform variables

```bash
cp terraform/terraform.tfvars.example terraform/terraform.tfvars
```

Update `database_url` with the PostgreSQL connection string matching your environment.

Keep `terraform.tfvars` private. Never commit credentials or Terraform state files.

### 2. Initialize Terraform

```bash
terraform -chdir=terraform init
```

### 3. Validate configuration

```bash
terraform -chdir=terraform fmt -check
terraform -chdir=terraform validate
```

### 4. Review and apply infrastructure

```bash
terraform -chdir=terraform plan
terraform -chdir=terraform apply
```

### 5. Verify deployment

```bash
docker ps --filter name=devops-platform-api

curl http://127.0.0.1:18000/health/live
curl http://127.0.0.1:18000/health/ready
```

Terraform-managed API endpoint:

```text
http://127.0.0.1:18000
```

### 6. Destroy Terraform-managed resources

```bash
terraform -chdir=terraform destroy
```

This removes Terraform-managed resources. It does not remove the Compose-managed PostgreSQL service.

## API Endpoints

| Method | Endpoint | Purpose |
|---|---|---|
| GET | `/` | Application information |
| GET | `/health/live` | Liveness check |
| GET | `/health/ready` | Database readiness check |
| GET | `/api/v1/tasks` | List tasks |
| POST | `/api/v1/tasks` | Create a task |

## CI/CD Pipeline

GitHub Actions automates the following stages:

1. Linting and automated tests.
2. Terraform formatting and validation.
3. Docker image build.
4. Docker image publishing to GHCR.

Container images are published using Git commit SHA tags and the `latest` tag.

Using commit SHA tags allows deployments to reference a specific image version instead of relying on a mutable `latest` tag.

## Container Security and Reliability

- Application runs as a non-root user (`10001:10001`).
- Docker health checks monitor application readiness.
- PostgreSQL health checks use `pg_isready`.
- API readiness endpoint verifies database connectivity.
- Application port bindings are restricted to localhost in the current lab deployment.
- Terraform state and variable files are excluded from Git.

**Note:** Terraform currently uses local state. For production environments, use an encrypted remote backend and an appropriate secrets-management solution.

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

## Project Status

- [x] FastAPI application
- [x] PostgreSQL integration
- [x] Docker containerization
- [x] Docker Compose deployment
- [x] Non-root container execution
- [x] Application and database health checks
- [x] GitHub Actions CI pipeline
- [x] Docker image publishing to GHCR
- [x] Terraform infrastructure provisioning
- [x] Terraform health check configuration
- [x] Terraform deployment verification
- [x] Ansible Docker host configuration
- [x] Kubernetes deployment with Helm
- [x] PostgreSQL persistent storage with PVC
- [x] Kubernetes Ingress and Helm connectivity test

## Kubernetes Documentation

See [Helm deployment guide](helm/README.md) for prerequisites,
database Secret configuration, installation, verification,
storage, and security limitations.

## Roadmap
- [ ] Prometheus and Grafana monitoring
- [ ] Backup and restore automation
- [ ] Failure injection and recovery testing
- [ ] Remote Terraform state management
