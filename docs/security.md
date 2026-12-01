# Security

## Baseline

The security posture keeps the ECS baseline's private data plane and adds Kubernetes-specific controls.

- **Network**: private app/data subnets; only ingress through ALB Ingress Controller.
- **Identity**: RAM roles for ACK nodes/addons; RRSA/Pod identity for workloads where supported.
- **Secrets**: do not commit secrets; use KMS/Secrets Manager/External Secrets. Konfigure renders non-secret config.
- **Encryption**: KMS for OSS/RDS; TLS at ingress and in-cluster/service mesh as needed.
- **Audit**: ActionTrail, ACK audit logs, SLS, CloudMonitor, app audit events.

## K8s-specific hardening

- Restrict API server endpoint exposure; prefer private endpoint/VPN/bastion.
- Enforce Pod Security, non-root, read-only root FS, dropped capabilities.
- Use NetworkPolicies (Calico/Terway policy support as applicable).
- Scan images; pin digests; use private ACR.
- Separate namespaces and RBAC for workloads/operators.
- Rotate credentials and use short-lived access where possible.
