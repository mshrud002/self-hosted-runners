terraform {
  required_providers {
    helm = {
      source  = "hashicorp/helm"
      version = "~> 2.12"
    }
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "~> 2.25"
    }
  }
}

provider "kubernetes" {
  config_path = "~/.kube/config"
}

provider "helm" {
  kubernetes {
    config_path = "~/.kube/config"
  }
}

module "runners" {
  source = "../../"

  enable_github_runner = true
  enable_gitlab_runner = true

  github_config = {
    runner_name  = "github-runner"
    namespace    = "runners"
    labels       = "self-hosted,kubernetes"
    runner_count = 3
    resources = {
      requests = {
        cpu    = "1"
        memory = "1Gi"
      }
      limits = {
        cpu    = "2"
        memory = "4Gi"
      }
    }
  }

  github_runner_registration_token = var.github_token

  gitlab_config = {
    runner_name  = "gitlab-runner"
    namespace    = "runners"
    gitlab_url   = "https://gitlab.com"
    tags         = "self-hosted,kubernetes"
    concurrent   = 10
    run_untagged = true
  }

  gitlab_runner_token = var.gitlab_token
}

variable "github_token" {
  description = "GitHub runner registration token"
  type        = string
  sensitive   = true
}

variable "gitlab_token" {
  description = "GitLab runner registration token"
  type        = string
  sensitive   = true
}
