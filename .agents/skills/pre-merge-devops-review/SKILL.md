---
name: pre-merge-devops-review
description: Pre-merge review for MicroservicesApp changes that touch containers, GitLab CI, Terraform, Helm, Kustomize or the deploy path. Use before opening or updating a merge request, and whenever asked whether a pipeline, image or deployment change is safe. Skip changes that only touch backend or frontend application code with no build, chart or pipeline impact.
---

# Pre-merge DevOps review (MicroservicesApp)

Read-only. Report findings; do not edit files unless the user asks.

## Inputs

`git diff --stat main...HEAD` and `git diff main...HEAD`. Review-worthy paths: `Dockerfile` in `backend/` and `frontend/`, `docker-compose.yml`, `.gitlab-ci.yml`, `.trivyignore`, `helm/`, `k8s/`, `terraform/`, `ansible/`, `localstack/`.

## Step 1: checks you can run here

Run the relevant ones and keep the real output. If a tool is missing, say it did not run.

- `flake8 backend --exclude=venv,__pycache__,*.pyc`
- `cd backend && python3 -m pytest` (needs PostgreSQL; the CI job uses a service container)
- Use the CI Node major within `frontend/package.json`'s `engines.node` range. Run `cd frontend && npm ci && npm test && npm run build` for Vitest and Vite.
- `cd terraform/aws && terraform fmt -check -recursive && terraform init -backend=false && terraform validate`
- `helm lint helm/microservices-app` and `helm template` for each values file
- `kubectl kustomize k8s/overlays/dev` (also `staging`, `production`)

## Step 2: the deploy path, which is the risky part of this repo

- `deploy-helm-dev` still requires `push-backend`, `push-frontend` and `helm-lint`, keeps `allow_failure: false`, and still runs only on `main`.
- No new automatic push or deploy job. `terraform-apply` is still `when: manual` with `needs: [terraform-plan]`.
- The ingress delete step is unchanged. Any new `kubectl delete`, `helm uninstall` or namespace operation is Critical until justified.
- `KUBE_NAMESPACE` still resolves to something explicit. Deploying to `default` is a finding worth raising even though it is the current value.
- Images are referenced by tag, not `:latest`, in Helm values and Kustomize patches.

## Step 3: containers

- Both Dockerfiles still build the app they claim to, and the frontend image still serves through its own `nginx.conf`.
- No secret baked into an image layer: no `COPY .env`, no `ENV` with a password, no token in a build arg.
- `docker-compose.yml` credentials stay placeholders, and the localstack service keeps its healthcheck.
- `localstack/localstack:latest` is the only floating tag allowed; a new one is a finding.

## Step 4: pipeline

- Every job that should block still does: `allow_failure: false`, no `when: never` added to a required job.
- `sonarqube-scan` still guards on both `SONAR_TOKEN` and `SONAR_HOST_URL`.
- The GitLab backend test job still uses the PostgreSQL service defined in `.gitlab-ci.yml` and a real `DATABASE_URL`.
- Cache keys still reference `frontend/package-lock.json`; a cache that no longer keys on the lockfile goes stale silently.
- No credential literal added to `.gitlab-ci.yml`; secrets stay CI variables.

## Step 5: Terraform, Helm, Kustomize

- `terraform fmt` and `validate` pass; no state file, no `.tfvars` with values, no account id committed.
- New AWS resources have a variable and an output where the rest of the module does.
- Helm templates and values agree for all three environments; `helm template` proves it.
- Kustomize overlays still render, and `k8s/argocd/application.yaml` still points at the intended overlay.

## Output

| Severity | Finding | File:line | Why it matters | Suggested fix |

Then one line: `safe to open the PR: yes` or `no`.

Verdict rules: any Critical or High finding means `no`. A check that could not run means `no`, naming the missing tool. Otherwise `yes`, with the list of checks that ran and the ones skipped.
