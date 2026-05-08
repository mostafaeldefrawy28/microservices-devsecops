# AWS Deployment Runbook

This project can run on AWS with ECS Fargate, an Application Load Balancer, RDS PostgreSQL, S3, and an optional EC2 admin host.

## Prerequisites

- AWS CLI configured with credentials for the target account.
- Terraform `>= 1.6`.
- Backend and frontend images pushed to a registry that ECS can pull from.
- A strong database password stored outside git.
- If you use a private GitLab registry, create an AWS Secrets Manager secret for ECS repository credentials.

## Local Terraform Workflow

```bash
cd terraform/aws
cp terraform.tfvars.example terraform.tfvars
```

Edit `terraform.tfvars` with real image URIs and a strong `db_password`.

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
curl http://<alb-dns-name>/
curl http://<alb-dns-name>/health
curl http://<alb-dns-name>/api/tasks
curl http://<alb-dns-name>/aws/s3/buckets
```

## GitLab CI/CD Variables

Add these in `Settings > CI/CD > Variables`:

- `AWS_ACCESS_KEY_ID`
- `AWS_SECRET_ACCESS_KEY`
- `AWS_DEFAULT_REGION`
- `TF_VAR_db_password`
- `SONAR_HOST_URL` and `SONAR_TOKEN` for SonarQube, optional

The Terraform plan and apply jobs are manual on `main`. Review the plan artifact before applying.

## Notes

- The public ALB listens on HTTP port `80`. Add HTTPS with ACM and a `443` listener before using this for production traffic.
- RDS runs privately and is reachable only from ECS tasks.
- ECS tasks run in private subnets and use a NAT gateway for image pulls and outbound AWS API calls.
- `terraform.tfvars` and Terraform state files are ignored by git because they can contain secrets.
