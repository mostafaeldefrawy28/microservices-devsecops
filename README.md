# MicroservicesApp

A simple Flask backend and React frontend microservices app with Docker support.

## Project structure

- `backend/` - Flask API, PostgreSQL integration, unit tests
- `frontend/` - React app with Material UI and Axios
- `ansible/` - deployment automation for later stages
- `terraform/aws/` - AWS infrastructure for ECS Fargate, ALB, RDS, S3, and optional EC2
- `docs/aws-runbook.md` - AWS deployment and health-check commands
- `docker-compose.yml` - local container orchestration
- `.gitlab-ci.yml` - GitLab CI pipeline

## Local development

### Start locally with Docker Compose

1. Copy environment file if needed:
   ```bash
   cp .env.example .env
   ```
2. Start services:
   ```bash
   docker compose up --build
   ```
3. Open the app:
   - Frontend: `http://localhost`
     - If port 80 is already busy, this project maps the Docker frontend to `http://localhost:8080`
   - Backend API: `http://localhost:5000/api/tasks`
   - Health check: `http://localhost:5000/health`
   - LocalStack S3 check: `http://localhost:5000/aws/s3/buckets`

### Run backend tests

```bash
cd backend
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
pytest
```

### Run frontend tests

```bash
cd frontend
npm ci
CI=true npm test -- --watchAll=false
```

## GitLab setup (from zero)

1. Create a new project in GitLab.
2. In the project page, copy the repository URL.
3. Initialize the repository locally:
   ```bash
   cd /home/defo/Downloads/microservicesapp-main
   git init
   git branch -M main
   git add .
   git commit -m "Initial project import"
   git remote add origin <YOUR_GITLAB_REPO_URL>
   git push -u origin main
   ```

## CI/CD in GitLab

The repository already includes `.gitlab-ci.yml`.

### What the pipeline does

- `lint-backend` — checks backend Python code with `flake8`
- `test-backend` — runs backend unit tests using PostgreSQL service
- `test-frontend` — installs frontend dependencies and runs React tests
- `terraform-validate` — validates AWS Terraform syntax and provider schema
- `trivy-scan` — scans source, containers/IaC config, and secrets with Trivy
- `kubesec-scan` — scans rendered Kubernetes manifests
- `sonarqube-scan` — runs SonarQube when `SONAR_HOST_URL` and `SONAR_TOKEN` are set
- `build-backend` — builds the backend Docker image
- `build-frontend` — builds the frontend Docker image
- `terraform-plan` — manual AWS infrastructure plan for `main`
- `terraform-apply` — manual AWS infrastructure apply for `main`
- `deploy-app` — optional manual deployment for `main`
- `send-notification` — optional notification stage if Slack/Telegram variables exist

### Recommended GitLab variables

Go to `Settings > CI / CD > Variables` and add:

- `SLACK_WEBHOOK_URL` (optional)
- `TELEGRAM_BOT_TOKEN` (optional)
- `TELEGRAM_CHAT_ID` (optional)
- `AWS_ACCESS_KEY_ID` (for AWS Terraform jobs)
- `AWS_SECRET_ACCESS_KEY` (for AWS Terraform jobs)
- `AWS_DEFAULT_REGION` (for AWS Terraform jobs)
- `TF_VAR_db_password` (sensitive RDS password for Terraform)
- `SONAR_HOST_URL` (optional)
- `SONAR_TOKEN` (optional)

For the GitLab Container Registry, the built-in variables are usually available automatically when using GitLab shared runners.

## AWS Terraform

The AWS infrastructure is in `terraform/aws`.

```bash
cd terraform/aws
cp terraform.tfvars.example terraform.tfvars
terraform init
terraform validate
terraform plan
terraform apply
terraform output
```

See `docs/aws-runbook.md` for ECS, S3, RDS, CloudWatch Logs, and destroy commands.

## Clean up and preparation

The repository is now ready for GitLab import. The following cleanup steps were applied:

- Standardized `.gitignore`
- Simplified `.gitlab-ci.yml` for reliable CI execution
- Replaced placeholder README with project-specific setup guidance

## Next steps

1. Push the repository to GitLab.
2. Open `CI / CD > Pipelines` and verify the first pipeline run.
3. If you want to add Kubernetes deployment later, add a new stage or GitLab environment after the project is imported.
