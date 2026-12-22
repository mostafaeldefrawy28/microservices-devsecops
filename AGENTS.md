# AGENTS.md

## What this repository is

MicroservicesApp: a task-management demo with a React (create-react-app) frontend, a Flask + SQLAlchemy backend and PostgreSQL, wrapped in a full delivery path: Docker Compose locally, Kustomize (`k8s/base` plus `dev`, `staging`, `production` overlays), Helm charts (`helm/microservices-app`, `helm/logging`, `helm/monitoring`), an Argo CD application (`k8s/argocd/application.yaml`), Terraform for AWS ECS/RDS/ALB/S3/KMS (`terraform/aws`), an Ansible deploy role, and LocalStack for offline AWS. CI is GitLab CI and it is not validation-only: it builds images, pushes them and deploys with Helm.

## Hard rules

- Pushing and deploying are part of this pipeline by design: `push-backend` and `push-frontend` tag both `$CI_COMMIT_REF_SLUG` and `:latest`, and `deploy-helm-dev` runs on every `main` pipeline with `allow_failure: false`. Treat that as the production boundary. Do not add another job that pushes or deploys without an explicit rule, and do not widen an existing one.
- `terraform-apply` stays manual and stays behind `needs: [terraform-plan]`. It currently runs only on `main` when `TF_VAR_db_password` exists, with `when: manual`. Never make it automatic.
- Every credential in the repo is a local placeholder: `postgres`/`password` in `docker-compose.yml` and the CI test jobs, `change_me` in the example tfvars. Never replace one with a real value, and never commit `.env` or a `.tfvars` that has values.
- Secrets come from CI variables only: `KUBE_CONFIG`, `TF_VAR_db_password`, `SONAR_TOKEN`, `SONAR_HOST_URL`, `LOCALSTACK_AUTH_TOKEN`, `TELEGRAM_BOT_TOKEN`. Reference them; do not inline them.
- Do not add `kubectl delete` of shared resources to a deploy job. `deploy-helm-dev` already deletes the `microservices-app-ingress` before upgrading; deleting a namespace, PVC or database there is a finding, not a cleanup.
- `k8s/base` holds the real resources and the overlays patch them. `k8s/argocd/application.yaml` decides what Argo CD syncs, so changing that path changes production.

## Commands

- Local stack: `docker compose up -d` (localstack, postgres, backend, frontend)
- Backend tests: `cd backend && python3 -m pytest`; lint: `flake8 backend --exclude=venv,__pycache__,*.pyc`
- Frontend: `cd frontend && npm install --legacy-peer-deps`, then `CI=true npm test -- --watchAll=false` and `npm run build`
- Note: ajv ^8.12.0 is a direct frontend dependency on purpose (react-scripts 5 hoisting bug); do not remove it.
- Terraform: `cd terraform/aws && terraform fmt -check -recursive && terraform init -backend=false && terraform validate`
- Helm: `helm lint helm/microservices-app`; render before claiming a change works: `helm template microservices-app helm/microservices-app -f helm/microservices-app/values-dev.yaml`
- Kustomize: `kubectl kustomize k8s/overlays/dev` (and `staging`, `production`)

## CI: what runs, and the local command for each

| Job | Reproduce locally |
| --- | --- |
| `lint-backend` | `flake8 backend --exclude=venv,__pycache__,*.pyc` |
| `test-backend` | `cd backend && python3 -m pytest` against a real PostgreSQL, the way the job uses a `postgres:15-alpine` service |
| `test-frontend` | `cd frontend && npm install --legacy-peer-deps && CI=true npm test -- --watchAll=false` |
| `terraform-validate` | the four Terraform commands above, run inside `terraform/aws` |
| `terraform-plan`, `terraform-apply` | manual and credentialed; do not run them locally without the user's explicit go-ahead |
| `sonarqube-scan` | needs `SONAR_TOKEN` and `SONAR_HOST_URL`; skipped when either is missing |
| `build-backend`, `build-frontend`, `push-*`, `helm-lint`, `deploy-helm-dev` | see the job bodies in `.gitlab-ci.yml`; the deploy needs a real cluster and `KUBE_CONFIG` |

## Code Review Rules

- A job that pushes an image must not introduce a new floating tag beyond the existing `:latest` convention, and must not run on merge request pipelines.
- `deploy-helm-dev` keeps `allow_failure: false` and its `main`-only rule. Changing either changes who can ship.
- New Terraform resources need a variable; secrets stay variables without a default, and non-secret values may default.
- Helm value changes must keep `values-dev.yaml`, `values-staging.yaml` and `values-prod.yaml` in step with the template keys. Render all three.
- Backend tests keep using PostgreSQL. Swapping to SQLite hides the Postgres-specific SQL that breaks in the container.
- `localstack/localstack:latest` in `docker-compose.yml` is the one floating tag already present. Do not add more.

## Before opening a merge request

Run `$pre-merge-devops-review`.
