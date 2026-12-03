output "jenkins_release" {
  description = "Jenkins Helm release name"
  value       = module.jenkins.release_name
}

output "jenkins_namespace" {
  description = "Jenkins Kubernetes namespace"
  value       = module.jenkins.namespace
}

output "jenkins_chart_version" {
  description = "Installed Jenkins chart version"
  value       = module.jenkins.chart_version_installed
}

output "jenkins_public_url" {
  description = "Public HTTP URL for Jenkins; null until the load balancer has an address"
  value       = module.jenkins.public_url
}