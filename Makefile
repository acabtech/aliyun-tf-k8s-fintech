.PHONY: fmt test tf-fmt tf-init tf-validate validate docs-serve docs-build render-dev render-staging render-prod kustomize-build

fmt:
	cd app && gofmt -w .

test:
	cd app && go test ./...

tf-fmt:
	cd terraform && terraform fmt -recursive

tf-init:
	cd terraform/envs/prod && terraform init

tf-validate:
	cd terraform/envs/prod && terraform validate

render-dev:
	python3 scripts/render-konfigure.py --env dev

render-staging:
	python3 scripts/render-konfigure.py --env staging

render-prod:
	python3 scripts/render-konfigure.py --env prod

OUT_DIR ?= .build

kustomize-build: render-dev render-staging render-prod
	mkdir -p $(OUT_DIR)
	kustomize build k8s/overlays/dev > $(OUT_DIR)/kustomize-dev.yaml
	kustomize build k8s/overlays/staging > $(OUT_DIR)/kustomize-staging.yaml
	kustomize build k8s/overlays/prod > $(OUT_DIR)/kustomize-prod.yaml

validate:
	./scripts/validate.sh

docs-serve:
	mkdocs serve

docs-build:
	mkdocs build --strict
