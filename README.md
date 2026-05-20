# MicroservicesApp

## Overview

MicroservicesApp is a containerized task management application used to demonstrate a DevOps deployment workflow for a React frontend, Flask backend, and PostgreSQL database.

The repository includes local development with Docker Compose, Kubernetes manifests with Kustomize overlays, a Helm chart for application deployment, an Argo CD application manifest, Ansible automation for Docker Compose based hosts, AWS infrastructure as code with Terraform, and a GitLab CI/CD pipeline for validation, image build, image push, and deployment.

The application exposes a simple task API and UI:

- Frontend: React application served by Nginx
- Backend: Flask REST API with Swagger UI
- Database: PostgreSQL
- Local AWS-compatible testing: LocalStack S3

## Architecture

### Local Development Flow

```text
Developer
   |
   v
Docker Compose
   |
   +--> React + Nginx frontend
   |        |
   |        v
   |   /api requests
   |
   +--> Flask backend
   |        |
   |        +--> PostgreSQL
   |        |
   |        +--> LocalStack S3
   |
   +--> Persistent Docker volumes
```

### Kubernetes Deployment Flow

```text
User
 |
 v
Ingress Controller
 |
 +--> frontend-service --> React/Nginx pods
 |
 +--> backend-service  --> Flask API pods
                              |
                              v
                         postgres-service
                              |
                              v
                    PostgreSQL StatefulSet + PVC
```

The Kubernetes manifests include:

- Frontend and backend Deployments
- ClusterIP Services
- PostgreSQL StatefulSet
- Ingress routing for `/`, `/api`, and `/health`
- Resource requests and limits
- Liveness and readiness probes
- Security contexts
- NetworkPolicies
- Environment overlays for `dev`, `staging`, and `production`

### AWS Terraform Architecture

```text
Internet
   |
   v
Application Load Balancer
   |
   +--> ECS Fargate frontend service
   |
   +--> ECS Fargate backend service
             |
             +--> RDS PostgreSQL
             |
             +--> S3 bucket encrypted with KMS

VPC
+-- Public subnets: ALB, NAT Gateway, optional EC2 admin host
`-- Private subnets: ECS tasks and RDS
```

Terraform provisions AWS networking and application infrastructure for ECS Fargate, an Application Load Balancer, private RDS PostgreSQL, S3, KMS, CloudWatch Logs, IAM roles/policies, NAT networking, and an optional EC2 admin host.

## Tech Stack

- **Frontend:** React 18, Material UI, Axios, Nginx
- **Backend:** Python 3.12, Flask, Flask-SQLAlchemy, Flask-Migrate, Flask-CORS, Flask Swagger UI, boto3
- **Database:** PostgreSQL 15
- **Local cloud emulation:** LocalStack S3
- **Containers:** Docker, Docker Compose
- **Kubernetes:** Kubernetes manifests, Kustomize overlays, Ingress, NetworkPolicy, StatefulSet
- **Packaging:** Helm
- **GitOps:** Argo CD application manifest
- **Infrastructure as Code:** Terraform for AWS
- **Configuration management:** Ansible
- **CI/CD:** GitLab CI/CD, Kaniko, Terraform validation, Helm lint, SonarQube scan when configured
- **Testing:** Pytest, React Testing Library/Jest
- **Security-related files:** Kubernetes security contexts, NetworkPolicies, `.trivyignore`

## Repository Structure

```text
.
+-- backend/                    # Flask API, SQLAlchemy model, tests, Dockerfile
+-- frontend/                   # React UI, Nginx config, tests, Dockerfile
+-- k8s/
|   +-- base/                   # Base Kubernetes manifests
|   +-- overlays/               # Kustomize overlays for dev/staging/production
|   `-- argocd/                 # Argo CD Application manifest
+-- helm/
|   +-- microservices-app/      # Main application Helm chart
|   +-- monitoring/             # Placeholder monitoring chart
|   `-- logging/                # Placeholder logging chart
+-- terraform/
|   `-- aws/                    # AWS ECS/RDS/ALB/S3/VPC infrastructure
+-- ansible/                    # Docker and Docker Compose deployment automation
+-- localstack/init/            # LocalStack initialization script
+-- docs/aws-runbook.md         # AWS deployment and operations runbook
+-- docker-compose.yml          # Local multi-container stack
+-- .gitlab-ci.yml              # GitLab CI/CD pipeline
+-- ARCHITECTURE_REVIEW.md      # Existing architecture review notes
+-- ARCHITECTURE_SUMMARY.md     # Existing architecture summary notes
`-- README.md
```

## Application Endpoints

| Endpoint | Description |
| --- | --- |
| `/` | React frontend |
| `/api/tasks` | Task API list/create endpoint |
| `/api/tasks/<id>` | Task API update/delete endpoint |
| `/health` | Backend health check with database connectivity test |
| `/api/docs` | Swagger UI for the backend API |
| `/aws/s3/buckets` | Lists S3 buckets using AWS or LocalStack configuration |

## Prerequisites

Install the tools required for the workflow you plan to use:

- Docker and Docker Compose
- Python 3.12
- Node.js 20 and npm
- kubectl
- Kustomize
- Helm
- Terraform `>= 1.6`
- Ansible
- AWS CLI, for AWS deployments
- GitLab runner access, for GitLab CI/CD execution

## Local Development

Start the local stack:

```bash
docker compose up --build
```

Local services:

- Frontend: `http://localhost:8080` after the frontend container port mapping is aligned; see **Known TODOs**
- Backend API: `http://localhost:5000/api/tasks`
- Backend health: `http://localhost:5000/health`
- Swagger UI: `http://localhost:5000/api/docs`
- LocalStack S3 bucket check: `http://localhost:5000/aws/s3/buckets`
- PostgreSQL host port: `localhost:5433`
- LocalStack host port: `localhost:4567`

