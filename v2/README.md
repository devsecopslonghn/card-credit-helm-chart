# Card Credit v2 rollout boundary

This chart is at path `v2/`, separate from the existing live legacy chart at repo root.
Merging source/image changes does not switch the running Argo CD application's path.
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
