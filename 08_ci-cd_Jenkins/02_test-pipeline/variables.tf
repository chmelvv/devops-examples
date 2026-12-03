# Path to kubeconfig file (uses default ~/.kube/config when empty)
variable "kubeconfig_path" {
  description = "Path to kubeconfig file"
  type        = string
  default     = "~/.kube/config"
}

variable "jenkins_namespace" {
  description = "Kubernetes namespace for Jenkins"
  type        = string
  default     = "jenkins"
}

# Path to your Jenkins Helm values file
variable "jenkins_values_file" {
  description = "Path to jenkins-values.yaml"
  type        = string
  default     = "../jenkins-chart/jenkins-values.yaml"
}