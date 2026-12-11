#!/usr/bin/env python3
"""Render Konfigure env values into Kustomize-consumable generated files.

Merges konfigure/defaults/app.yaml + konfigure/envs/<env>.yaml and writes:
- k8s/overlays/<env>/generated/app-config.env
- k8s/overlays/<env>/generated/ingress-cert-patch.yaml
"""
from __future__ import annotations

import argparse
from pathlib import Path


def parse_simple_yaml(path: Path) -> dict[str, str]:
    data: dict[str, str] = {}
    for raw in path.read_text().splitlines():
        line = raw.strip()
        if not line or line.startswith("#"):
            continue
        if ":" not in line:
            continue
        key, value = line.split(":", 1)
        key = key.strip()
        value = value.strip()
        if (value.startswith('"') and value.endswith('"')) or (
            value.startswith("'") and value.endswith("'")
        ):
            value = value[1:-1]
        data[key] = value
    return data


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--env", required=True, choices=["dev", "staging", "prod"])
    args = parser.parse_args()

    root = Path(__file__).resolve().parents[1]
    defaults = parse_simple_yaml(root / "konfigure/defaults/app.yaml")
    overrides = parse_simple_yaml(root / f"konfigure/envs/{args.env}.yaml")
    merged = {**defaults, **overrides}

    out = root / f"k8s/overlays/{args.env}/generated"
    out.mkdir(parents=True, exist_ok=True)

    cert = merged.pop("ALB_CERTIFICATE_ID", "REPLACE_ME_CERT_ID")
    env_lines = [f"{k}={v}" for k, v in merged.items()]
    (out / "app-config.env").write_text("\n".join(env_lines) + "\n")

    patch = f"""apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: fintech-api
  namespace: fintech
  annotations:
    alb.ingress.k8s.alibaba.com/certificate-id: {cert}
"""
    (out / "ingress-cert-patch.yaml").write_text(patch)
    print(f"rendered {args.env} -> {out}")


if __name__ == "__main__":
    main()
