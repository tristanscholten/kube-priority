# Upgrade and rollback

This project has no CRD for the core feature, so upgrades mainly affect controller/webhook behavior and manifests.

## Upgrade checklist

- Read the [release notes](https://github.com/tristanscholten/kube-priority/releases) / [CHANGELOG](../CHANGELOG.md); a MAJOR bump (minor while 0.x) means a breaking change.
- Pin the new version explicitly (`--version X.Y.Z` for Helm, `install.yaml` from the `vX.Y.Z` release, or an image digest); avoid `latest`.
- Back up webhook configurations and manager Deployment.
- Apply manifests or Helm chart.
- Wait for two replicas to become ready.
- Confirm both webhooks use the expected `failurePolicy` and namespace selector.
- Create a test Deployment with `kube-priority.hstr.nl: "100"` and verify mutation.

## Rollback checklist

- Roll back to the previous release tag: `helm rollback kube-priority`, or re-apply the previous `vX.Y.Z` `install.yaml`.
- Keep existing managed PriorityClasses unless you have manually verified no Pods/workloads reference them.
- If webhooks block cluster changes, temporarily set `failurePolicy: Ignore` or remove the webhook configurations while investigating.
