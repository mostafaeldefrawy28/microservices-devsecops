# AWS Deployment Runbook

This project can run on AWS with ECS Fargate, an Application Load Balancer, RDS PostgreSQL, S3, and an optional EC2 admin host.

## Prerequisites

- AWS CLI configured with credentials for the target account.
- Terraform `>= 1.6`.
- Backend and frontend images pushed to a registry that ECS can pull from.
- A strong database password stored outside git and a matching Secrets Manager secret in the same account and region.
- If you use a private GitLab registry, create an AWS Secrets Manager secret for ECS repository credentials.

## Local Terraform Workflow

```bash
cd terraform/aws
cp terraform.tfvars.example terraform.tfvars
```

Set the image URIs, ACM certificate ARN and `db_password_secret_arn` in `terraform.tfvars`. Use the full ARN of a dedicated secret containing the raw password as a string, with the default Secrets Manager key. Supply the same password to RDS through `TF_VAR_db_password`. Remove any older `db_password` entry from your local file because it takes precedence over the environment variable.

ECS injects `DATABASE_PASSWORD` from the secret into the backend at task startup. The backend builds its SQLAlchemy URL from the separate connection fields. The backend execution role reads the database secret. The frontend execution role and backend application role do not receive that permission. A customer-managed key requires separate, scoped decrypt permission.

Coordinate a password change with RDS and the secret, then replace the backend tasks to pick up the new value. Protect Terraform state and plan artifacts because RDS still uses the sensitive password input. For existing deployments, review the role and task definition changes and rotate credentials that appeared in older task revisions.

For private non-ECR images, create a secret like this and put its ARN in `container_registry_credentials_secret_arn`:

```bash
aws secretsmanager create-secret \
  --name microservices-app/gitlab-registry \
  --secret-string '{"username":"YOUR_GITLAB_USER","password":"YOUR_GITLAB_TOKEN"}'
```

```bash
terraform init
terraform fmt -recursive
terraform validate
terraform plan
terraform apply
terraform output
```

Destroy when you no longer need the environment:

```bash
terraform destroy
```

## AWS Health Checks

Use Terraform outputs to find names:

```bash
terraform output
```

Then inspect AWS:

```bash
aws ecs list-clusters
aws ecs describe-services --cluster <cluster-name> --services <backend-service-name> <frontend-service-name>
aws s3 ls s3://<bucket-name>
aws rds describe-db-instances
aws logs tail /ecs/backend --follow
aws logs tail /ecs/frontend --follow
```

Application checks:

```bash
curl https://<certificate-domain>/
curl https://<certificate-domain>/health
curl https://<certificate-domain>/api/tasks
curl https://<certificate-domain>/aws/s3/buckets
```

## GitLab CI/CD Variables

Add these in `Settings > CI/CD > Variables`:

- `AWS_ACCESS_KEY_ID`
- `AWS_SECRET_ACCESS_KEY`
- `AWS_DEFAULT_REGION`
- `TF_VAR_db_password`
- `TF_VAR_db_password_secret_arn`
- `SONAR_HOST_URL` and `SONAR_TOKEN` for SonarQube, optional

The Terraform plan and apply jobs are manual on `main`. Review the plan artifact before applying.

## Notes

- Point the certificate domain at the ALB. The HTTP listener redirects requests to HTTPS on port `443`.
- RDS runs privately and is reachable only from ECS tasks.
- ECS tasks run in private subnets and use a NAT gateway for image pulls and outbound AWS API calls.
- `terraform.tfvars` and Terraform state files are ignored by git because they can contain secrets.
