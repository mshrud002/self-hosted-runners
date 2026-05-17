locals {
  kube_config = {
    config_path = try(var.kubernetes_config.config_path, "~/.kube/config")
    host        = try(var.kubernetes_config.host, null)
    token       = try(var.kubernetes_config.token, null)
    cluster_ca  = try(var.kubernetes_config.cluster_ca, null)
  }

  use_kubeconfig = local.kube_config.host == null
}

provider "kubernetes" {
  config_path    = local.use_kubeconfig ? local.kube_config.config_path : null
  host           = local.kube_config.host
  token          = local.kube_config.token
  cluster_ca_certificate = local.kube_config.cluster_ca != null ? base64decode(local.kube_config.cluster_ca) : null
}

provider "helm" {
  kubernetes {
    config_path    = local.use_kubeconfig ? local.kube_config.config_path : null
    host           = local.kube_config.host
    token          = local.kube_config.token
    cluster_ca_certificate = local.kube_config.cluster_ca != null ? base64decode(local.kube_config.cluster_ca) : null
  }
}

module "github_runner" {
  count   = var.enable_github_runner ? 1 : 0
  source  = "./modules/github-runner"

  runner_name              = var.github_config.runner_name
  namespace                = var.github_config.namespace
  create_namespace         = var.github_config.create_namespace
  chart_version            = var.github_config.chart_version
  github_url               = var.github_config.github_url
  org                      = var.github_config.org
  repository               = var.github_config.repository
  labels                   = var.github_config.labels
  runner_count             = var.github_config.runner_count
  service_account_name     = var.github_config.service_account_name
  runner_registration_token = var.github_runner_registration_token
  github_app               = var.github_app
  resources                = var.github_config.resources
  extra_values             = var.github_config.extra_values
}

module "gitlab_runner" {
  count   = var.enable_gitlab_runner ? 1 : 0
  source  = "./modules/gitlab-runner"

  runner_name              = var.gitlab_config.runner_name
  namespace                = var.gitlab_config.namespace
  create_namespace         = var.gitlab_config.create_namespace
  chart_version            = var.gitlab_config.chart_version
  gitlab_url               = var.gitlab_config.gitlab_url
  tags                     = var.gitlab_config.tags
  concurrent               = var.gitlab_config.concurrent
  executor                 = var.gitlab_config.executor
  service_account          = var.gitlab_config.service_account
  run_untagged             = var.gitlab_config.run_untagged
  protected                = var.gitlab_config.protected
  kubernetes_config        = var.gitlab_config.kubernetes_config
  runner_token             = var.gitlab_runner_token
  runner_token_secret      = var.gitlab_runner_token_secret
  extra_values             = var.gitlab_config.extra_values
}
