# Aliyun Fintech Reference Architecture (Kubernetes: ACK + Konfigure + Kustomize)

Reference **Terraform IaC** and **Kubernetes delivery** for a **medium-throughput fintech** platform on **Alibaba Cloud (Aliyun)**, evolving from the ECS baseline to **ACK Managed Pro** with **Kustomize overlays** and **Konfigure-driven config rendering**.

> **Sister repo to** `~/projects/aliyun-tf-fintech` (ECS baseline). This repo optimizes for **non-changes and smooth migration**: keep shared foundation (VPC, RDS, Redis, Kafka, OSS, KMS, observability), swap compute/delivery to Kubernetes.
>
> Validate region availability, quotas, addon versions, and compliance controls before production use. Do not commit secrets.

## What changed vs ECS baseline

| Area | ECS baseline (`aliyun-tf-fintech`) | This repo (`aliyun-tf-k8s-fintech`) |
|---|---|---|
| Compute | ECS ASG + ALB server group | ACK Managed Pro + managed node pool |
| Ingress | Terraform-managed ALB listener | ALB Ingress Controller (Ingress-managed ALB) |
| Config | Env vars via instance user data | Konfigure (rendered) + Kustomize ConfigMaps/overlays |
| Delivery | Bake image, instance refresh | Container image + `kubectl/kustomize` apply (GitOps optional) |
| Shared data | RDS/Redis/Kafka/OSS/KMS | **Unchanged (reused)** |

## Architecture overview

```mermaid
flowchart LR
    C[Clients / Partners] --> ALB[ALB via ALB Ingress Controller]
    subgraph VPC[VPC - Multi-AZ]
      subgraph Public[Public vSwitches]
        NAT[NAT Gateway]
      end
      subgraph App[App vSwitches]
        ACK[ACK Managed Pro Nodes]
      end
      subgraph Data[Private Data vSwitches]
        RDS[(RDS PostgreSQL)]
        REDIS[(Redis HA)]
        KAFKA[(Aliyun Kafka)]
      end
      subgraph Ops[Security & Ops]
        KMS[KMS]
        OSS[OSS SSE-KMS]
        LOG[Log Service / CloudMonitor]
      end
    end
    ALB -->|HTTPS :443| ACK
    ACK --> RDS
    ACK --> REDIS
    ACK --> KAFKA
    ACK --> OSS
    ACK --> LOG
```

## Repository layout

```text
.
├── app/                         # Go service skeleton (same as ECS baseline)
├── konfigure/                   # Konfigure inputs (defaults, env values) + render script
├── k8s/
│   ├── base/                    # Kustomize base manifests (Deployment, Service, Ingress, HPA, PDB)
│   └── overlays/{dev,staging,prod}/
├── scripts/render-konfigure.py  # Merges Konfigure inputs -> generated Kustomize inputs
├── terraform/
│   ├── envs/prod/               # Foundation + ACK cluster (reuses network/security/data modules)
│   └── modules/
│       ├── network, security, rds, redis, kafka, oss, kms, observability  # reused
│       └── ack/                 # ACK Managed Pro + node pool (+ addons)
├── docs/
├── mkdocs.yml
└── Makefile
```

## Quick start

### 1) Terraform (foundation + ACK)

```bash
cd terraform/envs/prod
cp terraform.tfvars.example terraform.tfvars
# edit tfvars (do not commit)
terraform init
terraform plan
```

### 2) Render config (Konfigure) and apply manifests (Kustomize)

```bash
# render config for an env
python3 scripts/render-konfigure.py --env prod

# preview rendered manifests
kustomize build k8s/overlays/prod

# apply (after kubeconfig is configured)
kubectl apply -k k8s/overlays/prod
```

## Validation status

This repo is a reference scaffold. Run:

```bash
./scripts/validate.sh
make render-dev
```

Terraform validation/plan should be run against a real Aliyun account/region with appropriate quotas and addon/version checks.

## Security & compliance notes

- Keep data plane private (RDS/Redis/Kafka/OSS). Only ingress via ALB Ingress Controller.
- Use RAM roles, KMS, and external secret management (e.g., External Secrets / Secrets Manager) for production.
- Review `docs/security.md` and tighten SGs/addon settings before production.

## License

[MIT](LICENSE) © 2026 acabtech
