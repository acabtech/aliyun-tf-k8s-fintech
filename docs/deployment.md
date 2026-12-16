# Deployment

## Migration-safe rollout

```mermaid
flowchart TD
    A[Keep foundation: VPC/data/security] --> B[Provision ACK via Terraform]
    B --> C[Configure kubeconfig / RBAC]
    C --> D[Render Konfigure + build Kustomize]
    D --> E[Deploy to ACK in parallel]
    E --> F[Smoke tests / health checks]
    F --> G[Cut over ALB/DNS gradually]
    G --> H[Decommission ECS after soak period]
```

## Config render flow

```bash
mkdir -p .build
python3 scripts/render-konfigure.py --env prod
kustomize build k8s/overlays/prod > .build/prod.yaml
kubectl apply -k k8s/overlays/prod
```

## ALB Ingress Controller

The base Ingress uses `ingressClassName: alb` and ALB annotations. Validate annotation keys against the installed ACK addon version. Certificate ID is patched per environment via Konfigure-generated overlay patch.

## Blue/green cutover

- Keep ECS baseline running.
- Deploy same app image to ACK.
- Validate `/healthz`, `/readyz`, logs, metrics, DB/Kafka connectivity.
- Shift traffic gradually (DNS weighting / ALB policy as appropriate).
- Keep rollback path until soak period passes.
