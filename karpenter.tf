# IAM role for Karpenter
resource "aws_iam_role" "karpenter_role" {
  name = "karpenter-${var.cluster_primary_name}"
  assume_role_policy = data.aws_iam_policy_document.karpenter_assume_role.json
}

data "aws_iam_policy_document" "karpenter_assume_role" {
  statement {
    actions = ["sts:AssumeRoleWithWebIdentity"]
    principals {
      type        = "Federated"
      identifiers = [module.eks_primary.oidc_provider_arn]
    }
    condition {
      test     = "StringEquals"
      variable = "${replace(module.eks_primary.oidc_provider_url, "https://", "")}:sub"
      values   = ["system:serviceaccount:karpenter:karpenter"]
    }
  }
}

resource "helm_release" "karpenter_primary" {
  provider = helm.primary
  name     = "karpenter"
  repository = "https://charts.karpenter.sh"
  chart    = "karpenter"
  namespace = "karpenter"
  create_namespace = true
}
