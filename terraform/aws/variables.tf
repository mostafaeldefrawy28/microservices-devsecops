variable "project_name" {
  description = "Short name used to prefix AWS resources."
  type        = string
  default     = "microservices-app"
}

variable "environment" {
  description = "Deployment environment name."
  type        = string
  default     = "dev"
}

variable "aws_region" {
  description = "AWS region to deploy into."
  type        = string
  default     = "us-east-1"
}

variable "vpc_cidr" {
  description = "CIDR block for the application VPC."
  type        = string
  default     = "10.40.0.0/16"
}

variable "availability_zones" {
  description = "Availability zones to use. Leave empty to use the first two available AZs in the region."
  type        = list(string)
  default     = []
}

variable "backend_image" {
  description = "Backend container image URI, for example an ECR or GitLab registry image."
  type        = string
}

variable "frontend_image" {
  description = "Frontend container image URI, for example an ECR or GitLab registry image."
  type        = string
}

variable "container_registry_credentials_secret_arn" {
  description = "Optional Secrets Manager secret ARN for private registry credentials used by ECS repositoryCredentials."
  type        = string
  default     = null
}

variable "backend_desired_count" {
  description = "Number of backend ECS tasks."
  type        = number
  default     = 1
}

variable "frontend_desired_count" {
  description = "Number of frontend ECS tasks."
  type        = number
  default     = 1
}

variable "backend_cpu" {
  description = "Backend Fargate CPU units."
  type        = number
  default     = 512
}

variable "backend_memory" {
  description = "Backend Fargate memory in MiB."
  type        = number
  default     = 1024
}

variable "frontend_cpu" {
  description = "Frontend Fargate CPU units."
  type        = number
  default     = 256
}

variable "frontend_memory" {
  description = "Frontend Fargate memory in MiB."
  type        = number
  default     = 512
}

variable "db_name" {
  description = "Initial PostgreSQL database name."
  type        = string
  default     = "microservices_db"
}

variable "db_username" {
  description = "PostgreSQL admin username."
  type        = string
  default     = "postgres"
}

variable "db_password" {
  description = "PostgreSQL admin password for RDS. Must match the existing database secret."
  type        = string
  sensitive   = true
}

variable "db_password_secret_arn" {
  description = "Full ARN of an existing Secrets Manager secret containing the raw PostgreSQL password."
  type        = string

  validation {
    condition     = can(regex("^arn:aws(-[a-z0-9-]+)?:secretsmanager:[a-z0-9-]+:[0-9]{12}:secret:[a-zA-Z0-9/_+=.@-]+-[a-zA-Z0-9]{6}$", var.db_password_secret_arn))
    error_message = "Provide a complete Secrets Manager secret ARN without wildcards or a JSON key suffix."
  }
}

variable "db_instance_class" {
  description = "RDS instance class."
  type        = string
  default     = "db.t4g.micro"
}

variable "db_allocated_storage" {
  description = "RDS allocated storage in GiB."
  type        = number
  default     = 20
}

variable "allowed_http_cidrs" {
  description = "CIDR ranges allowed to reach the public ALB."
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

variable "acm_certificate_arn" {
  description = "ARN of the ACM certificate for the HTTPS ALB listener."
  type        = string
}

variable "enable_ec2_admin_host" {
  description = "Whether to create a small EC2 admin host in a public subnet."
  type        = bool
  default     = false
}

variable "ec2_key_name" {
  description = "Existing EC2 key pair name for the optional admin host."
  type        = string
  default     = null
}

variable "admin_ssh_cidr" {
  description = "CIDR range allowed to SSH to the optional EC2 admin host."
  type        = string
  default     = "0.0.0.0/0"
}
