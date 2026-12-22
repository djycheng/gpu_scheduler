{{- define "vllm.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" -}}
{{- end -}}

{{- define "vllm.fullname" -}}
{{- if .Values.fullnameOverride -}}
{{- .Values.fullnameOverride | trunc 63 | trimSuffix "-" -}}
{{- else -}}
{{- $name := default .Chart.Name .Values.nameOverride -}}
{{- if contains $name .Release.Name -}}
{{- .Release.Name | trunc 63 | trimSuffix "-" -}}
{{- else -}}
{{- printf "%s-%s" .Release.Name $name | trunc 63 | trimSuffix "-" -}}
{{- end -}}
{{- end -}}
{{- end -}}

{{- define "vllm.selectorLabels" -}}
app.kubernetes.io/name: {{ include "vllm.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end -}}

{{- define "vllm.labels" -}}
helm.sh/chart: {{ printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
{{ include "vllm.selectorLabels" . }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end -}}

{{- define "vllm.secretName" -}}
{{- default (include "vllm.fullname" .) .Values.existingSecret -}}
{{- end -}}

{{- define "vllm.claimName" -}}
{{- default (include "vllm.fullname" .) .Values.persistence.existingClaim -}}
{{- end -}}

{{/* Builds the `vllm serve ...` command line from values. */}}
{{- define "vllm.serveCommand" -}}
{{- $served := default .Values.model.name .Values.model.servedName -}}
{{- $a := list "vllm" "serve" (.Values.model.name | quote)
      "--host" "0.0.0.0" "--port" "8000"
      "--served-model-name" ($served | quote)
      "--dtype" .Values.model.dtype
      "--max-model-len" (.Values.model.maxModelLen | int64 | toString)
      "--gpu-memory-utilization" (.Values.model.gpuMemoryUtilization | toString) -}}
{{- if .Values.model.trustRemoteCode -}}{{- $a = append $a "--trust-remote-code" -}}{{- end -}}
{{- if .Values.model.enforceEager -}}{{- $a = append $a "--enforce-eager" -}}{{- end -}}
{{- if .Values.model.reasoningParser -}}{{- $a = append $a "--reasoning-parser" -}}{{- $a = append $a .Values.model.reasoningParser -}}{{- end -}}
{{- range .Values.model.extraArgs -}}{{- $a = append $a . -}}{{- end -}}
{{- join " " $a -}}
{{- end -}}