The Compose stack creates:

- `db` using `postgres:15-alpine`
- `backend` from `backend/Dockerfile`
- `frontend` from `frontend/Dockerfile`
- `localstack` with S3 enabled

Stop and remove containers:

```bash
docker compose down
```

Remove local volumes as well:

```bash
docker compose down -v
```

## Backend Development

```bash
cd backend
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
python app.py
```

Default backend configuration:

- `DATABASE_URL`: defaults to `postgresql://postgres:postgres@localhost:5432/microservices_db`
- `AWS_ENDPOINT_URL`: optional; set to LocalStack or another AWS-compatible endpoint
- `AWS_REGION`: defaults to `us-east-1`
- `AWS_ACCESS_KEY_ID`: defaults to `test`
- `AWS_SECRET_ACCESS_KEY`: defaults to `test`

Run backend tests:

```bash
cd backend
python3 -m pytest
```

## Frontend Development

```bash
cd frontend
npm ci
npm start
```

The frontend uses `REACT_APP_API_URL` when provided. If it is not set, requests default to `/api`.

Run frontend tests:

```bash
cd frontend
CI=true npm test -- --watchAll=false
```

Build the production frontend:

```bash
cd frontend
npm run build
```

## Docker Images

Build the backend image:

```bash
docker build -t microservices-backend:local ./backend
```

Build the frontend image:

```bash
docker build -t microservices-frontend:local ./frontend
```

## Kubernetes Deployment

### Deploy with Kustomize

Deploy the development overlay:

```bash
kubectl apply -k k8s/overlays/dev
```

Deploy staging or production overlays:

```bash
kubectl apply -k k8s/overlays/staging
kubectl apply -k k8s/overlays/production
```

Check resources:

```bash
kubectl get pods -n microservices-dev
kubectl get svc -n microservices-dev
kubectl get ingress -n microservices-dev
```

### Deploy with Helm

Lint and render the chart:

```bash
helm lint helm/microservices-app
helm template microservices-app helm/microservices-app
```

Install or upgrade the development release:

