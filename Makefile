SHELL := /usr/bin/env bash
.SHELLFLAGS := -eu -o pipefail -c

VERSION ?= $(shell git describe --tags --always --dirty 2>/dev/null || echo dev)
COMMIT ?= $(shell git rev-parse HEAD 2>/dev/null || echo unknown)
IMG ?= ghcr.io/tristanscholten/kube-priority:$(VERSION)
CONTAINER_TOOL ?= podman
KUSTOMIZE ?= kubectl kustomize
KUBECTL ?= kubectl
HELM ?= helm
GOLANGCI_LINT_VERSION ?= v2.12.2
LDFLAGS := -s -w -X main.version=$(VERSION) -X main.commit=$(COMMIT)

CHART_DIR := charts/kube-priority

.DEFAULT_GOAL := help

.PHONY: help all fmt vet tidy test test-unit test-envtest test-e2e build docker-build install uninstall deploy undeploy manifests helm-lint lint govulncheck check-versions verify

help: ## Show this help
	@awk 'BEGIN {FS = ":.*##"} /^[a-zA-Z_-]+:.*##/ {printf "  \033[36m%-16s\033[0m %s\n", $$1, $$2}' $(MAKEFILE_LIST)

all: fmt vet test ## Format, vet and test

fmt: ## Format Go code
	go fmt ./...

vet: ## Run go vet
	go vet ./...

tidy: ## Tidy go.mod / go.sum
	go mod tidy

test: test-unit ## Run unit tests

test-unit: ## Run unit tests with the race detector
	go test ./... -race -count=1

test-envtest: ## Run controller/admission tests
	go test ./internal/controller ./internal/admission -count=1

test-e2e: ## Run e2e tests against the current kube context (e.g. kind)
	go test ./test/e2e -count=1 -timeout=20m

build: ## Build the manager binary into bin/
	CGO_ENABLED=0 go build -trimpath -ldflags '$(LDFLAGS)' -o bin/manager ./cmd/manager

docker-build: ## Build the container image (IMG=..., CONTAINER_TOOL=docker|podman)
	$(CONTAINER_TOOL) build --build-arg VERSION=$(VERSION) --build-arg COMMIT=$(COMMIT) -t $(IMG) .

install: ## Install kustomize manifests into the current cluster
	$(KUBECTL) apply -k config/default

uninstall: ## Remove kustomize manifests from the current cluster
	$(KUBECTL) delete -k config/default --ignore-not-found

deploy: install

undeploy: uninstall

manifests: ## Render kustomize manifests to stdout
	$(KUSTOMIZE) config/default

helm-lint: ## Lint and render the Helm chart
	$(HELM) lint $(CHART_DIR) --strict
	$(HELM) template kube-priority $(CHART_DIR) --namespace kube-priority-system > /dev/null

lint: ## Run golangci-lint
	go run github.com/golangci/golangci-lint/v2/cmd/golangci-lint@$(GOLANGCI_LINT_VERSION) run --timeout=5m

govulncheck: ## Scan dependencies for known vulnerabilities
	go run golang.org/x/vuln/cmd/govulncheck@latest ./...

check-versions: ## Verify release-managed versions agree with each other and the last release
	@manifest=$$(sed -n 's/.*"\.": *"\(.*\)".*/\1/p' .release-please-manifest.json); \
	chart=$$(sed -n 's/^version: *\([^ ]*\).*/\1/p' $(CHART_DIR)/Chart.yaml); \
	app=$$(sed -n 's/^appVersion: *"\{0,1\}\([^" ]*\)"\{0,1\}.*/\1/p' $(CHART_DIR)/Chart.yaml); \
	kust=$$(sed -n 's/.*newTag: *v\([^ ]*\).*/\1/p' config/default/kustomization.yaml); \
	echo "manifest=$$manifest chart=$$chart appVersion=$$app kustomize=$$kust"; \
	if [ "$$chart" != "$$app" ] || [ "$$chart" != "$$kust" ]; then echo "Chart version, appVersion and kustomize newTag differ"; exit 1; fi; \
	if [ "$$manifest" != "0.0.0" ] && [ "$$manifest" != "$$chart" ]; then echo "Chart version $$chart != released $$manifest"; exit 1; fi

verify: fmt vet tidy test lint check-versions ## Everything CI checks, locally
