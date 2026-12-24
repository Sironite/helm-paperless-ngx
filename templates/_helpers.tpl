{{- define "paperless-ngx.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" }}
{{- end }}

{{- define "paperless-ngx.fullname" -}}
{{- if .Values.fullnameOverride }}
{{- .Values.fullnameOverride | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- $name := default .Chart.Name .Values.nameOverride }}
{{- if contains $name .Release.Name }}
{{- .Release.Name | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- printf "%s-%s" .Release.Name $name | trunc 63 | trimSuffix "-" }}
{{- end }}
{{- end }}
{{- end }}

{{- define "paperless-ngx.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/* Common labels. Call with a dict: ctx (root) and component. */}}
{{- define "paperless-ngx.labels" -}}
helm.sh/chart: {{ include "paperless-ngx.chart" .ctx }}
{{ include "paperless-ngx.selectorLabels" . }}
{{- if .ctx.Chart.AppVersion }}
app.kubernetes.io/version: {{ .ctx.Chart.AppVersion | quote }}
{{- end }}
app.kubernetes.io/managed-by: {{ .ctx.Release.Service }}
{{- end }}

{{/* Selector labels. Call with a dict: ctx (root) and component. */}}
{{- define "paperless-ngx.selectorLabels" -}}
app.kubernetes.io/name: {{ include "paperless-ngx.name" .ctx }}
app.kubernetes.io/instance: {{ .ctx.Release.Name }}
app.kubernetes.io/component: {{ .component }}
{{- end }}

{{- define "paperless-ngx.image" -}}
{{- printf "%s:%s" .Values.image.repository (default .Chart.AppVersion .Values.image.tag) }}
{{- end }}

{{- define "paperless-ngx.claimName" -}}
{{- $p := index .ctx.Values.persistence .name -}}
{{- if $p.existingClaim }}{{ $p.existingClaim }}{{ else }}{{ include "paperless-ngx.fullname" .ctx }}-{{ .name }}{{ end }}
{{- end }}

{{- define "paperless-ngx.tikaActive" -}}
{{- if and .Values.tika.enabled .Values.gotenberg.enabled }}true{{ end }}
{{- end }}

{{/* Environment list for every container that runs Paperless code. */}}
{{- define "paperless-ngx.env" -}}
{{- $fullname := include "paperless-ngx.fullname" . -}}
{{- $env := list -}}
{{- $env = append $env (dict "name" "PAPERLESS_DBENGINE" "value" "postgresql") -}}
{{- $env = append $env (dict "name" "PAPERLESS_DBHOST" "value" (required "database.host is required" .Values.database.host)) -}}
{{- $env = append $env (dict "name" "PAPERLESS_DBPORT" "value" (.Values.database.port | toString)) -}}
{{- $env = append $env (dict "name" "PAPERLESS_DBNAME" "value" .Values.database.name) -}}
{{- if .Values.database.options -}}
{{- $env = append $env (dict "name" "PAPERLESS_DB_OPTIONS" "value" .Values.database.options) -}}
{{- end -}}
{{- if .Values.valkey.enabled -}}
{{- $env = append $env (dict "name" "PAPERLESS_REDIS" "value" (printf "redis://%s-valkey.%s.svc.cluster.local:6379" $fullname .Release.Namespace)) -}}
{{- end -}}
{{- if .Values.config.url -}}
{{- $env = append $env (dict "name" "PAPERLESS_URL" "value" .Values.config.url) -}}
{{- end -}}
{{- $env = append $env (dict "name" "PAPERLESS_TIME_ZONE" "value" .Values.config.timeZone) -}}
{{- $env = append $env (dict "name" "PAPERLESS_OCR_LANGUAGE" "value" .Values.config.ocrLanguage) -}}
{{- $env = append $env (dict "name" "PAPERLESS_TASK_WORKERS" "value" (.Values.config.taskWorkers | toString)) -}}
{{- $env = append $env (dict "name" "PAPERLESS_THREADS_PER_WORKER" "value" (.Values.config.threadsPerWorker | toString)) -}}
{{- $env = append $env (dict "name" "PAPERLESS_WEBSERVER_WORKERS" "value" (.Values.config.webserverWorkers | toString)) -}}
{{- if .Values.config.behindProxy -}}
{{- $env = append $env (dict "name" "PAPERLESS_PROXY_SSL_HEADER" "value" "[\"HTTP_X_FORWARDED_PROTO\", \"https\"]") -}}
{{- $env = append $env (dict "name" "PAPERLESS_USE_X_FORWARD_HOST" "value" "true") -}}
{{- end -}}
{{- if include "paperless-ngx.tikaActive" . -}}
{{- $env = append $env (dict "name" "PAPERLESS_TIKA_ENABLED" "value" "true") -}}
{{- $env = append $env (dict "name" "PAPERLESS_TIKA_ENDPOINT" "value" (printf "http://%s-tika:9998" $fullname)) -}}
{{- $env = append $env (dict "name" "PAPERLESS_TIKA_GOTENBERG_ENDPOINT" "value" (printf "http://%s-gotenberg:3000" $fullname)) -}}
{{- end -}}
{{- if .Values.oidc.enabled -}}
{{- $env = append $env (dict "name" "PAPERLESS_APPS" "value" "allauth.socialaccount.providers.openid_connect") -}}
{{- $env = append $env (dict "name" "PAPERLESS_SOCIAL_AUTO_SIGNUP" "value" "true") -}}
{{- $env = append $env (dict "name" "PAPERLESS_DISABLE_REGULAR_LOGIN" "value" (.Values.oidc.disableRegularLogin | toString)) -}}
{{- end -}}
{{- range .Values.extraEnv -}}
{{- $env = append $env . -}}
{{- end -}}
{{- toYaml $env -}}
{{- end }}

{{- define "paperless-ngx.envFrom" -}}
{{- $from := list -}}
{{- range .Values.existingSecrets -}}
{{- $from = append $from (dict "secretRef" (dict "name" .)) -}}
{{- end -}}
{{- if $from }}{{ toYaml $from }}{{ else }}[]{{ end }}
{{- end }}

{{- define "paperless-ngx.podSecurityContext" -}}
runAsNonRoot: true
runAsUser: {{ .Values.podSecurity.runAsUser }}
runAsGroup: {{ .Values.podSecurity.runAsGroup }}
fsGroup: {{ .Values.podSecurity.runAsGroup }}
seccompProfile:
  type: RuntimeDefault
{{- end }}
