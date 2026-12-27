#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/../.."

render=(helm template card-credit starter --namespace card-credit)
default=$("${render[@]}")
if grep -q 'MCP_' <<< "$default"; then
  echo 'MCP must be absent by default' >&2
  exit 1
fi

enabled=(
  --set ingress.enabled=true --set ingress.host=ledger.example.invalid
  --set backend.auth.existingSecret=synthetic-login
  --set backend.mcp.enabled=true
  --set backend.mcp.resource=https://ledger.example.invalid/mcp
  --set backend.mcp.issuer=https://issuer.example.invalid/tenant/
  --set backend.mcp.jwksUrl=https://keys.example.invalid/.well-known/jwks.json
  --set backend.mcp.existingSecret=synthetic-subject
)
helm lint --strict starter "${enabled[@]}"
manifest=$("${render[@]}" "${enabled[@]}")
test "$(grep -c '^kind:' <<< "$manifest")" -eq 6
test "$(grep -c 'name: MCP_' <<< "$manifest")" -eq 5
for rule in 'MCP_ENABLED, value: "true"' \
    'MCP_RESOURCE, value: "https://ledger.example.invalid/mcp"' \
    'MCP_ISSUER, value: "https://issuer.example.invalid/tenant/"' \
    'MCP_JWKS_URL, value: "https://keys.example.invalid/.well-known/jwks.json"'; do
  grep -Fq -- "- {name: $rule}" <<< "$manifest"
done
subject=$(grep -A4 'name: MCP_OWNER_SUBJECT' <<< "$manifest")
grep -Fq 'secretKeyRef:' <<< "$subject"
grep -Fq 'name: "synthetic-subject"' <<< "$subject"
grep -Fq 'key: "MCP_OWNER_SUBJECT"' <<< "$subject"

# A shared Secret is safe only with two independent keys.
shared=$("${render[@]}" "${enabled[@]}" --set backend.mcp.existingSecret=synthetic-login --set backend.mcp.key=subject)
grep -Fq 'key: "subject"' <<< "$shared"
grep -Fq 'key: "CARD_CREDIT_ACCESS_KEY"' <<< "$shared"

reject() {
  if "${render[@]}" "$@" >/dev/null 2>&1; then
    echo "Unexpected success for invalid MCP configuration: ${!#}" >&2
    exit 1
  fi
}
reject --set backend.mcp.enabled=true
reject "${enabled[@]}" --set backend.mcp.existingSecret=synthetic-login --set backend.mcp.key=CARD_CREDIT_ACCESS_KEY
for invalid in enabled=false resource= issuer= jwksUrl= existingSecret= key= \
    key=bad/key existingSecret=NotValid ownerSubject=forbidden \
    resource=https://wrong.example.invalid/mcp resource=https://ledger.example.invalid/api \
    issuer=http://issuer.example.invalid issuer=https://issuer.example.invalid:443 \
    issuer=https://user@issuer.example.invalid 'issuer=https://issuer.example.invalid/tenant?bad' \
    'jwksUrl=https://keys.example.invalid/jwks#bad' jwksUrl=http://keys.example.invalid/jwks; do
  reject "${enabled[@]}" --set-string "backend.mcp.$invalid"
done
echo 'Verified disabled, enabled and invalid MCP settings.'

offline=$("${render[@]}" "${enabled[@]}" --set backend.requestOfflineAccess=true)
grep -Fq 'name: MCP_REQUEST_OFFLINE_ACCESS, value: "true"' <<< "$offline"
reject "${enabled[@]}" --set-string backend.requestOfflineAccess=false
if "${render[@]}" --set backend.requestOfflineAccess=true | grep 'MCP_REQUEST_OFFLINE_ACCESS'; then
  echo 'Offline consent requires enabled MCP' >&2
  exit 1
fi
