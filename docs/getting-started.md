# Getting Started

## Prerequisites

- Terraform >= 1.6
- Python 3 (for Konfigure render script)
- `kustomize` and `kubectl` for Kubernetes deployment
- Aliyun credentials (`ALICLOUD_ACCESS_KEY`, `ALICLOUD_SECRET_KEY`) for plan/apply

## Local validation (no provisioning)

```bash
# Go
cd app && go test ./...

# Terraform
cd ../terraform/envs/prod
terraform init -backend=false
terraform validate

# Konfigure + Kustomize
cd ../../..
python3 scripts/render-konfigure.py --env dev
kustomize build k8s/overlays/dev
```

## Real environment

1. Copy `terraform/envs/prod/terraform.tfvars.example` to `terraform.tfvars` (do not commit).
2. Set credentials via `.env` or environment variables.
3. `terraform init && terraform plan`.
4. After ACK is ready, configure kubeconfig, render Konfigure, and `kubectl apply -k k8s/overlays/<env>`.
