# Konfigure

This directory holds environment and application configuration inputs used to render Kustomize-consumable config.

## Role in this repo

- **Konfigure**: owns config values/schema by app and environment (`defaults/`, `envs/`, `apps/`).
- **Kustomize**: owns Kubernetes manifests and overlays (`k8s/base`, `k8s/overlays/*`).
- **Render step**: `scripts/render-konfigure.py` merges defaults + env values and writes generated files into overlay directories.

This keeps config generation explicit and auditable while preserving declarative Kustomize deployment artifacts.

## Layout

```text
konfigure/
  defaults/app.yaml        # shared defaults
  envs/dev.yaml            # env-specific overrides
  envs/staging.yaml
  envs/prod.yaml
  apps/fintech-api/        # app-specific metadata/docs
```

## Render

```bash
python3 scripts/render-konfigure.py --env dev
python3 scripts/render-konfigure.py --env staging
python3 scripts/render-konfigure.py --env prod
```

Generated outputs:

- `k8s/overlays/<env>/generated/app-config.env` - consumed by Kustomize `configMapGenerator`
- `k8s/overlays/<env>/generated/ingress-cert-patch.yaml` - patches ALB certificate annotation

> Replace placeholder endpoints/secrets before real deployment. Sensitive values should come from a secret manager/External Secrets, not committed config.
