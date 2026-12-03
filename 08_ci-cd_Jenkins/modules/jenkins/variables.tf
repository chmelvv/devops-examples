# Target Kubernetes namespace for Jenkins
variable "namespace" {
  description = "Kubernetes namespace where Jenkins will be installed"
  type        = string
  default     = "jenkins"
}

# Create namespace automatically if it does not exist yet
variable "create_namespace" {
  description = "Whether to create the target Kubernetes namespace via Helm"
  type        = bool
  default     = true
}

# Helm release name
variable "release_name" {
  description = "Helm release name for Jenkins"
  type        = string
  default     = "jenkins"
}

# Helm chart repository and name
variable "chart_repository" {
  description = "Helm repository URL for Jenkins"
  type        = string
  default     = "https://charts.jenkins.io"
}

variable "chart_name" {
  description = "Helm chart name"
  type        = string
  default     = "jenkins"
}

variable "chart_version" {
  description = "Optional pinned version of the Jenkins Helm chart (empty = latest)"
  type        = string
  default     = ""
}

# Wait until all Jenkins resources are ready
variable "wait_for_deploy" {
  description = "Wait for Kubernetes resources to become ready during apply"
  type        = bool
  default     = true
}

variable "timeout_seconds" {
  description = "Timeout in seconds for Helm operations"
  type        = number
  default     = 1200
}

variable "values_file_path" {
  description = "Path to the Jenkins Helm values file"
  type        = string
}

variable "persistence_enabled" {
  description = "Enable persistent storage for Jenkins home"
  type        = bool
  default     = true
}

variable "persistence_storage_class" {
  description = "StorageClass name for the Jenkins PersistentVolumeClaim"
  type        = string
  default     = "gp2"
}

variable "persistence_size" {
  description = "Storage size for the Jenkins PersistentVolumeClaim"
  type        = string
  default     = "8Gi"
}