module "gitlab_runner" {
  source = "../../modules/gitlab-runner"

  runner_name  = "my-gitlab-runner"
  namespace    = "gitlab-runners"
  gitlab_url   = "https://gitlab.com"
  tags         = "self-hosted,kubernetes,prod"
  concurrent   = 20
  runner_token = var.gitlab_token

  kubernetes_config = {
    namespace   = "gitlab-job-pods"
    image       = "ubuntu:22.04"
    cpu_limit   = "2"
    cpu_request = "500m"
    mem_limit   = "4Gi"
    mem_request = "512Mi"
  }
}

variable "gitlab_token" {
  description = "GitLab runner registration token"
  type        = string
  sensitive   = true
}
