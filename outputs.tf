output "eks_primary_cluster_name" {
  description = "Primary EKS cluster name"
  value       = module.eks_primary.cluster_name
}

output "eks_secondary_cluster_name" {
  description = "Secondary EKS cluster name"
  value       = module.eks_secondary.cluster_name
}

output "argocd_server_url_primary" {
  description = "Argo CD server URL for primary cluster"
  value       = "https://${data.kubernetes_service.argocd_server_primary.status.0.load_balancer.0.ingress.0.hostname}"
}

output "argocd_initial_admin_password" {
  description = "The initial Argo CD admin password you provided."
  value       = var.argo_cd_admin_password
  sensitive   = true
}