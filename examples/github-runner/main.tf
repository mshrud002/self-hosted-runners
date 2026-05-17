module "github_runner" {
  source = "../../modules/github-runner"

  runner_name              = "my-github-runner"
  namespace                = "github-runners"
  org                      = "my-organization"
  labels                   = "self-hosted,kubernetes,prod"
  runner_count             = 2
  runner_registration_token = var.github_token

  resources = {
    requests = {
      cpu    = "500m"
      memory = "512Mi"
    }
    limits = {
      cpu    = "2"
      memory = "4Gi"
    }
  }
}

variable "github_token" {
  description = "GitHub runner registration token"
  type        = string
  sensitive   = true
}
