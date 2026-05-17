variable "enable_github_runner" {
  description = "Deploy GitHub Actions runner"
  type        = bool
  default     = true
}

variable "enable_gitlab_runner" {
  description = "Deploy GitLab runner"
  type        = bool
  default     = true
}

variable "github_config" {
  description = "GitHub runner configuration"
  type = object({
    runner_name          = optional(string, "github-runner")
    namespace            = optional(string, "runners")
    create_namespace     = optional(bool, true)
    chart_version        = optional(string, null)
    github_url           = optional(string, "https://github.com")
    org                  = optional(string, null)
    repository           = optional(string, null)
    labels               = optional(string, "self-hosted,kubernetes")
    runner_count         = optional(number, 1)
    service_account_name = optional(string, "github-runner-sa")
    resources = optional(object({
      requests = optional(object({
        cpu    = optional(string, "500m")
        memory = optional(string, "512Mi")
      }), {})
      limits = optional(object({
        cpu    = optional(string, "1000m")
        memory = optional(string, "1Gi")
      }), {})
    }), {})
    extra_values = optional(any, {})
  })
  default = {}
}

variable "github_runner_registration_token" {
  description = "GitHub runner registration token (mutually exclusive with github_app config)"
  type        = string
  default     = null
  sensitive   = true
}

variable "github_app" {
  description = "GitHub App authentication for runner scale set (ARC)"
  type = object({
    app_id          = string
    installation_id = string
    private_key     = string
  })
  default     = null
  sensitive   = true
}

variable "gitlab_config" {
  description = "GitLab runner configuration"
  type = object({
    runner_name        = optional(string, "gitlab-runner")
    namespace          = optional(string, "runners")
    create_namespace   = optional(bool, true)
    chart_version      = optional(string, null)
    gitlab_url         = optional(string, "https://gitlab.com")
    tags               = optional(string, "self-hosted,kubernetes")
    concurrent         = optional(number, 10)
    executor           = optional(string, "kubernetes")
    service_account    = optional(string, "gitlab-runner-sa")
    run_untagged       = optional(bool, false)
    protected          = optional(bool, false)
    kubernetes_config = optional(object({
      namespace   = optional(string, "runners")
      image       = optional(string, "ubuntu:22.04")
      cpu_limit   = optional(string, "1")
      cpu_request = optional(string, "500m")
      mem_limit   = optional(string, "1Gi")
      mem_request = optional(string, "512Mi")
    }), {})
    extra_values = optional(any, {})
  })
  default = {}
}

variable "gitlab_runner_token" {
  description = "GitLab runner registration token"
  type        = string
  default     = null
  sensitive   = true
}

variable "gitlab_runner_token_secret" {
  description = "Existing Kubernetes secret name containing the GitLab runner registration token"
  type        = string
  default     = null
}

variable "kubernetes_config" {
  description = "Kubernetes provider configuration (leave empty for in-cluster or default kubeconfig)"
  type = object({
    config_path = optional(string, null)
    host        = optional(string, null)
    token       = optional(string, null)
    cluster_ca  = optional(string, null)
  })
  default = {}
}
