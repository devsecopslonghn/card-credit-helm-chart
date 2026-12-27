#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/../.."
out=$(mktemp -d)
trap 'rm -rf "$out"' EXIT
helm lint --strict .
helm template card-credit . > "$out/card-credit-legacy-rendered.yaml"
helm lint --strict v2
helm template card-credit-v2 v2 > "$out/card-credit-v2-rendered.yaml"
helm template card-credit-v2 v2 --set ingress.enabled=true > "$out/card-credit-v2-ingress-rendered.yaml"
helm lint --strict v2 -f v2/values-production.yaml
helm template card-credit-v2 v2 -f v2/values-production.yaml > "$out/card-credit-v2-production-rendered.yaml"
production="$out/card-credit-v2-production-rendered.yaml"
backend=$(helm template card-credit-v2 v2 -f v2/values-production.yaml --show-only templates/backend.yaml)
for rule in 'replicas: 1' 'type: Recreate' 'claimName: card-credit-v2-data' \
    '- {name: DEMO_MODE, value: "false"}' '- {name: SEED_DEMO_DATA, value: "false"}'; do
  grep -qx "[[:space:]]*$rule" <<< "$backend"
done
grep -A1 'name: PUBLIC_ACCESS' "$production" | grep -q 'value: "true"'
grep -A1 'name: PUBLIC_ACCESS' "$out/card-credit-v2-rendered.yaml" | grep -q 'value: "false"'
grep -q 'helm.sh/resource-policy: keep' "$production"
grep -q 'value: "card-credit-v2-backend:4310"' "$production"
grep -q 'storageClassName: "longhorn-workers"' "$production"
for component in fe be; do
  grep -Eq "image: \"ghcr[.]io/devsecopslonghn/card-credit-$component:[0-9a-f]{40}@sha256:[0-9a-f]{64}\"$" "$production"
done
if grep -Eq 'kind: Job|Mongo|MONGO_|MCP_' "$production"; then
  echo 'Unexpected legacy component in v2' >&2
  exit 1
fi
echo 'Both legacy and opt-in v2 charts verified.'
helm lint --strict starter
./.agent/gates/verify-mcp.sh
helm template card-credit starter --namespace card-credit --set ingress.enabled=true > "$out/starter.yaml"
for component in fe be; do
  grep -Eq "image: \"ghcr[.]io/devsecopslonghn/card-credit-$component:[0-9a-f]{40}@sha256:[0-9a-f]{64}\"$" "$out/starter.yaml"
done
grep -q 'claimName: card-credit-data' "$out/starter.yaml"
helm template card-credit starter --namespace card-credit --set backend.auth.existingSecret=synthetic-owner-key > "$out/starter-owner.yaml"
grep -q 'name: CARD_CREDIT_ACCESS_KEY' "$out/starter-owner.yaml"
grep -q 'name: "synthetic-owner-key"' "$out/starter-owner.yaml"
grep -q 'key: "CARD_CREDIT_ACCESS_KEY"' "$out/starter-owner.yaml"
grep -q 'name: COOKIE_SECURE, value: "true"' "$out/starter-owner.yaml"
if grep -q 'name: CARD_CREDIT_ACCESS_KEY' "$out/starter.yaml"; then
  echo 'Unexpected embedded owner key in default starter' >&2
  exit 1
fi
if helm template card-credit starter --set backend.auth.existingSecret=synthetic-owner-key --set-string backend.auth.key= >/dev/null 2>&1; then
  echo 'Expected an empty Secret key to fail' >&2
  exit 1
fi
if [[ "${1:-}" == --offline ]]; then
  echo 'Offline verification complete. Skipped kubectl client dry-runs.'
  exit 0
fi
kubectl apply --dry-run=client -f "$out/card-credit-legacy-rendered.yaml" >/dev/null
kubectl apply --dry-run=client -f "$out/card-credit-v2-rendered.yaml" >/dev/null
kubectl apply --dry-run=client -f "$out/card-credit-v2-ingress-rendered.yaml" >/dev/null
kubectl apply --dry-run=client -f "$out/card-credit-v2-production-rendered.yaml" >/dev/null
kubectl apply --dry-run=client -f "$out/starter.yaml" >/dev/null
