# Operations

## Day-2 checks

- ACK cluster/node pool health, addon status (ALB ingress, CSI, CNI, logtail).
- Pod rollout status, HPA/PDB behavior, restart counts.
- ALB target health and Ingress events.
- RDS/Redis/Kafka metrics and connectivity from pods.
- Konfigure render diffs reviewed before apply.

## Rollout

```bash
python3 scripts/render-konfigure.py --env prod
kustomize build k8s/overlays/prod | kubectl diff -f -
kubectl apply -k k8s/overlays/prod
kubectl rollout status deploy/fintech-api -n fintech
```

## Rollback

- `kubectl rollout undo deploy/fintech-api -n fintech`
- Keep ECS baseline available during migration window for traffic fallback.
