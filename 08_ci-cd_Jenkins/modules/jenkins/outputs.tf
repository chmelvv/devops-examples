output "release_name" {
  description = "Deployed Helm release name"
  value       = helm_release.jenkins.name
}

output "namespace" {
  description = "Kubernetes namespace of the Jenkins release"
  value       = helm_release.jenkins.namespace
}

output "chart_version_installed" {
  description = "Installed version of the Jenkins Helm chart"
  value       = helm_release.jenkins.version
}

output "status" {
  description = "Helm release status"
  value       = helm_release.jenkins.status
}

output "public_url" {
  description = "Public HTTP URL for Jenkins; null until the load balancer has an address"
  value = try(
    "http://${coalesce(
      data.kubernetes_service_v1.jenkins.status[0].load_balancer[0].ingress[0].hostname,
      data.kubernetes_service_v1.jenkins.status[0].load_balancer[0].ingress[0].ip
    )}:${data.kubernetes_service_v1.jenkins.spec[0].port[0].port}",
    null
  )
}