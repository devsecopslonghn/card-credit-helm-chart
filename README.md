# Active release

Argo CD deploys only starter/ with ingress.enabled=true. Public HTTPS exposes a greeting and SQLite health check. No user data, mail, login or writes via HTTP. Require identity and backups before introducing private data. One backend uses a retained 1 Gi Longhorn PVC. Promote the exact SHA and digest from each master release-metadata artifact via chart PR. Revert the pin commit for rollback within the starter series. Never roll back to a business app on this volume.

## Historical documentation

# card-credit-helm-chart

Standalone Helm chart for the Card Credit frontend and backend.

The chart is intentionally separate from the application repositories:

- `devsecopslonghn/card-credit-fe` publishes the frontend image.
- `devsecopslonghn/card-credit-be` publishes the statement-first Fastify backend image.
- this repository owns Kubernetes templates, values, probes, runtime wiring and
  the legacy root chart’s data-integrity hook.

Render locally with:

```bash
helm lint .
helm template card-credit . --namespace card-credit
```

Frontend and backend image tags are independent under
`image.frontend.tag` and `image.backend.tag`.

## Statement-first v2

The React/Nginx and Fastify/SQLite pair lives under [v2/](v2/README.md).
The root chart is the legacy Mongo release. Never mix these API generations.

The parent [switched to v2](https://github.com/devsecopslonghn/k8s-namepsace-chart/pull/40)
and later [retired Card Credit](https://github.com/devsecopslonghn/k8s-namepsace-chart/commit/d58fcb84aaabe03717c7af2a756870275458122d).
On 2026-12-26 the cluster had no Card Credit Argo application, namespace or ingress.
Production values record the last selection. Recheck the live target separately
before any operational decision. Chart validation does not authorize restoring it.

## Owner ledger rollout preparation (not a release)
The starter backend accepts an optional externally managed Kubernetes Secret
through `backend.auth.existingSecret`; its key defaults to
`CARD_CREDIT_ACCESS_KEY`. Use a randomly generated 32+ character access key
stored outside Git. The upgraded API fails closed without a configured secret.
Configure TLS, restrict external access to the owner, verify unauthenticated
read/write denial, and rehearse JSON export/restore on a disposable volume
before storing any real data. Do not change the historical root or v2 charts.
Keep the current starter image pins until both FE and BE publish exact scanned
digests. This change alone does not upgrade the live image, enable login on the
old starter, or authorize production sync.
