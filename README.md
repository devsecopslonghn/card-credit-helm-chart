# Active release

Argo CD deploys starter/ with ingress.enabled=true. The public HTTPS endpoint serves the login page and /api/health. Private routes return 503 until backend.auth.existingSecret points at a Vault-managed Secret containing CARD_CREDIT_ACCESS_KEY. Use a random 32+ character key. Secure cookies require HTTPS.

Preserve card-credit-data (SQLite, 1 Gi Longhorn). Before recording real data verify login, access denial, export/restore and volume backups. Promote scanned master release metadata through a chart PR. To roll back this release restore the previous starter image pins together and retain the PVC. Never run legacy hooks against it.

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
