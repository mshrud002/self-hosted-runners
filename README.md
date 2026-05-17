# self-hosted-runners

Deploy GitHub Actions and GitLab CI runners to any Kubernetes cluster using Terraform + Helm.

## Architecture

```mermaid
graph TB
    subgraph "Kubernetes Cluster"
        subgraph "GitHub Runner (ARC)"
            ARC[actions-runner-controller] --> RD[RunnerDeployment]
            RD --> RP1[Runner Pod]
            RD --> RP2[Runner Pod]
        end
        subgraph "GitLab Runner"
            GRC[gitlab-runner] --> CM[ConfigMap]
            GRC --> GRP1[Runner Pod]
            GRC --> GRP2[Runner Pod]
        end
    end

    GH[GitHub] -->|webhook| ARC
    GL[GitLab] -->|webhook| GRC
    TF[Terraform] -->|helm install| ARC
    TF -->|helm install| GRC
```

## How it works

```mermaid
sequenceDiagram
    participant User
    participant TF as Terraform
    participant K8s as Kubernetes
    participant ARC as actions-runner-controller
    participant GL as gitlab-runner

    User->>TF: terraform apply
    TF->>K8s: Create namespace
    TF->>K8s: Create ServiceAccount
    TF->>K8s: helm install actions-runner-controller
    TF->>K8s: helm install gitlab-runner
    K8s->>ARC: Deploy controller
    K8s->>GL: Deploy runner manager
    Note over ARC: Registers runners with GitHub
    Note over GL: Registers runners with GitLab
    ARC-->>User: Ready for jobs
    GL-->>User: Ready for jobs
```

## Prerequisites

- Kubernetes cluster (any distribution: EKS, AKS, GKE, kind, minikube, etc.)
- Terraform >= 1.3
- `kubectl` configured with cluster access
- Helm 3

## Quick Start

```hcl
module "runners" {
  source = "github.com/your-org/self-hosted-runners"

  github_config = {
    org    = "my-org"
    labels = "self-hosted,kubernetes"
  }

  github_runner_registration_token = var.github_token

  gitlab_config = {
    gitlab_url = "https://gitlab.com"
    tags       = "self-hosted,kubernetes"
  }

  gitlab_runner_token = var.gitlab_token
}
```

```bash
terraform init
terraform plan
terraform apply
```

## Authentication

```mermaid
flowchart LR
    subgraph GitHub[GitHub Auth Methods]
        PAT[Personal Access Token] -->|simpler| GH_OK
        APP[GitHub App] -->|recommended| GH_OK
    end
    subgraph GitLab[GitLab Auth Methods]
        TOKEN[Registration Token] -->|direct| GL_OK
        SECRET[Existing Secret] -->|via k8s secret| GL_OK
    end
    GH_OK((✓))
    GL_OK((✓))
```

### GitHub: PAT / Registration Token
```hcl
github_runner_registration_token = "your-token"
```

### GitHub: GitHub App (Recommended for ARC)
```hcl
github_app = {
  app_id          = "123456"
  installation_id = "789012"
  private_key     = file("pat/to/private-key.pem")
}
```

### GitLab: Registration Token
```hcl
gitlab_runner_token = "your-token"
```

## Modules

### Root Module

| Variable | Type | Default | Description |
|---|---|---|---|
| `enable_github_runner` | `bool` | `true` | Deploy GitHub runner |
| `enable_gitlab_runner` | `bool` | `true` | Deploy GitLab runner |
| `github_config` | `object` | `{}` | GitHub runner settings |
| `gitlab_config` | `object` | `{}` | GitLab runner settings |
| `kubernetes_config` | `object` | `{}` | Kubernetes provider config |

### GitHub Runner Module

Powered by [actions-runner-controller](https://github.com/actions-runner-controller/actions-runner-controller).

```mermaid
graph LR
    subgraph "GitHub Runner Scale Set"
        RD[RunnerDeployment] --> R1[Runner]
        RD --> R2[Runner]
        RD --> R3[Runner]
    end
    subgraph "Auth"
        EA[GitHub App] -.-> RD
        TA[PAT/Token] -.-> RD
    end
    J[Join GitHub] -->|register| RD
```

| Variable | Default | Description |
|---|---|---|
| `org` / `repository` | `null` | Scope the runner to an org or repo |
| `labels` | `"self-hosted,kubernetes"` | Runner labels |
| `runner_count` | `1` | Number of runner replicas |

### GitLab Runner Module

Powered by the [official GitLab Runner Helm chart](https://docs.gitlab.com/runner/install/kubernetes.html).

```mermaid
graph LR
    subgraph "GitLab Runner"
        M[Runner Manager] --> K[Kubernetes Executor]
        K --> JP1[Job Pod 1]
        K --> JP2[Job Pod 2]
    end
    GL[GitLab CI] -->|trigger| M
```

| Variable | Default | Description |
|---|---|---|
| `concurrent` | `10` | Max concurrent jobs |
| `executor` | `"kubernetes"` | Executor type |
| `run_untagged` | `false` | Run untagged jobs |

## Examples

See `examples/` directory:

- `examples/github-runner/` - GitHub runner only
- `examples/gitlab-runner/` - GitLab runner only
- `examples/combined/` - Both runners in one cluster

## Customization

Override any Helm value via `extra_values`:

```hcl
github_config = {
  extra_values = {
    runnerDeployment = {
      spec = {
        template = {
          spec = {
            nodeSelector = {
              "kubernetes.io/arch" = "arm64"
            }
          }
        }
      }
    }
  }
}
```
