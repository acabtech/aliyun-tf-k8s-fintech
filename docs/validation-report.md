# Validation Report

## Scope

Reference validation for the ACK/Konfigure/Kustomize sister repo. This validates structure, rendering, and Terraform configuration shape; it does **not** provision real cloud resources.

## Checks performed

| Check | Result | Notes |
|---|---|---|
| Go fmt/vet/build/test | Expected pass | Same app skeleton as ECS baseline |
| Konfigure render | Pass | `scripts/render-konfigure.py` renders dev/staging/prod |
| Terraform fmt/init/validate | Run in CI / local | Uses dummy Aliyun creds, backend disabled |
| Kustomize build | Run in CI | Validates base+overlays render |

## Smooth-migration non-changes

Reused from ECS baseline with no functional redesign:
- `terraform/modules/network`
- `terraform/modules/security` (descriptions updated for ACK nodes)
- `terraform/modules/rds`
- `terraform/modules/redis`
- `terraform/modules/kafka`
- `terraform/modules/oss`
- `terraform/modules/kms`
- `terraform/modules/observability`
- Go app contract (`/healthz`, `/readyz`, env vars)

## Apply-time validation required

- ACK version/addon availability (`ack.pro.small`, Terway, ALB Ingress Controller, CSI, Logtail)
- Node instance type/quotas per region/AZ
- ALB Ingress Controller annotation compatibility with installed addon version
- Certificate ID for HTTPS ingress
- RDS/Redis/Kafka class/version availability and quotas
- RAM permissions for ACK/ALB controller/CNI/CSI
- Remote state bootstrap (OSS + lock table) before team/prod use
