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

provider "helm" {
  kubernetes {
    config_path = pathexpand(var.kubeconfig_path)
  }
}

provider "kubernetes" {
  config_path = pathexpand(var.kubeconfig_path)
}

# Deploy Jenkins CI via Helm using our custom Terraform module
module "jenkins" {
  source           = "../modules/jenkins"
  namespace        = var.jenkins_namespace
  create_namespace = true
  release_name     = "jenkins"
  values_file_path = var.jenkins_values_file
}