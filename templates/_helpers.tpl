{{/*
Registry for all images
*/}}

{{- define "adore.image-registry" -}}
{{- if and (eq .Values.global.clusterType "eks") (not .Values.global.imageRegistry) }}
{{- .Values.global.aws.accountId }}.dkr.ecr.{{ .Values.global.aws.region }}.amazonaws.com
{{- else }}
{{- .Values.global.imageRegistry }}
{{- end }}
{{- end }}


{{/*
Expand the name of the chart.
*/}}
{{- define "adore.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Create a default fully qualified app name.
We truncate at 63 chars because some Kubernetes name fields are limited to this (by the DNS naming spec).
If release name contains chart name it will be used as a full name.
*/}}
{{- define "adore.fullname" -}}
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
{{- define "adore.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Common labels
*/}}
{{- define "adore.labels" -}}
helm.sh/chart: {{ include "adore.chart" . }}
{{ include "adore.selectorLabels" . }}
{{- if .Chart.AppVersion }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
{{- end }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end }}

{{/*
Selector labels
*/}}
{{- define "adore.selectorLabels" -}}
app.kubernetes.io/name: {{ include "adore.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}

{{/*
Create the name of the service account to use
*/}}
{{- define "adore.serviceAccountName" -}}
{{- if .Values.serviceAccount.create }}
{{- default (include "adore.fullname" .) .Values.serviceAccount.name }}
{{- else }}
{{- default "default" .Values.serviceAccount.name }}
{{- end }}
{{- end }}

{{/*
Settings for Container Images of P8 Init Jobs 
*/}}
{{- define "adore.p8InitJobImageConfiguration" -}}
image: {{ include "adore.image-registry" . }}/{{ required "Setting value 'global.p8Configuration.image.repository' is required!" .Values.global.p8Configuration.image.repository }}:{{ required "Setting value 'global.p8Configuration.image.tag' is required!" .Values.global.p8Configuration.image.tag }}
imagePullPolicy: {{ .Values.global.p8Configuration.image.pullPolicy }}
{{- end }}

{{/*
Settings for Container Images of ICN Init Jobs 
*/}}
{{- define "adore.icnInitJobImageConfiguration" -}}
image: {{ include "adore.image-registry" . }}/{{ required "Setting value 'global.icnConfiguration.image.repository' is required!" .Values.global.icnConfiguration.image.repository }}:{{ required "Setting value 'global.icnConfiguration.image.tag' is required!" .Values.global.icnConfiguration.image.tag }}
imagePullPolicy: {{ .Values.global.icnConfiguration.image.pullPolicy }}
{{- end }}


{{/*
InitJob-related Env Vars for P8 Init Jobs 
*/}}
{{- define "adore.p8InitJobEnv" -}}
- name: timeout
  value: "{{ .Values.global.initJobs.env.timeout }}"
- name: waitInterval
  value: "{{ .Values.global.initJobs.env.waitInterval }}"
{{- end }}


{{/*
LDAP-related Env Vars for P8 Init Jobs 
*/}}
{{- define "adore.p8InitLdapEnv" -}}
- name: ldaphost
  value: {{ .Release.Name }}-openldap
- name:  ldapport
  value: "1389"
- name:  ldapuser
  value: "cn=admin,dc=example,dc=org"
- name:  ldappassword
  valueFrom:
    secretKeyRef:
      name: {{ .Release.Name }}-openldap
      key:  adminpassword
{{- end }}

{{/*
CPE-related Env Vars for P8 Init Jobs 
*/}}
{{- define "adore.p8InitCpeEnv" -}}
- name: systemadmingroup
  value: {{ .Values.global.p8Configuration.systemadmingroup }}
- name: dataadmingroup
  value: {{ .Values.global.p8Configuration.dataadmingroup }}
- name: servicegroup
  value: {{ .Values.global.p8Configuration.servicegroup }}
- name: p8host
  value: {{ .Release.Name }}-cpe-svc
- name: p8port
  value: "9080"
- name: p8domainname
  value: {{ .Release.Name }}adore
- name: prefix
  value: {{ .Release.Name }}
{{- end }}

{{/*
User-related Env Vars for Init Jobs 
*/}}
{{- define "adore.p8UserSecretsEnv" -}}
- name:  p8admin
  valueFrom:
    secretKeyRef:
      {{ if .Values.global.existingSecrets.ibmFncm }}
      name: {{ .Values.global.existingSecrets.ibmFncm }}
      {{ else }}
      name: {{ .Release.Name }}-ibm-fncm
      {{ end }}
      key:  appLoginUsername
- name:  p8adminpassword
  valueFrom:
    secretKeyRef:
      {{ if .Values.global.existingSecrets.ibmFncm }}
      name: {{ .Values.global.existingSecrets.ibmFncm }}
      {{ else }}
      name: {{ .Release.Name }}-ibm-fncm
      {{ end }}
      key:  appLoginPassword
{{- end }}

{{/*
Pull Secret for P8 Init Jobs 
*/}}
{{- define "adore.p8InitPullSecret" -}}
{{ if .Values.global.p8Configuration.image.pullSecret }}
imagePullSecrets:
- name: {{ .Values.global.p8Configuration.image.pullSecret }}
{{ end }}
{{- end }}

{{/*
Image Pull Secrets List with 'name: ' prefix
*/}}
{{- define "adore.imagePullSecrets" -}}
- name: adore-pull-secret
{{- if .Values.global.secretManager.enabled }}
- name: adore-registry-asm
{{- else if .Values.global.existingSecrets.imagePullSecret }}
- name: {{ .Values.global.existingSecrets.imagePullSecret }}
{{ else if .Values.global.imagePullSecrets }}
{{- range $imagePullSecret := .Values.global.imagePullSecrets }}
- name: {{ $imagePullSecret.name }}
{{- end }}
{{- else }}
{{- range $imagePullSecret := .Values.global.existingSecrets.imagePullSecrets }}
- name: {{ $imagePullSecret.name }}
{{- end }}
{{- end }}
{{- end }} 

{{/*
Image Pull Secrets List without 'name: ' prefix
*/}}
{{- define "adore.imagePullSecrets-no-keys" -}}
- adore-pull-secret
{{- if .Values.global.secretManager.enabled }}
- adore-registry-asm
{{- else if .Values.global.existingSecrets.imagePullSecret }}
- {{ .Values.global.existingSecrets.imagePullSecret }}
{{ else if .Values.global.imagePullSecrets }}
{{- range $imagePullSecret := .Values.global.imagePullSecrets }}
- {{ $imagePullSecret.name }}
{{- end }}
{{- else }}
{{- range $imagePullSecret := .Values.global.existingSecrets.imagePullSecrets }}
- {{ $imagePullSecret.name }}
{{- end }}
{{- end }}
{{- end }} 
