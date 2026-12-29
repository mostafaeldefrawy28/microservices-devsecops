# AGENTS.md

## What this repository is

MicroservicesApp: a task-management demo with a React 19 (Vite) frontend, a Flask + SQLAlchemy backend and PostgreSQL, wrapped in a full delivery path: Docker Compose locally, Kustomize (`k8s/base` plus `dev`, `staging`, `production` overlays), Helm charts (`helm/microservices-app`, `helm/logging`, `helm/monitoring`), an Argo CD application (`k8s/argocd/application.yaml`), Terraform for AWS ECS/RDS/ALB/S3/KMS (`terraform/aws`), an Ansible deploy role, and LocalStack for offline AWS.

## Hard rules

- In GitLab, keep `push-backend` and `push-frontend` restricted to `main` with the existing `$CI_COMMIT_REF_SLUG` and `:latest` tags. Keep `deploy-helm-dev` on `main` with `allow_failure: false` and its dependencies on both pushes and `helm-lint`. Do not widen these rules or add a push or deploy job without an explicit rule.
- Keep `terraform-plan` and `terraform-apply` manual and restricted to `main` with `TF_VAR_db_password` set. Keep `terraform-apply` behind `needs: [terraform-plan]`.
- Keep placeholders in `docker-compose.yml`, CI test jobs and `terraform/aws/terraform.tfvars.example`. Never commit real credentials, `.env` or a `.tfvars` that has values.
- Reference GitLab CI variables for `KUBE_CONFIG`, `TF_VAR_db_password`, `SONAR_TOKEN`, `SONAR_HOST_URL` and `TELEGRAM_BOT_TOKEN`. Provide `LOCALSTACK_AUTH_TOKEN` through the local Compose environment. Do not inline secrets.
- Do not add `kubectl delete` of shared resources to a deploy job. `deploy-helm-dev` already deletes the `microservices-app-ingress` before upgrading; deleting a namespace, PVC or database there is a finding, not a cleanup.
- `k8s/base` holds the resources patched by the overlays. Review changes to `k8s/argocd/application.yaml` as deployment changes. It points to `helm/microservices-app` at GitHub `HEAD`.

## Commands

- Local stack: `docker compose up -d` (localstack, db, backend, frontend)
- Backend tests: `cd backend && python3 -m pytest` against PostgreSQL; lint from the repository root: `flake8 backend --exclude=venv,__pycache__,*.pyc`
- Frontend: use the CI Node major within the `engines.node` range in `frontend/package.json`. Run `cd frontend && npm ci`, then `npm test` (Vitest) and `npm run build`.
- Keep `ajv` as a direct frontend dependency. Preserve its declared range in `frontend/package.json` and keep the Vite toolchain and lockfile aligned.
- Terraform: `cd terraform/aws && terraform fmt -check -recursive && terraform init -backend=false && terraform validate`
- Helm: `helm lint helm/microservices-app`; render before claiming a change works: `helm template microservices-app helm/microservices-app -f helm/microservices-app/values-dev.yaml`
- Kustomize: `kubectl kustomize k8s/overlays/dev` (and `staging`, `production`)

## CI and local checks

GitHub Actions (`.github/workflows/ci.yml`) validates pull requests and pushes to `main`. The `backend` job runs `flake8 backend --max-line-length=120` and `pytest backend/tests -q` with PostgreSQL. The `frontend` job tests and builds on the Node version set by `actions/setup-node`. The `validate` job checks Terraform, lints and renders Helm, and builds both Docker images. Run the local Terraform format check separately because this workflow tolerates formatting failures.

GitLab CI (`.gitlab-ci.yml`) handles image publication and the development Helm deployment in addition to validation.

| Job | Reproduce locally |
| --- | --- |
| `lint-backend` | `flake8 backend --exclude=venv,__pycache__,*.pyc` |
| `test-backend` | `cd backend && python3 -m pytest` against a real PostgreSQL, the way the job uses a `postgres:15-alpine` service |
| `test-frontend` | `cd frontend && npm ci && npm test && npm run build` |
| `terraform-validate` | the Terraform commands above, run inside `terraform/aws` |
| `terraform-plan`, `terraform-apply` | manual and credentialed; do not run them locally without the user's explicit go-ahead |
| `sonarqube-scan` | needs `SONAR_TOKEN` and `SONAR_HOST_URL`; skipped when either is missing |
| `build-backend`, `build-frontend`, `push-*`, `helm-lint`, `deploy-helm-dev` | see the job bodies in `.gitlab-ci.yml`; the deploy needs a real cluster and `KUBE_CONFIG` |

## Code Review Rules

- Never publish images on merge request pipelines or introduce new floating image tags.
- New Terraform resources need a variable; secrets stay variables without a default, and non-secret values may default.
- Helm value changes must keep `values-dev.yaml`, `values-staging.yaml` and `values-prod.yaml` in step with the template keys. Render all three.
- Backend tests keep using PostgreSQL. Swapping to SQLite hides the Postgres-specific SQL that breaks in the container.

## Before opening a pull or merge request

Run `$pre-merge-devops-review` for changes within its scope. Use the Vite commands above for frontend checks.
