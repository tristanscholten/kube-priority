# Contributing

## Development

Requirements: Go (version in `go.mod`), `kubectl`, and optionally `helm`, `kind` and `docker`/`podman`.

```bash
make help       # list targets
make verify     # fmt, vet, tidy, unit tests, golangci-lint, version sync check
make helm-lint  # lint and render the Helm chart
make test-e2e   # against the current kube context, e.g. a kind cluster
```

## Pull requests

- Branch from `main` and open a PR; `main` only changes through PRs.
- PRs are **squash-merged**, so the **PR title** becomes the commit message on `main`. It must follow [Conventional Commits](https://www.conventionalcommits.org/); a CI check enforces this.
- CI (unit tests, lint, chart/manifests, govulncheck, CodeQL, image build + Trivy scan, kind e2e) must pass.

The PR title decides the next version:

| Title prefix | Example | Release effect |
|---|---|---|
| `fix:` | `fix: handle CronJob templates without labels` | patch |
| `deps:` | `deps: bump k8s.io/* to v0.36.3` | patch |
| `feat:` | `feat: add --dry-run flag` | minor |
| `feat!:` / `BREAKING CHANGE:` footer | `feat!: rename annotation key` | major (minor while < 1.0.0) |
| `docs:`, `refactor:`, `test:`, `ci:`, `build:`, `chore:` | `ci: cache Go modules` | no release on its own |

See [RELEASING.md](RELEASING.md) for how releases are cut.
