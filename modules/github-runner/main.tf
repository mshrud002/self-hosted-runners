resource "kubernetes_namespace" "this" {
  count = var.create_namespace ? 1 : 0

  metadata {
    name = var.namespace
    labels = {
      "app.kubernetes.io/managed-by" = "terraform"
      "app.kubernetes.io/part-of"    = "github-runners"
    }
  }
}

locals {
  namespace         = try(kubernetes_namespace.this[0].metadata[0].name, var.namespace)
  auth_secret_name  = "${var.runner_name}-auth"
  use_github_app    = var.github_app != null
  use_token         = var.runner_registration_token != null && var.github_app == null
}

resource "kubernetes_secret" "runner_auth" {
  count = local.use_token ? 1 : 0

  metadata {
    name      = local.auth_secret_name
    namespace = local.namespace
    labels = {
      "app.kubernetes.io/managed-by" = "terraform"
      "app.kubernetes.io/part-of"    = "github-runners"
    }
  }

  data = {
    GITHUB_TOKEN = var.runner_registration_token
  }

  type = "Opaque"
}

resource "kubernetes_service_account" "runner" {
  metadata {
    name      = var.service_account_name
    namespace = local.namespace
    labels = {
      "app.kubernetes.io/managed-by" = "terraform"
      "app.kubernetes.io/part-of"    = "github-runners"
    }
  }
}

resource "helm_release" "this" {
  name            = var.runner_name
  repository      = "https://actions-runner-controller.github.io/actions-runner-controller"
  chart           = "actions-runner-controller"
  namespace       = local.namespace
  version         = var.chart_version
  create_namespace = !var.create_namespace

  set {
    name  = "authSecret.create"
    value = "true"
  }

  dynamic "set" {
    for_each = var.github_app != null ? {
      app_id          = var.github_app.app_id
      installation_id = var.github_app.installation_id
    } : {}

    content {
      name  = "githubApps[0].${set.key}"
      value = set.value
    }
  }

  dynamic "set" {
    for_each = var.github_app != null ? {
      "githubApps[0].privateKey" = var.github_app.private_key
    } : {}

    content {
      name  = set.key
      value = set.value
      type  = "string"
    }
  }

  values = [
    yamlencode({
      runnerDeployment = {
        enabled = true
        spec = {
          replicas = var.runner_count
          template = {
            spec = {
              serviceAccountName = var.service_account_name
              repository         = var.repository
              org                = var.org
              labels             = split(",", var.labels)
              githubServerURL    = var.github_url
              env = concat(
                local.use_token ? [
                  {
                    name = "GITHUB_TOKEN"
                    valueFrom = {
                      secretKeyRef = {
                        name = local.auth_secret_name
                        key  = "GITHUB_TOKEN"
                      }
                    }
                  }
                ] : [],
                [
                  {
                    name  = "ACTIONS_RUNNER_HOOK_JOB_STARTED"
                    value = "echo 'Job started'"
                  }
                ]
              )
              resources = var.resources != null ? {
                requests = var.resources.requests
                limits   = var.resources.limits
              } : null
            }
          }
        }
      }
    }),
    yamlencode(var.extra_values)
  ]
}
