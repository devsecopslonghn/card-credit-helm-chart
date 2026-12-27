{{- define "starter.validateMcp" -}}
{{- if not (kindIs "bool" .Values.backend.requestOfflineAccess) -}}
  {{- fail "backend.requestOfflineAccess must be a boolean" -}}
{{- end -}}
{{- $mcp := .Values.backend.mcp -}}
{{- if or (not (kindIs "bool" $mcp.enabled)) (omit $mcp "enabled" "resource" "issuer" "jwksUrl" "existingSecret" "key") -}}
  {{- fail "backend.mcp requires a boolean enabled flag and only supported fields" -}}
{{- end -}}
{{- if $mcp.enabled -}}
  {{- /* Accept HTTPS endpoints only. Preserve the exact issuer, including a trailing slash. */ -}}
  {{- $dns := `[a-z0-9]([-a-z0-9]{0,61}[a-z0-9])?(\.[a-z0-9]([-a-z0-9]{0,61}[a-z0-9])?)*` -}}
  {{- $https := printf "^https://%s(:[1-9][0-9]{0,4})?(/[A-Za-z0-9_.~!$&'()*+,;=:@%%/-]*)?$" $dns -}}
  {{- range $name := list "resource" "issuer" "jwksUrl" -}}
    {{- $url := get $mcp $name -}}
    {{- if not (regexMatch $https $url) -}}
      {{- fail (printf "backend.mcp.%s requires an HTTPS URL without credentials, query or fragment" $name) -}}
    {{- end -}}
    {{- $host := (urlParse $url).host -}}
    {{- $port := trimPrefix ":" (regexFind ":[0-9]+$" $host) | atoi -}}
    {{- if or (eq $port 443) (gt $port 65535) (regexMatch `(?i)/(\.|%2e){1,2}(/|$)` $url) -}}
      {{- fail (printf "backend.mcp.%s must be a canonical HTTPS URL" $name) -}}
    {{- end -}}
  {{- end -}}
  {{- $publicHost := (urlParse $mcp.resource).host -}}
  {{- if or (ne $mcp.resource (printf "https://%s/mcp" $publicHost)) (and .Values.ingress.enabled (ne $publicHost .Values.ingress.host)) -}}
    {{- fail "backend.mcp.resource must be https://<public-host>/mcp and match the enabled ingress" -}}
  {{- end -}}
  {{- if or (not (regexMatch (printf "^%s$" $dns) $mcp.existingSecret)) (gt (len $mcp.existingSecret) 253) (not (regexMatch `^[-._A-Za-z0-9]{1,253}$` $mcp.key)) -}}
    {{- fail "backend.mcp requires a valid existingSecret and key for the owner subject" -}}
  {{- end -}}
  {{- if and (eq $mcp.existingSecret .Values.backend.auth.existingSecret) (eq $mcp.key .Values.backend.auth.key) -}}
    {{- fail "backend.mcp must not reuse the login Secret key" -}}
  {{- end -}}
{{- end -}}
{{- end -}}
