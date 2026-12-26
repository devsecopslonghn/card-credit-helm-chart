# Card Credit v2 rollout boundary

This chart is at path `v2/`, separate from the historical legacy chart at repo root.
See the [acceptance record](ACCEPTANCE.md) for the checked release boundary and rollback.
FE/BE images must both be v2; pin each to the SHA@digest in its release-metadata artifact.

Before deploying: create a NEW runtime Secret with OWNER_PASSWORD_HASH from the BE
password tool and optional OWNER_EMAIL/SMTP_*/IMAP_* variables. Legacy AUTH_SECRET,
AUTH_USERS_JSON and Mongo users are not the v2 single-owner password. Never enable
DEMO_MODE/SEED_DEMO_DATA publicly. Match appOrigin to the browser's HTTPS origin.

Deploy first to a separate release/hostname/namespace with its own PVC. This chart uses
one SQLite backend with Recreate and a non-root Nginx FE. It does not mount/drop Mongo,
run data-reset hooks, bootstrap sample records or sync production automatically.
Old draft data was explicitly cleared; no financial-data migration is needed.

Verify owner login, import/review/payment and real mailbox/SMTP behavior before moving
the public ingress. Keep the legacy release and its retained login accounts for rollback.
Helm uninstall retains the PVC. Use SQLite online backup before any future data reset.

Checks: helm lint --strict v2; helm template card-credit-v2 v2; render with ingress.enabled=true.

## Historical production cutover

The parent removed this application after cutover. See the [status and history](../README.md).
The following describes the previous deployment and rollback assumptions.
Do not run these steps against a retired or unverified target.

The owner authorized switching the existing website to v2. Stage the independent
`card-credit-v2` release in namespace `card-credit` with ingress disabled and its
own `card-credit-v2-data` PVC (`longhorn-workers`). The runtime secret is prepared
outside Git. Verify authenticated API behavior and persistence before routing users.

The parent GitOps application selects path `v2`, release `card-credit-v2`, and
`values-production.yaml`. That file reuses the existing ingress name and hostname
and the ingress controller's wildcard certificate. It replaces the legacy route
with the v2 frontend proxy. Default chart values still do not enable ingress.

Keep the previous deployments/services and secret for rollback; keep pruning off.
Rollback the parent application to root path, release `card-credit`, without the
v2 values file. Do not delete the new PVC or reuse it for the legacy Mongo app.

## Owner-selected access without login

On 2026-12-03 the owner explicitly chose to let anyone opening the site view and
change its data. Production values therefore select `publicAccess: true` with a
compatible backend image. Chart defaults remain false. This sets `PUBLIC_ACCESS`
independently from demo: `DEMO_MODE=false`, `SEED_DEMO_DATA=false`, the existing PVC
and real SMTP/IMAP runtime configuration are retained. The matching frontend opens
the dashboard directly and hides logout. To restore password access, set
`publicAccess: false`; the existing owner hash remains in the runtime secret.
