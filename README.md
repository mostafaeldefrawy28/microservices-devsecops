# MicroservicesApp

[![CI](https://github.com/mostafaeldefrawy28/microservices-devsecops/actions/workflows/ci.yml/badge.svg)](https://github.com/mostafaeldefrawy28/microservices-devsecops/actions/workflows/ci.yml)

MicroservicesApp is a containerized task management application used to demonstrate a full DevOps workflow around a React frontend, Flask backend, and PostgreSQL database.

The repository includes local development with Docker Compose, Kubernetes manifests with Kustomize overlays, a Helm chart, an Argo CD application manifest, Ansible automation, AWS infrastructure with Terraform, and a GitLab CI/CD pipeline.

## Architecture

### Application Flow

```text
User
 |
 v
Ingress / Nginx
 |
 +--> Frontend: React app served by Nginx
 |
 +--> Backend: Flask REST API
          |
          +--> PostgreSQL
          |
          +--> LocalStack or AWS S3
```

### Local Development Flow

```text
Docker Compose
 |
 +--> frontend  -> React/Nginx
 +--> backend   -> Flask API
 +--> db        -> PostgreSQL 15
 +--> localstack -> S3-compatible local AWS service
```

### Kubernetes Flow

```text
Ingress Controller
 |
 +--> frontend-service -> frontend pods
 |
 +--> backend-service  -> backend pods
                           |
                           v
                      postgres-service
                           |
                           v
                 PostgreSQL StatefulSet + PVC
```

The Kubernetes configuration includes Deployments, Services, a PostgreSQL StatefulSet, Ingress routing, resource requests and limits, probes, security contexts, NetworkPolicies, and overlays for `dev`, `staging`, and `production`.

### AWS Terraform Flow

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
          +--> S3 bucket encrypted with KMS

VPC
+-- Public subnets: ALB, NAT Gateway, optional EC2 admin host
`-- Private subnets: ECS tasks and RDS
```

## Tech Stack

- Frontend: React 19, Material UI, Axios, Nginx
- Backend: Python 3.12, Flask, Flask-SQLAlchemy, Flask-Migrate, Flask-CORS, Flask Swagger UI, boto3
- Database: PostgreSQL 15
- Local cloud emulation: LocalStack S3
- Containers: Docker and Docker Compose
- Kubernetes: Kustomize overlays, Ingress, NetworkPolicy, StatefulSet
- Packaging: Helm
- GitOps: Argo CD
- Infrastructure as Code: Terraform for AWS ECS, RDS, ALB, S3, VPC, IAM, KMS, and CloudWatch
- Automation: Ansible
- CI/CD: GitLab CI/CD, Kaniko, Terraform validation, Helm lint, optional SonarQube scan
- Testing: Pytest, React Testing Library, Jest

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
+-- ansible/                    # Docker Compose deployment automation
+-- localstack/init/            # LocalStack initialization scripts
+-- docs/aws-runbook.md         # AWS deployment and operations runbook
+-- docker-compose.yml          # Local multi-container stack
+-- .gitlab-ci.yml              # GitLab CI/CD pipeline
`-- README.md
```

## Application Endpoints

| Endpoint | Description |
| --- | --- |
| `/` | React frontend |
| `/api/tasks` | Task API list/create endpoint |
| `/api/tasks/<id>` | Task API update/delete endpoint |
| `/health` | Backend health check with database connectivity |
| `/api/docs` | Swagger UI for the backend API |
| `/aws/s3/buckets` | Lists S3 buckets using AWS or LocalStack configuration |

## Prerequisites

Install the tools needed for the workflow you plan to use:

- Docker and Docker Compose
- Python 3.12
- Node.js 22.12+ (22.x) and npm
- kubectl
- Kustomize
- Helm
- Minikube, for local Kubernetes
- Terraform `>= 1.6`
- Ansible
- AWS CLI, for AWS deployments
- GitLab runner access, for GitLab CI/CD execution

Useful version checks:

```bash
docker --version
docker compose version
python3 --version
node --version
npm --version
kubectl version --client
helm version
kustomize version
terraform version
ansible --version
aws --version
```

## Local Development

Start the full local stack:

```bash
docker compose up --build
```

Local services:

- Frontend: `http://localhost:8080` (Nginx listens on 8080 in the container, mapped by Docker Compose)
- Backend API: `http://localhost:5000/api/tasks`
- Backend health: `http://localhost:5000/health`
- Swagger UI: `http://localhost:5000/api/docs`
- LocalStack S3 bucket check: `http://localhost:5000/aws/s3/buckets`
- PostgreSQL host port: `localhost:5433`
- LocalStack host port: `localhost:4567`

Stop containers:

```bash
docker compose down
```

Stop containers and remove local volumes:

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

For a backend running on the host against the PostgreSQL container, use port `5433` and the local Compose database credentials in `DATABASE_URL`. Inside the Compose network, the database address is `db:5432`. Export AWS endpoint and region settings before starting the backend so the S3 client uses the intended endpoint.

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

The React 19 frontend uses Vite, Vitest 5 and jest-dom 8. Use Node.js 22.12 or later in the 22.x line to match CI and Docker. Vitest 5 also supports Node.js 24.x and 26 or later. The original CRA-to-Vite migration and its audit ran on React 18. `npm start` serves the development app on port 3000 by default.

Set `VITE_API_URL` (formerly `REACT_APP_API_URL`) before starting or building the frontend. The default is `/api`, served through the Nginx proxy in the container. For a local standalone development server, use `VITE_API_URL=http://localhost:5000/api npm start` with the backend running. Vite embeds the configured URL in the browser bundle at build time. For a custom container build, use `docker build --build-arg VITE_API_URL=https://api.example.com/api -t microservices-frontend:local frontend`. Treat `VITE_` values as public browser configuration.

Run frontend tests:

```bash
cd frontend
npm test
```

Build the production frontend:

```bash
cd frontend
npm run build
```

## Docker Images

Build local images:

```bash
docker build -t microservices-backend:local ./backend
docker build -t microservices-frontend:local ./frontend
```

## Kubernetes

### Start Minikube

```bash
minikube start --cpus 4 --memory 8192
minikube addons enable ingress
minikube addons enable metrics-server
kubectl cluster-info
kubectl get nodes
```

If you use the default local Ingress host, add this entry to your hosts file:

```text
192.168.49.2 microservices.local
```

Confirm the Minikube IP first:

```bash
minikube ip
```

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

Useful checks:

```bash
curl http://microservices.local/health
curl http://microservices.local/api/tasks
kubectl logs -n microservices-dev deployment/backend
kubectl logs -n microservices-dev deployment/frontend
kubectl rollout restart deployment/backend -n microservices-dev
kubectl port-forward -n microservices-dev svc/backend-service 5000:5000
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

The chart creates a `db-secret` Secret for local development by default.
`database.credentials.password` defaults to `change_me` and should be overridden
for local use. For deployed environments, provision a separate Kubernetes
Secret containing the database password in the release namespace, then specify
its name and key:

```yaml
database:
  existingSecret:
    name: microservices-db-credentials
    key: password
```

Add this configuration to a deployment-specific values file and pass it to
`helm upgrade` after the environment values file. The Secret must exist before
installation. Both PostgreSQL and the backend read its password using
`secretKeyRef`. The backend constructs its connection URL from the database
username, service, port, database name and the password. It accepts
URL-reserved characters in the password without a separately stored connection
URL. Helm does not render or manage a database Secret in this mode.

For an existing installation, use the password already assigned to the database
role when switching to the separately provisioned Secret. PostgreSQL does not
reset that password merely because `POSTGRES_PASSWORD` changes after its data
volume has been initialized. Coordinate password rotation and pod restarts if
needed. The existing GitLab `deploy-helm-dev` job still uses the default and dev
values files. Configure Secret selection before upgrading an initialized
database release that still uses the old password.

## Argo CD

The Argo CD `Application` manifest is located at:

```text
k8s/argocd/application.yaml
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

If the ApplicationSet controller is used and crashes because the CRD is missing, install the ApplicationSet CRD:

```bash
kubectl apply -f https://raw.githubusercontent.com/argoproj-labs/applicationset/v0.4.1/manifests/install.yaml
```

## AWS Infrastructure with Terraform

Terraform code is located in:

```text
terraform/aws
```

Provisioned AWS resources include:

- VPC, public subnets, private subnets, Internet Gateway, and NAT Gateway
- Application Load Balancer
- ECS cluster and ECS Fargate services for frontend and backend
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
- `db_password_secret_arn` for the existing Secrets Manager secret containing the raw password
- `acm_certificate_arn`
- `container_registry_credentials_secret_arn`, if ECS pulls from a private registry

Set `TF_VAR_db_password` in the environment to the same password for RDS. ECS injects the secret into the backend at startup. Protect Terraform state and saved plans because they contain the RDS password.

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

## CI/CD Pipeline

GitHub Actions CI (.github/workflows/ci.yml) validates backend tests, frontend build, Terraform, Helm and Docker builds on every push and pull request; GitLab CI remains the push/deploy pipeline.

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
- `terraform-plan`: manual Terraform plan on `main` when both database variables are set
- `terraform-apply`: manual Terraform apply after plan
- `send-notification`: sends Slack and/or Telegram notifications when variables are configured

Recommended GitLab CI/CD variables:

| Variable | Required | Purpose |
| --- | --- | --- |
| `KUBE_CONFIG` | Required for Helm deploy | Kubernetes config file used by `deploy-helm-dev` |
| `TF_VAR_db_password` | Required for Terraform plan/apply | RDS PostgreSQL password |
| `TF_VAR_db_password_secret_arn` | Required for Terraform plan/apply | Full ARN of the matching database password secret |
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
- Add image vulnerability scanning jobs if required by your delivery process.
- Add automated PostgreSQL backups and test restores.
- Add database replication or use a managed HA database option for production.

## Troubleshooting

| Symptom | Checks |
| --- | --- |
| Backend cannot connect to PostgreSQL | Check `docker compose ps` and `docker compose logs backend db`. Use `db:5432` inside Compose or `localhost:5433` from the host. Confirm the database name and credentials. |
| `/health` returns an error | Check backend logs and PostgreSQL availability; the health endpoint runs a database query. |
| LocalStack S3 requests fail | Check `docker compose logs localstack`, the container's health, and `AWS_ENDPOINT_URL` (`http://localstack:4566` inside Compose). Use the LocalStack authentication token if required by your installation. |
| Frontend cannot reach the API | Check `VITE_API_URL` for local React development, or inspect the Nginx and Kubernetes service/Ingress routing for the container build. |
| Pod reports `ImagePullBackOff` | Check pod events and confirm that the configured image/tag is available to the cluster. Load the local image for Minikube or configure the registry and pull credentials. |
| Backend cannot read database credentials in Kubernetes | For Kustomize, confirm `db-secret` exists in the selected namespace. For Helm, verify the generated Secret or `database.existingSecret` name and key in the release namespace. Preserve the current PostgreSQL role password when reusing an initialized volume, as explained in the Helm deployment section. |
| Ingress host does not resolve | Check `kubectl get ingress` in the intended namespace and map `microservices.local` to the correct reachable ingress address when testing locally. |
| Helm reports an Ingress ownership conflict | Inspect existing resource ownership and release metadata before performing any cluster change. |
| Terraform requires variables | Review `terraform/aws/terraform.tfvars.example` and supply the required image URIs, database password and certificate ARN. Keep actual values outside Git. |

## Monitoring and Logging

The repository contains placeholder Helm charts:

- `helm/monitoring`
- `helm/logging`

Monitoring and centralized logging are not fully implemented yet. Before production, add a real metrics and logging stack such as:

- Prometheus and Grafana for metrics and dashboards
- Loki or ELK/OpenSearch for centralized logs
- Alertmanager or an equivalent alerting path
- Optional distributed tracing such as Jaeger or OpenTelemetry

Example Prometheus/Grafana install:

```bash
helm repo add prometheus-community https://prometheus-community.github.io/helm-charts
helm repo update
helm install prometheus prometheus-community/kube-prometheus-stack -n monitoring --create-namespace
```

Example Loki install:

```bash
helm repo add grafana https://grafana.github.io/helm-charts
helm repo update
helm install loki grafana/loki-stack -n logging --create-namespace
```

## Validation Notes

The previous architecture review found the application design sound for development use:

- Frontend, backend, and database are separated cleanly.
- Kubernetes services and Ingress routing are configured for `/`, `/api`, and `/health`.
- Helm chart rendering and linting were valid during the review.
- CI/CD covered linting, tests, image builds, Helm validation, deployment, and notifications.

Known non-blocking issues from that review:

- Argo CD ApplicationSet requires the ApplicationSet CRD if that controller is enabled.
- `datetime.datetime.utcnow()` in `backend/app.py` should be updated before newer Python migrations.
- Older Ingress annotations should be migrated to `spec.ingressClassName`.
- Monitoring, centralized logging, database backup, TLS, and load testing remain production TODOs.

## Design decisions & trade-offs

- React, Flask and PostgreSQL run as separate application components so each has a clear responsibility and independent image. This adds service discovery, API compatibility and database lifecycle work.
- The earlier CRA-to-Vite migration on React 18 reduced the local audit count from 17 vulnerabilities to zero. The smaller toolchain requires compatible Node.js versions, and the public API URL is baked into the bundle at build time, so a different URL requires rebuilding.
- The frontend uses NGINX and Kubernetes routing exposes the UI and API under one origin. That simplifies browser access, while proxy rules and API paths must stay consistent across local and cluster deployments.
- Kustomize overlays and an alternative Helm deployment provide different ways to reuse Kubernetes configuration. Supporting both requires keeping environment values, selectors and operational instructions aligned.
- GitHub Actions validates changes, while the GitLab pipeline handles image publication and Helm deployment on main with a manual Terraform apply. This preserves a review point for infrastructure changes but requires separate runner and registry configuration.
- PostgreSQL-backed tests and local Compose keep development close to the application database. Running and maintaining the database costs more setup time, and production backup, restore and availability still require validation.

## What I would do next

- Extend the Vitest suite to exercise task creation, updates, deletion and API error states, and recheck dependency audits during updates.
- Test a complete release to an isolated Kubernetes environment with real health, TLS and secret-delivery checks.
- Exercise PostgreSQL backup and restore, then measure request performance and monitoring behavior under load.

## Known TODOs

- Confirm the intended public domain names for dev, staging, and production.
- Confirm the target container registry for non-GitLab deployments.
- Update `ansible/roles/app/vars/main.yml` or the active playbook variables so the project path matches the target host checkout path before using Ansible on another machine.
- Verify ECS can retrieve the database secret and connect to RDS in the target environment.
