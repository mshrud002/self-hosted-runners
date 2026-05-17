output "status" {
  description = "Status of the GitHub runner Helm release"
  value = {
    release = helm_release.this.status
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