```bash
helm upgrade --install microservices-app helm/microservices-app \
  --namespace default \
  --create-namespace \
  -f helm/microservices-app/values.yaml \
  -f helm/microservices-app/values-dev.yaml
```

Environment-specific values files:

- `helm/microservices-app/values-dev.yaml`
- `helm/microservices-app/values-staging.yaml`
- `helm/microservices-app/values-prod.yaml`

TODO: Replace default database credentials in Helm values with a secure secret management approach before production use.

## Argo CD

The repository includes an Argo CD `Application` manifest at:

```text
k8s/argocd/application.yaml
```

It points to the Helm chart path:

```text
helm/microservices-app
```

Before applying it, review and update:

- `spec.source.repoURL`
- `spec.source.targetRevision`
- `spec.destination.namespace`
- Helm values file selection

Apply after updating the repository URL:

```bash
kubectl apply -f k8s/argocd/application.yaml
```

## AWS Infrastructure with Terraform

Terraform code is located in:

```text
terraform/aws
```

Provisioned AWS resources include:

- VPC
- Public and private subnets
- Internet Gateway
- NAT Gateway
- Application Load Balancer
- ECS cluster
- ECS Fargate services for frontend and backend
- ECS task definitions
- IAM roles and policies
- CloudWatch log groups
- RDS PostgreSQL
- S3 bucket with versioning and KMS encryption
- Optional EC2 admin host

Create a Terraform variables file:

```bash
cd terraform/aws
cp terraform.tfvars.example terraform.tfvars
```

Update `terraform.tfvars` with real values, especially:

- `backend_image`
- `frontend_image`
- `db_password`
- `acm_certificate_arn`
- `container_registry_credentials_secret_arn`, if ECS pulls from a private registry

Run Terraform:

```bash
terraform init
terraform fmt -recursive
terraform validate
terraform plan
terraform apply
```

Inspect outputs:

```bash
terraform output
```

Destroy the environment when it is no longer needed:

```bash
terraform destroy
```

See [docs/aws-runbook.md](docs/aws-runbook.md) for AWS operation and health-check commands.

## Ansible Deployment

Ansible files are located in:

```text
ansible/
```

The playbook installs Docker packages and runs Docker Compose from the configured project path.

Run the playbook:

```bash
cd ansible
ansible-playbook deploy.yml
```

Current inventory:

```text
[webservers]
localhost ansible_connection=local
```

TODO: Update `ansible/roles/app/vars/main.yml` so `project_path` matches the target host checkout path before using Ansible on another machine.

## CI/CD Pipeline

The GitLab CI/CD pipeline is defined in:

```text
.gitlab-ci.yml
```

Pipeline stages:

1. `lint`
2. `test`
3. `build`
4. `push`
5. `deploy`
6. `notify`

Main jobs:

- `lint-backend`: runs `flake8` against the backend
- `test-backend`: runs Pytest with a PostgreSQL service
- `test-frontend`: installs frontend dependencies and runs React tests
- `terraform-validate`: runs Terraform format check, init, and validate
- `sonarqube-scan`: runs when `SONAR_HOST_URL` and `SONAR_TOKEN` are set
- `build-backend`: builds the backend image with Kaniko without pushing
- `build-frontend`: builds the frontend image with Kaniko without pushing
- `push-backend`: pushes backend commit and latest tags on `main`
- `push-frontend`: pushes frontend commit and latest tags on `main`
- `helm-lint`: validates and renders the Helm chart
- `deploy-helm-dev`: deploys the Helm chart to the configured Kubernetes cluster on `main`
- `terraform-plan`: manual Terraform plan on `main` when `TF_VAR_db_password` is set
- `terraform-apply`: manual Terraform apply after plan
- `send-notification`: sends Slack and/or Telegram notifications when variables are configured

Recommended GitLab CI/CD variables:

