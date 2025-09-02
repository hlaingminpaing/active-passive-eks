variable "aws_account_id" {
  description = "AWS Account ID"
  type        = string
}

variable "primary_region" {
  description = "Primary region for EKS cluster"
  type        = string
  default     = "ap-southeast-1"
}

variable "secondary_region" {
  description = "Secondary region for EKS cluster"
  type        = string
  default     = "ap-southeast-7"
}

variable "domain" {
  description = "Domain name for Route53"
  type        = string
}

variable "hosted_zone_id" {
  description = "Route53 Hosted Zone ID"
  type        = string
}

variable "cluster_primary_name" {
  description = "Name of the primary EKS cluster"
  type        = string
  default     = "eks-primary"
}

variable "cluster_secondary_name" {
  description = "Name of the secondary EKS cluster"
  type        = string
  default     = "eks-secondary"
}

variable "gitops_repo" {
  description = "GitOps repository URL"
  type        = string
  default     = "https://github.com/hlaingminpaing/gitops.git"
}

variable "environment" {
  description = "Environment name"
  type        = string
  default     = "production"
}

variable "argo_cd_admin_password" {
  description = "Argo CD admin password. Must be set at runtime."
  type        = string
  sensitive   = true
  # REMOVED default = "admin123" for security.
}