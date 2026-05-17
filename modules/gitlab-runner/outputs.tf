output "status" {
  description = "Status of the GitLab runner Helm release"
  value = {
    release = helm_release.gitlab_runner.status
  }
}

output "namespace" {
  description = "The namespace where the runner is deployed"
  value = local.namespace
}

output "service_account" {
  description = "The service account created for the runner"
  value = kubernetes_service_account.runner.metadata[0].name
}
