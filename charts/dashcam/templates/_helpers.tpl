{{- define "dashcam.fullname" -}}
{{- if contains .Chart.Name .Release.Name -}}
{{- .Release.Name | trunc 52 | trimSuffix "-" -}}
{{- else -}}
{{- printf "%s-%s" .Release.Name .Chart.Name | trunc 52 | trimSuffix "-" -}}
{{- end -}}
{{- end -}}

{{- define "dashcam.selector" -}}
app.kubernetes.io/name: {{ .Chart.Name }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end -}}

{{- define "dashcam.labels" -}}
{{ include "dashcam.selector" . }}
app.kubernetes.io/version: {{ .Values.image.tag | default .Chart.AppVersion | quote }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
helm.sh/chart: {{ .Chart.Name }}-{{ .Chart.Version }}
{{- end -}}

{{- define "dashcam.footageClaim" -}}
{{- .Values.footage.existingClaim | default (printf "%s-footage" (include "dashcam.fullname" .)) -}}
{{- end -}}

{{- define "dashcam.dataClaim" -}}
{{- .Values.data.existingClaim | default (printf "%s-data" (include "dashcam.fullname" .)) -}}
{{- end -}}

{{- /* Volumes belong to the whole cluster, so the name has the namespace in it. */ -}}
{{- define "dashcam.footageVolume" -}}
{{- printf "%s-%s-footage" .Release.Namespace (include "dashcam.fullname" .) -}}
{{- end -}}

{{- define "dashcam.footageAccess" -}}
{{- ternary "ReadOnlyMany" "ReadWriteMany" .Values.footage.readOnly -}}
{{- end -}}

{{- define "dashcam.check" -}}
{{- $f := .Values.footage -}}
{{- if not .Values.image.repository -}}
{{- fail "Set image.repository to where you pushed the image." -}}
{{- end -}}
{{- if and $f.existingClaim $f.nfs.server -}}
{{- fail "Set footage.nfs or footage.existingClaim, not both." -}}
{{- end -}}
{{- if not (or $f.existingClaim (and $f.nfs.server $f.nfs.path)) -}}
{{- fail "Set footage.nfs.server and footage.nfs.path, or footage.existingClaim." -}}
{{- end -}}
{{- if and .Values.stitching.deleteSource $f.readOnly -}}
{{- fail "stitching.deleteSource needs footage.readOnly: false." -}}
{{- end -}}
{{- end -}}
