output "github_runner_status" {
  description = "GitHub runner deployment status"
  value       = var.enable_github_runner ? module.github_runner[0].status : null
}

output "github_runner_namespace" {
  description = "Namespace where GitHub runner is deployed"
  value       = var.enable_github_runner ? module.github_runner[0].namespace : null
}

output "gitlab_runner_status" {
  description = "GitLab runner deployment status"
  value       = var.enable_gitlab_runner ? module.gitlab_runner[0].status : null
}

output "gitlab_runner_namespace" {
  description = "Namespace where GitLab runner is deployed"
  value       = var.enable_gitlab_runner ? module.gitlab_runner[0].namespace : null
}
