# fintech-api

Konfigure app config for the Go fintech API.

- Source defaults: `../../defaults/app.yaml`
- Env overrides: `../../envs/<env>.yaml`
- Render target: `k8s/overlays/<env>/generated/`

Sensitive runtime values (DB password, API keys, client certs) should be injected via Kubernetes Secrets / External Secrets, not Konfigure plain values.
