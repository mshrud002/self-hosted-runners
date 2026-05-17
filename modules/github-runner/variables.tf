variable "runner_name" {
  description = "Name for the GitHub runner deployment"
  type        = string
  default     = "github-runner"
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
  description = "Version of the actions-runner-controller Helm chart"
  type        = string
  default     = null
}

variable "github_url" {
  description = "GitHub server URL (enterprise users should set this)"
  type        = string
  default     = "https://github.com"
}

variable "org" {
  description = "GitHub organization name for the runner (mutually exclusive with repository)"
  type        = string
  default     = null
}

variable "repository" {
  description = "GitHub repository name (org/repo) for the runner (mutually exclusive with org)"
  type        = string
  default     = null
}

variable "labels" {
  description = "Comma-separated labels for the runner"
  type        = string
  default     = "self-hosted,kubernetes"
}

variable "runner_count" {
  description = "Number of runner replicas"
  type        = number
  default     = 1
}

variable "service_account_name" {
  description = "Kubernetes service account name"
  type        = string
  default     = "github-runner-sa"
}

variable "runner_registration_token" {
  description = "GitHub runner registration token"
  type        = string
  default     = null
  sensitive   = true
}

variable "github_app" {
  description = "GitHub App authentication configuration"
  type = object({
    app_id          = string
    installation_id = string
    private_key     = string
  })
  default   = null
  sensitive = true
}

variable "resources" {
  description = "Resource requests and limits for runner pods"
  type = object({
    requests = object({
      cpu    = string
      memory = string
    })
    limits = object({
      cpu    = string
      memory = string
    })
  })
  default = {
    requests = {
      cpu    = "500m"
      memory = "512Mi"
    }
    limits = {
      cpu    = "1000m"
      memory = "1Gi"
    }
  }
}

variable "extra_values" {
  description = "Extra Helm values to pass to the chart"
  type        = any
  default     = {}
}
