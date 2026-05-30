# terraform-iac

Terraform configuration to provision AWS networking and an Amazon EKS cluster with a managed node group, optional Container Insights, and optional Karpenter autoscaling.

## Overview

This repository deploys:

- **VPC** — public and private subnets in two AZs; NAT gateway in public subnets for private-subnet egress ([terraform-aws-modules/vpc](https://registry.terraform.io/modules/terraform-aws-modules/vpc/aws))
- **EKS cluster** — control plane and API in private subnets; private API endpoint only; control plane logging and API authentication mode
- **Managed node group** — worker nodes in the same private subnets as the cluster
- **Bastion** — not created by this repo; expected in a private subnet and used to reach the private Kubernetes API
- **Optional monitoring** — `amazon-cloudwatch-observability` add-on when Container Insights is enabled
- **Optional Karpenter** — controller IAM (via upstream module) and Helm chart when enabled

State is stored remotely in S3 with encryption and lockfile support.

## Architecture

The VPC module creates **public** and **private** subnets in each availability zone. Outbound traffic from private subnets uses a NAT gateway in the public subnets. EKS (control plane ENIs, worker nodes) and the bastion host all live in **private** subnets; only the NAT gateway and internet gateway sit in public subnets.

```mermaid
flowchart TB
  Internet((Internet))

  subgraph VPC["VPC"]
    IGW[Internet Gateway]

    subgraph PublicAZ["Public subnets"]
      NAT[NAT Gateway]
    end

    subgraph PrivateAZ["Private subnets"]
      Bastion[Bastion EC2]
      EKS[EKS control plane]
      NG[Managed node group]
    end

    IGW --> NAT
    NAT -->|egress| PrivateAZ
  end

  Internet --> IGW
  Bastion -->|HTTPS 443| EKS
  EKS --- NG

  TF[Terraform] --> S3[(S3 state bucket)]
  TF --> VPC
  TF --> EKS
```

| Component | Design choice |
|-----------|----------------|
| Subnets | Public subnets: NAT, internet gateway path. Private subnets: EKS, nodes, bastion |
| Cluster placement | `subnet_ids` = VPC private subnets (`eks.tf` → `module.vpc.private_subnets`) |
| Cluster API | Private endpoint only; public access disabled |
| API access | Ingress allowed from bastion security group on port 443 |
| Worker nodes | Same private subnets as the cluster |
| Bastion | Deployed in a private subnet (outside this repo); `bastion_sg_id` in tfvars |
| Authentication | EKS API mode (`API` by default in `terraform.tfvars`) |
| IAM | AWS managed policies for cluster and node roles (see `modules/eks/v1/iam.tf`) |

## Repository layout

```
.
├── eks.tf              # Root module call for EKS
├── vpc.tf              # VPC module
├── provider.tf         # AWS and Helm providers
├── state-store.tf      # S3 backend configuration
├── variables.tf        # Root input variables
├── terraform.tfvars    # Environment-specific values (customize per account)
└── modules/eks/v1/     # EKS cluster, node group, IAM, monitoring, Karpenter
    ├── main.tf
    ├── iam.tf
    ├── node_group.tf
    ├── monitoring.tf
    ├── karpenter.tf
    └── variables.tf
```

## Prerequisites

- [Terraform](https://www.terraform.io/downloads) `>= 1.0`
- [AWS CLI](https://aws.amazon.com/cli/) configured with credentials that can create VPC, EKS, IAM, and S3 resources
- An **S3 bucket** for remote state (name configured in `state-store.tf`)
- A **bastion host** in a **private subnet** of the VPC, with its security group ID passed as `bastion_sg_id` (required to reach the private Kubernetes API)
- For Karpenter (`enable_karpenter = true`): run `terraform apply` from a host that can reach the cluster API (e.g. the bastion), with `kubectl`/`helm` access via `aws eks get-token`

## Configuration

Copy or edit `terraform.tfvars` for your environment. Key variables:

| Variable | Description |
|----------|-------------|
| `region` | AWS region |
| `vpc_*` | VPC name, CIDR, AZs, subnet CIDRs, NAT settings |
| `cluster_name` | EKS cluster name |
| `kubernetes_version` | EKS Kubernetes version |
| `bastion_sg_id` | Security group ID allowed to access the API on 443 |
| `cluster_authentication_mode` | `API`, `API_AND_CONFIG_MAP`, or `CONFIG_MAP` |
| `enabled_cluster_log_types` | Control plane logs to enable |
| `eks_addons` | Map of EKS add-ons (e.g. `vpc-cni`, `kube-proxy`, `eks-pod-identity-agent`) |
| `node_*` | Instance types, capacity type, AMI type, max size |
| `enable_container_insights` | Install CloudWatch observability add-on and attach agent policy to nodes |
| `enable_karpenter` | Provision Karpenter IAM and Helm release (default `false`) |

Backend settings are in `state-store.tf` (`bucket`, `key`, `region`, `encrypt`, `use_lockfile`). Create the state bucket and configure appropriate bucket policies before the first `terraform init`.

## Usage

```bash
# Initialize providers and backend
terraform init

# Review changes
terraform plan

# Apply (from a network path that can reach the private API if updating in-cluster resources)
terraform apply
```

After the cluster exists, configure `kubectl` from the bastion (or another host with VPC access):

```bash
aws eks update-kubeconfig --region <region> --name <cluster_name>
kubectl get nodes
```

## EKS module (`modules/eks/v1`)

The module creates:

- IAM roles for the cluster control plane and managed node group (standard EKS managed policy attachments)
- An additional cluster security group with bastion-only ingress on 443
- `aws_eks_cluster` with private endpoint and enabled log types
- `aws_eks_node_group` with configurable scaling and instance settings
- Optional `amazon-cloudwatch-observability` add-on and `CloudWatchAgentServerPolicy` on nodes
- Optional Karpenter via [terraform-aws-modules/eks/aws//modules/karpenter](https://registry.terraform.io/modules/terraform-aws-modules/eks/aws/latest/submodules/karpenter) and a Helm release

Provider requirements for the module are in `modules/eks/v1/version.tf` (AWS `~> 6.0`, Helm `~> 3.1`).

## Karpenter

Karpenter is disabled by default. To enable:

1. Set `enable_karpenter = true` in `terraform.tfvars`.
2. Run `terraform apply` from a machine authenticated to the cluster (typically the bastion), because the Helm provider must reach the private API.

Ensure the Karpenter submodule `cluster_name` matches your cluster (see `modules/eks/v1/karpenter.tf`).

## Security notes

- The cluster API is not exposed on the public internet; use the bastion for administrative access.
- Node IAM uses AWS managed policies suitable for EKS; tighten further with custom policies, EKS access entries, and EKS Pod Identity for workload-scoped permissions as needed.
- Do not commit secrets; review `terraform.tfvars` before pushing if it contains account-specific IDs.

## License

See repository license file if present; otherwise treat as private infrastructure code for the owning account.
