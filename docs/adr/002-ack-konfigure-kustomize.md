# ADR 002: ACK + Konfigure + Kustomize for Smooth Migration

- **Status:** Accepted
- **Date:** 2026-12-01

## Context

The ECS baseline (`aliyun-tf-fintech`) provides a stable fintech foundation. We need a sister repo that adds Kubernetes, Konfigure, and Kustomize while minimizing change and migration risk.

## Decisions

- **ACK Managed Pro** for managed control plane and fintech governance posture.
- **Shared-foundation reuse**: keep network/security/RDS/Redis/Kafka/OSS/KMS/observability Terraform modules; replace ECS/ALB-static wiring with ACK.
- **Konfigure + Kustomize**: Konfigure renders env/app config; Kustomize owns base/overlays and declarative apply artifacts.
- **ALB Ingress Controller**: preserve ALB model and enable parallel cutover.

## Consequences

### Positive
- Minimal data-plane churn; smooth migration path.
- Declarative, auditable config and deployment model.
- Better rollout primitives (HPA/PDB/rolling updates).

### Negative
- More platform components (ACK addons, ingress controller, config rendering).
- Addon/version/annotation compatibility must be validated per region.
- Secrets must move to proper K8s/External Secrets patterns, not plain config.