| Variable | Required | Purpose |
| --- | --- | --- |
| `KUBE_CONFIG` | Required for Helm deploy | Kubernetes config file used by `deploy-helm-dev` |
| `TF_VAR_db_password` | Required for Terraform plan/apply | RDS PostgreSQL password |
| `AWS_ACCESS_KEY_ID` | Required for AWS Terraform jobs | AWS authentication |
| `AWS_SECRET_ACCESS_KEY` | Required for AWS Terraform jobs | AWS authentication |
| `AWS_DEFAULT_REGION` | Required for AWS Terraform jobs | AWS region |
| `SONAR_HOST_URL` | Optional | Enables SonarQube scan |
| `SONAR_TOKEN` | Optional | Enables SonarQube scan |
| `SLACK_WEBHOOK_URL` | Optional | Slack notification target |
| `TELEGRAM_BOT_TOKEN` | Optional | Telegram notification bot token |
| `TELEGRAM_CHAT_ID` | Optional | Telegram notification chat ID |

GitLab Container Registry variables such as `CI_REGISTRY`, `CI_REGISTRY_USER`, `CI_REGISTRY_PASSWORD`, and `CI_REGISTRY_IMAGE` are provided by GitLab when the registry is enabled.

## Security Notes

Implemented security-related controls include:

- Non-root containers in Docker/Kubernetes where configured
- Kubernetes security contexts
- Dropped Linux capabilities in Kubernetes workloads
- Read-only root filesystem for Kubernetes frontend/backend containers
- Kubernetes NetworkPolicies
- Private RDS database in Terraform
- Private ECS tasks in Terraform
- S3 public access block
- S3 server-side encryption with KMS
- RDS storage encryption
- CloudWatch logging for ECS tasks
- Optional SonarQube scan in GitLab CI

Production hardening TODOs:

- Replace default database credentials in Helm and local examples.
- Store secrets in a managed secret store instead of plain values files.
- Define production DNS names and TLS certificates.
- Review ALB access CIDRs before production exposure.
- Add real monitoring and logging chart templates under `helm/monitoring` and `helm/logging`.
- Add image vulnerability scanning jobs if required by your delivery process.

## Monitoring and Logging

The repository contains placeholder Helm charts:

- `helm/monitoring`
- `helm/logging`

TODO: Implement the selected monitoring and logging stacks. The repository does not currently include complete Prometheus, Grafana, Elasticsearch, Logstash, Kibana, Fluent Bit, or Filebeat manifests.

## Known TODOs

- TODO: Confirm the intended public domain names for dev, staging, and production.
- TODO: Confirm the target container registry for non-GitLab deployments.
- TODO: Align frontend container port mappings before relying on every deployment path. The current Nginx config listens on `8080`; Helm targets `8080`, while Docker Compose and Kustomize base reference container port `80`.
- TODO: Decide whether Kustomize or Helm is the primary Kubernetes deployment method and keep the secondary path in sync.
- TODO: Add complete observability manifests if monitoring/logging are part of the required platform scope.

## Troubleshooting

Check local containers:

```bash
docker compose ps
docker compose logs backend
docker compose logs frontend
docker compose logs db
```

Check backend health:

```bash
curl http://localhost:5000/health
```

Check tasks API:

```bash
curl http://localhost:5000/api/tasks
```

Check Kubernetes pods:

```bash
kubectl get pods -n microservices-dev
kubectl describe pod <pod-name> -n microservices-dev
kubectl logs <pod-name> -n microservices-dev
```

Check Helm release:

```bash
helm list --all-namespaces
helm status microservices-app -n default
```

Check Terraform-managed AWS resources:

```bash
cd terraform/aws
terraform output
aws ecs list-clusters
aws rds describe-db-instances
aws logs tail /ecs/backend --follow
aws logs tail /ecs/frontend --follow
```

## Additional Documentation

- [AWS deployment runbook](docs/aws-runbook.md)
- [Architecture review](ARCHITECTURE_REVIEW.md)
- [Architecture summary](ARCHITECTURE_SUMMARY.md)
