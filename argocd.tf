# BCrypt hash for the provided Argo CD admin password
resource "bcrypt_hash" "argocd_password" {
  cleartext = var.argo_cd_admin_password
}

# Argo CD for Primary Cluster
resource "helm_release" "argocd_primary" {
  provider         = helm.primary
  name             = "argocd"
  repository       = "https://argoproj.github.io/argo-helm"
  chart            = "argo-cd"
  namespace        = "argocd"
  create_namespace = true
  version          = "5.46.8"

  set {
    name  = "server.service.type"
    value = "LoadBalancer"
  }

  set {
    name  = "configs.secret.argocdServerAdminPassword"
    value = bcrypt_hash.argocd_password.hash
  }

  set {
    name  = "configs.params.server\\.insecure"
    value = "false" # <-- CORRECTED for security
  }

  depends_on = [module.eks_primary]
}

# Get Argo CD server service for outputs
data "kubernetes_service" "argocd_server_primary" {
  provider = kubernetes.primary
  metadata {
    name      = "argocd-server"
    namespace = "argocd"
  }

  depends_on = [helm_release.argocd_primary]
}

# Example Application for Primary Cluster
resource "kubectl_manifest" "argocd_application_primary" {
  provider = kubectl.primary
  yaml_body = <<YAML
apiVersion: argoproj.io/v1alpha1
kind: Application
metadata:
  name: sample-app
  namespace: argocd
spec:
  project: default
  source:
    repoURL: ${var.gitops_repo}
    targetRevision: HEAD
    path: apps/sample-app
  destination:
    server: https://kubernetes.default.svc
    namespace: default
  syncPolicy:
    automated:
      prune: true
      selfHeal: true
    syncOptions:
    - CreateNamespace=true
YAML

  depends_on = [helm_release.argocd_primary]
}