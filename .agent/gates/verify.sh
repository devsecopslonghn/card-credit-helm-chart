#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/../.."
helm lint --strict .
helm template card-credit . > /tmp/card-credit-legacy-rendered.yaml
helm lint --strict v2
helm template card-credit-v2 v2 > /tmp/card-credit-v2-rendered.yaml
helm template card-credit-v2 v2 --set ingress.enabled=true > /tmp/card-credit-v2-ingress-rendered.yaml
helm lint --strict v2 -f v2/values-production.yaml
helm template card-credit-v2 v2 -f v2/values-production.yaml > /tmp/card-credit-v2-production-rendered.yaml
kubectl apply --dry-run=client -f /tmp/card-credit-legacy-rendered.yaml >/dev/null
kubectl apply --dry-run=client -f /tmp/card-credit-v2-rendered.yaml >/dev/null
kubectl apply --dry-run=client -f /tmp/card-credit-v2-ingress-rendered.yaml >/dev/null
kubectl apply --dry-run=client -f /tmp/card-credit-v2-production-rendered.yaml >/dev/null
echo 'Both legacy and opt-in v2 charts verified.'
