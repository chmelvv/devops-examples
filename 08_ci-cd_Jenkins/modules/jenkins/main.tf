terraform {
  required_version = ">= 1.6.0"

  required_providers {
    helm = {
      source  = "hashicorp/helm"
      version = "~> 2.12"
    }
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "~> 2.0"
    }
  }
}

# Install Jenkins CI into Kubernetes using the official Helm chart and values file
resource "helm_release" "jenkins" {
  name             = var.release_name
  repository       = var.chart_repository
  chart            = var.chart_name
  version          = var.chart_version != "" ? var.chart_version : null
  namespace        = var.namespace
  create_namespace = var.create_namespace
  wait             = var.wait_for_deploy
  timeout          = var.timeout_seconds

  values = concat(
    [
      yamlencode({
        persistence = {
          enabled      = var.persistence_enabled
          storageClass = var.persistence_storage_class
          size         = var.persistence_size
        }
      })
    ],
    var.values_file_path != "" ? [file(var.values_file_path)] : []
  )
}

data "kubernetes_service_v1" "jenkins" {
  metadata {
    name      = var.release_name
    namespace = var.namespace
  }

  depends_on = [helm_release.jenkins]
}