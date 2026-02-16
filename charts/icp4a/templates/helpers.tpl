{{/*
Registry for all images
*/}}

{{- define "icp4a.image-registry" -}}
{{- if and (eq .Values.global.clusterType "eks") (not .Values.global.imageRegistry) }}
{{- .Values.global.aws.accountId }}.dkr.ecr.{{ .Values.global.aws.region }}.amazonaws.com
{{- else }}
{{- .Values.global.imageRegistry }}
{{- end }}
{{- end }}


{{/*
Operator image
*/}}

{{- define "icp4a.operator-image" -}}
{{- if .Values.operator.image.tag -}}
{{ include "icp4a.image-registry" . }}/{{ required "Setting value 'icp4a.operator.image.repository' is required!" .Values.operator.image.repository }}:{{ .Values.operator.image.tag }}
{{-  else if .Values.globalImageTag -}}
{{ include "icp4a.image-registry" . }}/{{ required "Setting value 'icp4a.operator.image.repository' is required!" .Values.operator.image.repository }}:{{ .Values.globalImageTag }}
{{- else -}}
{{ include "icp4a.image-registry" . }}/{{ required "Setting value 'icp4a.operator.image.repository' is required!" .Values.operator.image.repository }}:{{ .Chart.AppVersion }}
{{- end -}}
{{- end -}}


{{/*
SAP Libraries Provider image
*/}}

{{- define "icp4a.saplibs-provider-image" -}}
{{- if eq .Values.iccsap.sapLibraries.provisioningMode "container" -}}
{{ include "icp4a.image-registry" . }}/{{ required "Setting value 'icp4a.iccsap.sapLibraries.container.image.repository' is required!" .Values.iccsap.sapLibraries.container.image.repository }}:{{ required "Setting value '.Values.iccsap.sapLibraries.container.image.tag' is required!" .Values.iccsap.sapLibraries.container.image.tag }}
{{- end -}}
{{- end }}

{{/*
Keytool image
*/}}

{{- define "icp4a.keytool-image-repo" -}}
{{ include "icp4a.image-registry" . }}/{{ required "Setting value 'icp4a.keytool.image.repository' is required!" .Values.keytool.image.repository }}
{{- end }}

{{- define "icp4a.keytool-image-tag" -}}
{{- if .Values.keytool.image.tag -}}
{{ .Values.keytool.image.tag }}
{{-  else if .Values.globalImageTag -}}
{{ .Values.globalImageTag }}
{{- else -}}
{{ .Chart.AppVersion }}
{{- end -}}
{{- end }}

{{/*
CPE image
*/}}

{{- define "icp4a.cpe-image-repo" -}}
{{ include "icp4a.image-registry" . }}/{{ required "Setting value 'icp4a.cpe.image.repository' is required!" .Values.cpe.image.repository }}
{{- end }}

{{- define "icp4a.cpe-image-tag" -}}
{{- if .Values.cpe.image.tag -}}
{{ .Values.cpe.image.tag }}
{{-  else if .Values.globalImageTag -}}
{{ .Values.globalImageTag }}
{{- else -}}
{{ .Chart.AppVersion }}
{{- end -}}
{{- end }}


{{/*
ICN image
*/}}

{{- define "icp4a.icn-image-repo" -}}
{{ include "icp4a.image-registry" . }}/{{ required "Setting value 'icp4a.icn.image.repository' is required!" .Values.icn.image.repository }}
{{- end }}

{{- define "icp4a.icn-image-tag" -}}
{{- if .Values.icn.image.tag -}}
{{ .Values.icn.image.tag }}
{{-  else if .Values.globalImageTag -}}
{{ .Values.globalImageTag }}
{{- else -}}
{{ .Chart.AppVersion }}
{{- end -}}
{{- end }}


{{/*
GraphQL image
*/}}

{{- define "icp4a.graphql-image-repo" -}}
{{ include "icp4a.image-registry" . }}/{{ required "Setting value 'icp4a.graphql.image.repository' is required!" .Values.graphql.image.repository }}
{{- end }}

{{- define "icp4a.graphql-image-tag" -}}
{{- if .Values.graphql.image.tag -}}
{{ .Values.graphql.image.tag }}
{{-  else if .Values.globalImageTag -}}
{{ .Values.globalImageTag }}
{{- else -}}
{{ .Chart.AppVersion }}
{{- end -}}
{{- end }}


{{/*
CSS image
*/}}

