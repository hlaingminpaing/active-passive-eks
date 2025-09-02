# Default AWS provider for primary region
provider "aws" {
  region = var.primary_region
}

# AWS provider for secondary region
provider "aws" {
  alias  = "secondary"
  region = var.secondary_region
}

# Kubernetes provider for primary cluster
provider "kubernetes" {
  alias = "primary"

  host                   = module.eks_primary.cluster_endpoint
  cluster_ca_certificate = base64decode(module.eks_primary.cluster_certificate_authority_data)
  exec {
    api_version = "client.authentication.k8s.io/v1beta1"
    command     = "aws"
    args        = ["eks", "get-token", "--cluster-name", module.eks_primary.cluster_name]
  }
}

# Kubernetes provider for secondary cluster
provider "kubernetes" {
  alias = "secondary"

  host                   = module.eks_secondary.cluster_endpoint
  cluster_ca_certificate = base64decode(module.eks_secondary.cluster_certificate_authority_data)
  exec {
    api_version = "client.authentication.k8s.io/v1beta1"
    command     = "aws"
    args        = ["eks", "get-token", "--cluster-name", module.eks_secondary.cluster_name, "--region", var.secondary_region]
  }
}

# Helm provider for primary cluster
provider "helm" {
  alias = "primary"

  kubernetes {
    host                   = module.eks_primary.cluster_endpoint
    cluster_ca_certificate = base64decode(module.eks_primary.cluster_certificate_authority_data)
    exec {
      api_version = "client.authentication.k8s.io/v1beta1"
      command     = "aws"
      args        = ["eks", "get-token", "--cluster-name", module.eks_primary.cluster_name]
    }
  }
}

# Helm provider for secondary cluster
provider "helm" {
  alias = "secondary"

  kubernetes {
    host                   = module.eks_secondary.cluster_endpoint
    cluster_ca_certificate = base64decode(module.eks_secondary.cluster_certificate_authority_data)
    exec {
      api_version = "client.authentication.k8s.io/v1beta1"
      command     = "aws"
      args        = ["eks", "get-token", "--cluster-name", module.eks_secondary.cluster_name, "--region", var.secondary_region]
    }
  }
}

# Kubectl provider for primary cluster
provider "kubectl" {
  alias = "primary"

  host                   = module.eks_primary.cluster_endpoint
  cluster_ca_certificate = base64decode(module.eks_primary.cluster_certificate_authority_data)
  load_config_file       = false
  exec {
    api_version = "client.authentication.k8s.io/v1beta1"
    command     = "aws"
    args        = ["eks", "get-token", "--cluster-name", module.eks_primary.cluster_name]
  }
}

# Other providers (no changes)
provider "random" {}
provider "bcrypt" {}