resource "kubernetes_namespace" "this" {
  count = var.create_namespace ? 1 : 0

  metadata {
    name = var.namespace
    labels = {
      "app.kubernetes.io/managed-by" = "terraform"
      "app.kubernetes.io/part-of"    = "gitlab-runners"
    }
  }
}

locals {
  namespace = try(kubernetes_namespace.this[0].metadata[0].name, var.namespace)
}

resource "kubernetes_secret" "runner_token" {
  count = var.runner_token != null ? 1 : 0

  metadata {
    name      = "${var.runner_name}-token"
    namespace = local.namespace
    labels = {
      "app.kubernetes.io/managed-by" = "terraform"
      "app.kubernetes.io/part-of"    = "gitlab-runners"
    }
  }

  data = {
    "runner-registration-token" = var.runner_token
  }

  type = "Opaque"
}

resource "kubernetes_service_account" "runner" {
  metadata {
    name      = var.service_account
    namespace = local.namespace
    labels = {
      "app.kubernetes.io/managed-by" = "terraform"
      "app.kubernetes.io/part-of"    = "gitlab-runners"
    }
  }
}

resource "helm_release" "this" {
  name            = var.runner_name
  repository      = "https://charts.gitlab.io"
  chart           = "gitlab-runner"
  namespace       = local.namespace
  version         = var.chart_version
  create_namespace = !var.create_namespace

  values = [
    yamlencode({
      gitlabUrl = var.gitlab_url
      concurrent = var.concurrent
      checkedOutProjectsWithRefs = true
      rbac = {
        create = true
        serviceAccountName = var.service_account
      }
      runners = {
        config = templatefile("${path.module}/runner-config.tftpl", {
          executor         = var.executor
          gitlab_url       = var.gitlab_url
          tags             = var.tags
          run_untagged     = var.run_untagged
          protected        = var.protected
          kube_namespace   = var.kubernetes_config.namespace
          kube_image       = var.kubernetes_config.image
          kube_cpu_limit   = var.kubernetes_config.cpu_limit
          kube_cpu_request = var.kubernetes_config.cpu_request
          kube_mem_limit   = var.kubernetes_config.mem_limit
          kube_mem_request = var.kubernetes_config.mem_request
        })
        executor = var.executor
        tags     = var.tags
        runUntagged = var.run_untagged
        protected   = var.protected
      }
      nodeSelector = {}
      tolerations  = []
      resources = {
        requests = {
          cpu    = "100m"
          memory = "128Mi"
        }
        limits = {
          cpu    = "300m"
          memory = "256Mi"
        }
      }
    }),
    yamlencode(var.extra_values)
  ]

  dynamic "set" {
    for_each = var.runner_token != null ? {
      "runnerToken" = var.runner_token
    } : {}

    content {
      name  = set.key
      value = set.value
    }
  }

  dynamic "set" {
    for_each = var.runner_token_secret != null ? {
      certs = ""
    } : {}

    content {
      name  = set.key
      value = set.value
    }
  }
}
