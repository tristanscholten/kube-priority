# Security Policy

## Supported versions

Only the latest minor release receives security fixes. Fixes ship as a new patch release; published versions are never re-tagged.

## Reporting a vulnerability

Please **do not** open a public issue. Report privately through
[GitHub Security Advisories](https://github.com/tristanscholten/kube-priority/security/advisories/new).

Include the affected version, a description of the impact and, if possible, steps to reproduce. You can expect an acknowledgement within a few working days.

## Verifying release artifacts

Release images are signed keylessly with [cosign](https://github.com/sigstore/cosign) from GitHub Actions and carry SBOM and SLSA provenance attestations:

<!-- x-release-please-start-version -->
```bash
cosign verify ghcr.io/tristanscholten/kube-priority:v1.0.0 \
  --certificate-identity-regexp '^https://github.com/tristanscholten/kube-priority/\.github/workflows/release\.yml@' \
  --certificate-oidc-issuer https://token.actions.githubusercontent.com

gh attestation verify oci://ghcr.io/tristanscholten/kube-priority:v1.0.0 \
  --repo tristanscholten/kube-priority
```
<!-- x-release-please-end -->

See [docs/security.md](docs/security.md) for the runtime security model of the controller and webhooks.
