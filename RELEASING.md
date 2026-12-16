# Releasing

## Versioning

kube-priority follows [Semantic Versioning 2.0.0](https://semver.org/): `MAJOR.MINOR.PATCH`.

- **MAJOR:** incompatible change to the annotation contract, flags, defaults or manifests.
- **MINOR:** backward-compatible feature.
- **PATCH:** backward-compatible bug, dependency or security fix.

While the version is `0.x`, breaking changes bump the minor version.

Every release is an immutable Git tag `vMAJOR.MINOR.PATCH`. Never retag, overwrite or reuse a published version: if a release is defective, publish the next patch.

## How a release happens

Releases are automated with [release-please](https://github.com/googleapis/release-please) in [`.github/workflows/release.yml`](.github/workflows/release.yml):

1. PRs are squash-merged to `main` with a Conventional Commit title (see [CONTRIBUTING.md](CONTRIBUTING.md)).
2. On every push to `main`, release-please opens or updates a **release PR** (`chore: release X.Y.Z`). It contains the computed next version, the `CHANGELOG.md` entry, and the version bumps in:
   - `charts/kube-priority/Chart.yaml` (`version` and `appVersion`)
   - `config/default/kustomization.yaml` (image `newTag`)
   - `README.md` install snippets
   - `.release-please-manifest.json`
3. Review the release PR. Merging it creates the `vX.Y.Z` tag and the GitHub release with the changelog.
4. The same workflow then publishes, from that exact tag:
   - `ghcr.io/tristanscholten/kube-priority:vX.Y.Z` (also `X.Y.Z`, `X.Y`, `latest`): multi-arch (amd64, arm64), Trivy-scanned, cosign-signed, with SBOM and SLSA provenance;
   - Helm chart `oci://ghcr.io/tristanscholten/charts/kube-priority` version `X.Y.Z`;
   - release assets: `install.yaml`, the chart `.tgz` and `checksums.txt`.

To force a specific version, add a commit with a `Release-As: X.Y.Z` footer, e.g.
`git commit --allow-empty -m "chore: release 1.0.0" -m "Release-As: 1.0.0"`.

## One-time repository settings

- **Settings → Actions → General → Workflow permissions:** enable *Allow GitHub Actions to create and approve pull requests* (release-please opens the release PR).
- **Settings → General → Pull Requests:** allow squash merging only, default commit message *Pull request title*.
- **Settings → Rules → Rulesets** for `main`: require a PR, require status checks (`Unit tests`, `golangci-lint`, `Helm chart and manifests`, `govulncheck`, `CodeQL`, `build`, `e2e`, `conventional-title`), block force pushes and deletions.
- **Settings → Rules → Rulesets** for tags `v*`: block updates and deletions, so release tags stay immutable.

Note: PRs opened with the default `GITHUB_TOKEN` do not trigger other workflows, so required checks will not run on the release PR by themselves. Either let an admin bypass the ruleset for release PRs, or give release-please a GitHub App token (`token:` input) so checks run.

## Production deployments

Deploy the immutable tagged artifact (ideally by digest) through GitOps and record the previous tag as the rollback target. See [docs/upgrade-rollback.md](docs/upgrade-rollback.md).
