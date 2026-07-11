{{/*
Expand the name of the chart.
*/}}
{{- define "..name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Create a default fully qualified app name.
We truncate at 63 chars because some Kubernetes name fields are limited to this (by the DNS naming spec).
If release name contains chart name it will be used as a full name.
*/}}
{{- define "..fullname" -}}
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

{{/*
Create chart name and version as used by the chart label.
*/}}
{{- define "..chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Common labels
*/}}
{{- define "..labels" -}}
helm.sh/chart: {{ include "..chart" . }}
{{ include "..selectorLabels" . }}
{{- if .Chart.AppVersion }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
{{- end }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end }}

{{/*
Selector labels
*/}}
{{- define "..selectorLabels" -}}
app.kubernetes.io/name: {{ include "..name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}

{{/*
Default APP_URL from ingress host when not explicitly set.
*/}}
{{- define "..pterodactylAppUrl" -}}
{{- if .Values.pterodactyl.env.app.url }}
{{- .Values.pterodactyl.env.app.url }}
{{- else if and .Values.ingress.enabled (gt (len .Values.ingress.hosts) 0) }}
{{- $host := (index .Values.ingress.hosts 0).host }}
{{- if .Values.ingress.tls }}https://{{ $host }}{{- else }}http://{{ $host }}{{- end }}
{{- else }}
{{- printf "http://%s" (include "..fullname" .) -}}
{{- end }}
{{- end }}

{{/*
Default MySQL host points at in-chart MySQL service when enabled.
*/}}
{{- define "..mysqlHost" -}}
{{- if .Values.pterodactyl.env.db.host }}
{{- .Values.pterodactyl.env.db.host }}
{{- else if .Values.mysql.enabled }}
{{- printf "%s-mysql" (include "..fullname" .) -}}
{{- else }}
mysql
{{- end }}
{{- end }}

{{/*
Default Redis host points at in-chart Redis service when enabled.
*/}}
{{- define "..redisHost" -}}
{{- if .Values.pterodactyl.env.redis.host }}
{{- .Values.pterodactyl.env.redis.host }}
{{- else if .Values.redis.enabled }}
{{- printf "%s-redis" (include "..fullname" .) -}}
{{- else }}
redis
{{- end }}
{{- end }}
