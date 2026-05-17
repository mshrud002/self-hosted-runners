variable "runner_name" {
  description = "Name for the GitLab runner deployment"
  type        = string
  default     = "gitlab-runner"
}

variable "namespace" {
  description = "Kubernetes namespace for the runner"
  type        = string
  default     = "runners"
}

variable "create_namespace" {
  description = "Create the Kubernetes namespace"
  type        = bool
  default     = true
}

variable "chart_version" {
  description = "Version of the GitLab runner Helm chart"
  type        = string
  default     = null
}

variable "gitlab_url" {
  description = "GitLab server URL"
  type        = string
  default     = "https://gitlab.com"
}

variable "tags" {
  description = "Comma-separated tags for the runner"
  type        = string
  default     = "self-hosted,kubernetes"
}

variable "concurrent" {
  description = "Maximum number of concurrent jobs"
  type        = number
  default     = 10
}

variable "executor" {
  description = "Runner executor type (kubernetes, docker, etc.)"
  type        = string
  default     = "kubernetes"
}

variable "service_account" {
  description = "Kubernetes service account name"
  type        = string
  default     = "gitlab-runner-sa"
}

variable "run_untagged" {
  description = "Run untagged jobs"
  type        = bool
  default     = false
}

variable "protected" {
  description = "Runner is protected"
  type        = bool
  default     = false
}

variable "kubernetes_config" {
  description = "Kubernetes executor configuration"
  type = object({
    namespace   = string
    image       = string
    cpu_limit   = string
    cpu_request = string
    mem_limit   = string
    mem_request = string
  })
  default = {
    namespace   = "runners"
    image       = "ubuntu:22.04"
    cpu_limit   = "1"
    cpu_request = "500m"
    mem_limit   = "1Gi"
    mem_request = "512Mi"
  }
}

variable "runner_token" {
  description = "GitLab runner registration token"
  type        = string
  default     = null
  sensitive   = true
}

variable "runner_token_secret" {
  description = "Existing Kubernetes secret name containing the runner registration token"
  type        = string
  default     = null
}

variable "extra_values" {
  description = "Extra Helm values to pass to the chart"
  type        = any
  default     = {}
}
