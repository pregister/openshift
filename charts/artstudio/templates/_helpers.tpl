{{- define "artstudio.fullname" -}}
{{- if contains .Chart.Name .Release.Name -}}
{{- .Release.Name | trunc 52 | trimSuffix "-" -}}
{{- else -}}
{{- printf "%s-%s" .Release.Name .Chart.Name | trunc 52 | trimSuffix "-" -}}
{{- end -}}
{{- end -}}

{{- define "artstudio.selector" -}}
app.kubernetes.io/name: {{ .Chart.Name }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end -}}

{{- define "artstudio.labels" -}}
{{ include "artstudio.selector" . }}
app.kubernetes.io/version: {{ .Values.image.tag | default .Chart.AppVersion | quote }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
helm.sh/chart: {{ .Chart.Name }}-{{ .Chart.Version }}
{{- end -}}

{{- define "artstudio.dataClaim" -}}
{{- .Values.data.existingClaim | default (printf "%s-data" (include "artstudio.fullname" .)) -}}
{{- end -}}

{{- define "artstudio.check" -}}
{{- if not .Values.image.repository -}}
{{- fail "Set image.repository to where you pushed the image." -}}
{{- end -}}
{{- if and .Values.proxy.existingSecret (not .Values.proxy.address) -}}
{{- fail "proxy.existingSecret needs proxy.address." -}}
{{- end -}}
{{- if and .Values.mqtt.existingSecret (not .Values.mqtt.address) -}}
{{- fail "mqtt.existingSecret needs mqtt.address." -}}
{{- end -}}
{{- end -}}

{{/* The cluster chooses the host of a route without one. Nobody here knows it then, but
the router only passes on requests for that host. */}}
{{- define "artstudio.hosts" -}}
{{- $service := printf "%s.%s" (include "artstudio.fullname" .) .Release.Namespace -}}
{{- $hosts := concat .Values.hosts (list $service (printf "%s.svc" $service)) -}}
{{- if .Values.route.enabled -}}
{{- $hosts = append $hosts (.Values.route.host | default "*") -}}
{{- end -}}
{{- if .Values.ingress.enabled -}}
{{- $hosts = append $hosts .Values.ingress.host -}}
{{- end -}}
{{- join "," $hosts -}}
{{- end -}}
