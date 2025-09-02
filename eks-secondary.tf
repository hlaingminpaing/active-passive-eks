module "eks_secondary" {
  source  = "terraform-aws-modules/eks/aws"
  version = "~> 19.0"
  providers = {
    aws = aws.secondary
  }

  cluster_name    = var.cluster_secondary_name
  cluster_version = "1.32"

  vpc_id     = module.vpc_secondary.vpc_id
  subnet_ids = module.vpc_secondary.private_subnets # <-- CORRECTED

  # EKS Managed Node Group (smaller for DR)
  eks_managed_node_groups = {
    general = {
      desired_size   = 1
      min_size       = 0
      max_size       = 2
      instance_types = ["t3.small"]
      capacity_type  = "ON_DEMAND"
    }
  }

  # EKS Managed Add-ons with IRSA
  enable_irsa = true

  eks_managed_addons = {
    coredns = {
      most_recent = true
    }
    vpc-cni = {
      most_recent = true
    }
    kube-proxy = {
      most_recent = true
    }
    aws-ebs-csi-driver = {
      most_recent = true
    }
  }

  tags = {
    Environment = var.environment
    Region      = var.secondary_region
  }
}