{{- define "icp4a.css-image-repo" -}}
{{ include "icp4a.image-registry" . }}/{{ required "Setting value 'icp4a.css.image.repository' is required!" .Values.css.image.repository }}
{{- end }}

{{- define "icp4a.css-image-tag" -}}
{{- if .Values.css.image.tag -}}
{{ .Values.css.image.tag }}
{{-  else if .Values.globalImageTag -}}
{{ .Values.globalImageTag }}
{{- else -}}
{{ .Chart.AppVersion }}
{{- end -}}
{{- end }}



{{/*
ICCSAP image
*/}}

{{- define "icp4a.iccsap-image-repo" -}}
{{ include "icp4a.image-registry" . }}/{{ required "Setting value 'icp4a.iccsap.image.repository' is required!" .Values.iccsap.image.repository }}
{{- end }}

{{- define "icp4a.iccsap-image-tag" -}}
{{- if .Values.iccsap.image.tag -}}
{{ .Values.iccsap.image.tag }}
{{-  else if .Values.globalImageTag -}}
{{ .Values.globalImageTag }}
{{- else -}}
{{ .Chart.AppVersion }}
{{- end -}}
{{- end }}

{{/*
IER image
*/}}

{{- define "icp4a.ier-image-repo" -}}
{{ include "icp4a.image-registry" . }}/{{ required "Setting value 'icp4a.ier.image.repository' is required!" .Values.ier.image.repository }}
{{- end }}

{{- define "icp4a.ier-image-tag" -}}
{{- if .Values.ier.image.tag -}}
{{ .Values.ier.image.tag }}
{{-  else if .Values.globalImageTag -}}
{{ .Values.globalImageTag }}
{{- else -}}
{{ .Chart.AppVersion }}
{{- end -}}
{{- end }}

{{/*
Task Manager image
*/}}

{{- define "icp4a.tm-image-repo" -}}
{{ include "icp4a.image-registry" . }}/{{ required "Setting value 'icp4a.tm.image.repository' is required!" .Values.tm.image.repository }}
{{- end }}

{{- define "icp4a.tm-image-tag" -}}
{{- if .Values.tm.image.tag -}}
{{ .Values.tm.image.tag }}
{{-  else if .Values.globalImageTag -}}
{{ .Values.globalImageTag }}
{{- else -}}
{{ .Chart.AppVersion }}
{{- end -}}
{{- end }}


{{/*
Generate a list of required volumes depending on the components enabled
(If you modify this helper template: To change the value an existing list variable in a condition, use '=' instead of ':=')
*/}}
{{- define "icp4a.volume-list" -}}
{{- $volumeList := list "shared-volume" "shared-log-volume" "operator-shared-pvc" "cpe-cfgstore" "cpe-logstore" "cpe-filestore" "cpe-icmrulesstore" "cpe-textextstore" "cpe-bootstrapstore" "cpe-fnlogstore" -}}
{{- $volumeListIcn := list "icn-cfgstore" "icn-logstore" "icn-pluginstore" "icn-vw-cachestore" "icn-vw-logstore" "icn-asperastore" -}}
{{- $volumeListGraphql := list "graphql-cfgstore" "graphql-logstore" -}}
{{- $volumeListCss := list "css-cfgstore" "css-customstore" "css-indexstore" "css-logstore" "css-tempstore" -}}
{{- $volumeListIccsap := list "iccsap-instance" "iccsap-logstore" "tsm-setup" -}}
{{- $volumeListTm := list "tm-cfgstore" "tm-logstore" "tm-pluginstore" -}}
{{- $volumeListIer := list "ier-instance" "ier-logstore" -}}
{{- if eq .Values.icn.enabled true -}}
{{- $volumeList = concat $volumeList $volumeListIcn -}}
{{- end -}}
{{- if eq .Values.graphql.enabled true -}}
{{- $volumeList = concat $volumeList $volumeListGraphql -}}
{{- end -}}
{{- if eq .Values.css.enabled true -}}
{{- $volumeList = concat $volumeList $volumeListCss -}}
{{- end -}}
{{- if eq .Values.iccsap.enabled true -}}
{{- $volumeList = concat $volumeList $volumeListIccsap -}}
{{- end -}}
{{- if eq .Values.ier.enabled true -}}
{{- $volumeList = concat $volumeList $volumeListIer -}}
{{- end -}}
{{- if eq .Values.tm.enabled true -}}
{{- $volumeList = concat $volumeList $volumeListTm -}}
{{- end -}}
{{ join "," $volumeList }}
{{- end -}}
