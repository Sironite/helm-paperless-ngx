# paperless-ngx

[![Artifact Hub](https://img.shields.io/endpoint?url=https://artifacthub.io/badge/repository/helm-paperless-ngx)](https://artifacthub.io/packages/search?repo=helm-paperless-ngx)
[![Version: 0.1.0](https://img.shields.io/badge/Version-0.1.0-informational?style=flat-square)](https://github.com/Sironite/helm-paperless-ngx/releases/tag/paperless-ngx-v0.1.0) ![Type: application](https://img.shields.io/badge/Type-application-informational?style=flat-square) [![AppVersion: 3.6.3](https://img.shields.io/badge/AppVersion-3.6.3-informational?style=flat-square)](https://github.com/paperless-ngx/paperless-ngx/releases/tag/v3.6.3)

Paperless-ngx document archive on Kubernetes — with optional Valkey, Tika, Gotenberg, OIDC login and an encrypted weekly export

This chart deploys [Paperless-ngx](https://docs.paperless-ngx.com) as a single `Recreate` Deployment
with persistent volumes for data, media, consume and export. It needs an external PostgreSQL database.
Valkey (task broker), Tika and Gotenberg (Office and e-mail support), an HTTPRoute, ExternalSecrets,
Cilium network policies and an encrypted weekly export are optional.

## Usage

**Helm repo (GitHub Pages):**

```bash
helm repo add sironite https://sironite.github.io/helm-paperless-ngx
helm repo update
helm install paperless sironite/paperless-ngx \
  --namespace documents --create-namespace \
  -f my-values.yaml
```

**OCI (GHCR):**

```bash
helm install paperless oci://ghcr.io/sironite/paperless-ngx \
  --version 0.1.0 \
  --namespace documents --create-namespace \
  -f my-values.yaml
```

See [`values.yaml.example`](values.yaml.example) for a configuration with every feature enabled.

## Things that matter

- **PostgreSQL must be set explicitly.** The chart always sets `PAPERLESS_DBENGINE=postgresql`;
  set `database.host` and put `PAPERLESS_DBUSER` / `PAPERLESS_DBPASS` in a Secret listed in `existingSecrets`.
- **Service links are off.** A Service named like the release would otherwise inject `PAPERLESS_PORT`
  into the pod, which breaks startup.
- **Rootless.** The pod runs as a plain UID/GID (default 1000). Upstream cannot install extra OCR
  languages (`PAPERLESS_OCR_LANGUAGES`) rootless, so build a derived image that contains the Tesseract
  data and set `image.repository` / `image.tag` and `config.ocrLanguage`.
- **OIDC.** `oidc.enabled` activates the allauth OpenID Connect app. The provider JSON holds the client
  secret, so supply `PAPERLESS_SOCIALACCOUNT_PROVIDERS` through a Secret (the `externalSecrets` template
  support builds it from fetched values). Turn `oidc.disableRegularLogin` on only after OIDC login works.
- **The Django admin stays reachable.** `PAPERLESS_DISABLE_REGULAR_LOGIN` does not cover `/admin/`.
  `httpRoute.redirectPaths` redirects it to `/`; use `kubectl exec` and `manage.py` for break-glass access.
- **Export and restore.** The export CronJob runs `document_exporter` and stores the result in a restic
  repository (encrypted and deduplicated). It runs on the same node as Paperless because the volumes are
  ReadWriteOnce. Restore with `restic restore latest --target /usr/src/paperless/export` followed by
  `document_importer ../export` in an empty Paperless of the same version.

## Values

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| config | object | `{"behindProxy":true,"ocrLanguage":"eng","taskWorkers":1,"threadsPerWorker":2,"timeZone":"UTC","url":"","webserverWorkers":1}` | Core Paperless-ngx settings. |
| config.behindProxy | bool | `true` | Trust `X-Forwarded-Proto` and `X-Forwarded-Host` from the reverse proxy in front of Paperless. |
| config.ocrLanguage | string | `"eng"` | OCR languages, `+`-separated Tesseract codes (`PAPERLESS_OCR_LANGUAGE`). The default image ships eng, deu, fra, ita and spa only. |
| config.taskWorkers | int | `1` | Celery task workers (`PAPERLESS_TASK_WORKERS`). |
| config.threadsPerWorker | int | `2` | Threads per task worker (`PAPERLESS_THREADS_PER_WORKER`). |
| config.timeZone | string | `"UTC"` | Time zone (`PAPERLESS_TIME_ZONE`). |
| config.url | string | `""` | Public URL, without trailing slash (`PAPERLESS_URL`). Required for CSRF and CORS behind a reverse proxy. |
| config.webserverWorkers | int | `1` | Web server workers (`PAPERLESS_WEBSERVER_WORKERS`). |
| database | object | `{"host":"","name":"paperless","options":"","port":5432}` | PostgreSQL connection. Credentials (`PAPERLESS_DBUSER`, `PAPERLESS_DBPASS`) come from `existingSecrets`. |
| database.host | string | `""` | Database host (`PAPERLESS_DBHOST`). |
| database.name | string | `"paperless"` | Database name (`PAPERLESS_DBNAME`). |
| database.options | string | `""` | Driver options (`PAPERLESS_DB_OPTIONS`), e.g. `sslmode=require`. |
| database.port | int | `5432` | Database port (`PAPERLESS_DBPORT`). |
| existingSecrets | list | `[]` | Names of existing Secrets whose keys are all injected as environment variables (`envFrom`). Typically `PAPERLESS_SECRET_KEY`, `PAPERLESS_DBUSER`, `PAPERLESS_DBPASS` and the OIDC provider JSON. |
| export | object | `{"enabled":false,"existingSecret":"","image":{"pullPolicy":"IfNotPresent","repository":"docker.io/restic/restic","tag":"0.20.0"},"keepWeekly":8,"repository":"","resources":{"limits":{"memory":"2Gi"},"requests":{"cpu":"200m","memory":"512Mi"}},"schedule":"0 3 * * 0"}` | Weekly full export (`document_exporter`) pushed to an encrypted restic repository. |
| export.enabled | bool | `false` | Render the CronJob. |
| export.existingSecret | string | `""` | Name of an existing Secret with the restic environment: `RESTIC_PASSWORD` plus the S3 credentials (`AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`). |
| export.image.pullPolicy | string | `"IfNotPresent"` | Image pull policy. |
| export.image.repository | string | `"docker.io/restic/restic"` | Restic image repository. |
| export.image.tag | string | `"0.20.0"` | Restic image tag. |
| export.keepWeekly | int | `8` | Weekly snapshots to keep. |
| export.repository | string | `""` | Restic repository URL, e.g. `s3:https://s3.example.com/bucket/paperless-export`. |
| export.resources | object | `{"limits":{"memory":"2Gi"},"requests":{"cpu":"200m","memory":"512Mi"}}` | Resource requests and limits for the exporter and restic containers. |
| export.schedule | string | `"0 3 * * 0"` | Cron schedule. |
| externalSecrets | object | `{"enabled":false,"items":[]}` | ExternalSecret resources (External Secrets Operator). |
| externalSecrets.enabled | bool | `false` | Render the ExternalSecrets. |
| externalSecrets.items | list | `[]` | Secrets to create. Each item maps 1Password-style `remoteKey`/`remoteProperty` pairs onto Secret keys. `template` (optional) renders extra keys from the fetched values, e.g. `{"KEY": "{{ .clientId }}"}`. |
| extraEnv | list | `[]` | Extra environment variables for the Paperless container, as a list of `name`/`value` pairs. |
| fullnameOverride | string | `""` | Override the full resource name prefix. |
| gotenberg | object | `{"enabled":false,"image":{"pullPolicy":"IfNotPresent","repository":"docker.io/gotenberg/gotenberg","tag":"8.38"},"resources":{"limits":{"memory":"1Gi"},"requests":{"cpu":"100m","memory":"256Mi"}}}` | Gotenberg, converts Office documents and e-mail to PDF. Needs Tika as well. |
| gotenberg.enabled | bool | `false` | Deploy Gotenberg. |
| gotenberg.image.pullPolicy | string | `"IfNotPresent"` | Image pull policy. |
| gotenberg.image.repository | string | `"docker.io/gotenberg/gotenberg"` | Image repository. |
| gotenberg.image.tag | string | `"8.38"` | Image tag. |
| gotenberg.resources | object | `{"limits":{"memory":"1Gi"},"requests":{"cpu":"100m","memory":"256Mi"}}` | Resource requests and limits. |
| httpRoute | object | `{"enabled":false,"gateway":{"name":"","namespace":"","sectionName":""},"hostname":"","redirectPaths":["/admin"]}` | Gateway API HTTPRoute for Paperless. |
| httpRoute.enabled | bool | `false` | Render the HTTPRoute. |
| httpRoute.gateway | object | `{"name":"","namespace":"","sectionName":""}` | Gateway to attach to. |
| httpRoute.gateway.name | string | `""` | Gateway name. |
| httpRoute.gateway.namespace | string | `""` | Gateway namespace. |
| httpRoute.gateway.sectionName | string | `""` | Listener name (`sectionName`). |
| httpRoute.hostname | string | `""` | Hostname served by the route. |
| httpRoute.redirectPaths | list | `["/admin"]` | Path prefixes that are redirected to `/` instead of reaching Paperless. `/admin` is not covered by `oidc.disableRegularLogin`, so block it here. |
| image | object | `{"pullPolicy":"IfNotPresent","repository":"ghcr.io/paperless-ngx/paperless-ngx","tag":""}` | Paperless-ngx container image. Use a derived image when you need extra OCR languages in a rootless pod. |
| image.pullPolicy | string | `"IfNotPresent"` | Image pull policy. |
| image.repository | string | `"ghcr.io/paperless-ngx/paperless-ngx"` | Image repository. |
| image.tag | string | `""` | Image tag. Defaults to `Chart.appVersion` when empty. |
| nameOverride | string | `""` | Override the chart name used in resource names and labels. |
| namespace | object | `{"create":true,"labels":{}}` | Create the Namespace (with Pod Security labels) as part of the release. |
| namespace.create | bool | `true` | Render the Namespace resource. |
| namespace.labels | object | `{}` | Extra labels merged onto the Namespace, e.g. a gateway selector label. |
| networkPolicy | object | `{"cilium":{"database":{"matchLabels":{},"namespace":""},"defaultDeny":true,"enabled":false,"extraEgress":[],"extraIngress":[],"identityProvider":{"matchLabels":{},"namespace":"","port":443}}}` | NetworkPolicy configuration. |
| networkPolicy.cilium.database | object | `{"matchLabels":{},"namespace":""}` | Endpoint labels of the PostgreSQL pods Paperless may reach on port 5432. The namespace label is added from `database.namespace`. |
| networkPolicy.cilium.database.matchLabels | object | `{}` | Labels that select the PostgreSQL pods. |
| networkPolicy.cilium.database.namespace | string | `""` | Namespace of the PostgreSQL pods. |
| networkPolicy.cilium.defaultDeny | bool | `true` | Also render a namespace-wide default-deny policy (DNS egress stays open). Turn off when other workloads share the namespace. |
| networkPolicy.cilium.enabled | bool | `false` | Render CiliumNetworkPolicy resources (default deny for the namespace plus one policy per workload). Requires [Cilium CNI](https://cilium.io). |
| networkPolicy.cilium.extraEgress | list | `[]` | Extra egress rules for the Paperless pod. |
| networkPolicy.cilium.extraIngress | list | `[]` | Extra ingress rules for the Paperless pod. |
| networkPolicy.cilium.identityProvider | object | `{"matchLabels":{},"namespace":"","port":443}` | Identity provider (OIDC) Paperless may reach, as a Cilium endpoint selector plus the container port. |
| networkPolicy.cilium.identityProvider.matchLabels | object | `{}` | Labels that select the identity provider pods. |
| networkPolicy.cilium.identityProvider.namespace | string | `""` | Namespace of the identity provider pods. |
| networkPolicy.cilium.identityProvider.port | int | `443` | Container port (Cilium enforces after DNAT). |
| oidc | object | `{"disableRegularLogin":false,"enabled":false}` | OpenID Connect login through django-allauth. |
| oidc.disableRegularLogin | bool | `false` | Turn off the username and password form (`PAPERLESS_DISABLE_REGULAR_LOGIN`). Enable only after OIDC login works. Does not cover the Django admin. |
| oidc.enabled | bool | `false` | Enable the OIDC app (`PAPERLESS_APPS`) and auto sign-up. The provider JSON itself (`PAPERLESS_SOCIALACCOUNT_PROVIDERS`) must come from `existingSecrets` because it holds the client secret. |
| persistence | object | `{"consume":{"enabled":true,"existingClaim":"","size":"2Gi","storageClassName":""},"data":{"enabled":true,"existingClaim":"","size":"5Gi","storageClassName":""},"export":{"enabled":true,"existingClaim":"","size":"20Gi","storageClassName":""},"media":{"enabled":true,"existingClaim":"","size":"20Gi","storageClassName":""}}` | Persistent volumes. Mounted at `/usr/src/paperless/{data,media,consume,export}`. |
| persistence.consume.enabled | bool | `true` | Create the PersistentVolumeClaim. |
| persistence.consume.existingClaim | string | `""` | Use this existing claim instead of creating one. |
| persistence.consume.size | string | `"2Gi"` | Storage size. |
| persistence.consume.storageClassName | string | `""` | StorageClass name. Defaults to the cluster default when empty. |
| persistence.data.enabled | bool | `true` | Create the PersistentVolumeClaim. |
| persistence.data.existingClaim | string | `""` | Use this existing claim instead of creating one. |
| persistence.data.size | string | `"5Gi"` | Storage size. |
| persistence.data.storageClassName | string | `""` | StorageClass name. Defaults to the cluster default when empty. |
| persistence.export.enabled | bool | `true` | Create the PersistentVolumeClaim. Needed by the export CronJob. |
| persistence.export.existingClaim | string | `""` | Use this existing claim instead of creating one. |
| persistence.export.size | string | `"20Gi"` | Storage size. Must hold a full export of the archive. |
| persistence.export.storageClassName | string | `""` | StorageClass name. Defaults to the cluster default when empty. |
| persistence.media.enabled | bool | `true` | Create the PersistentVolumeClaim. |
| persistence.media.existingClaim | string | `""` | Use this existing claim instead of creating one. |
| persistence.media.size | string | `"20Gi"` | Storage size. |
| persistence.media.storageClassName | string | `""` | StorageClass name. Defaults to the cluster default when empty. |
| podSecurity | object | `{"runAsGroup":1000,"runAsUser":1000}` | User and group the pod runs as. Paperless runs rootless with a plain UID/GID. |
| podSecurity.runAsGroup | int | `1000` | Run as this group, and use it as fsGroup for the volumes. |
| podSecurity.runAsUser | int | `1000` | Run as this user. |
| resources | object | `{"limits":{"memory":"3Gi"},"requests":{"cpu":"500m","memory":"1Gi"}}` | Resource requests and limits for the Paperless container. |
| service | object | `{"annotations":{},"port":80,"type":"ClusterIP"}` | Kubernetes Service in front of Paperless. |
| service.annotations | object | `{}` | Annotations merged onto the Service. |
| service.port | int | `80` | Service port. |
| service.type | string | `"ClusterIP"` | Service type. |
| tika | object | `{"enabled":false,"image":{"pullPolicy":"IfNotPresent","repository":"docker.io/apache/tika","tag":"3.3.1.0"},"resources":{"limits":{"memory":"1Gi"},"requests":{"cpu":"100m","memory":"512Mi"}}}` | Apache Tika, text extraction for Office documents and e-mail. Needs Gotenberg as well. |
| tika.enabled | bool | `false` | Deploy Tika. |
| tika.image.pullPolicy | string | `"IfNotPresent"` | Image pull policy. |
| tika.image.repository | string | `"docker.io/apache/tika"` | Image repository. |
| tika.image.tag | string | `"3.3.1.0"` | Image tag. |
| tika.resources | object | `{"limits":{"memory":"1Gi"},"requests":{"cpu":"100m","memory":"512Mi"}}` | Resource requests and limits. |
| valkey | object | `{"enabled":true,"image":{"pullPolicy":"IfNotPresent","repository":"docker.io/valkey/valkey","tag":"8-alpine"},"resources":{"limits":{"memory":"256Mi"},"requests":{"cpu":"50m","memory":"64Mi"}}}` | Valkey (Redis-compatible) task broker, one replica, no persistence. |
| valkey.enabled | bool | `true` | Deploy Valkey. When false, point Paperless at your own broker with `extraEnv` (`PAPERLESS_REDIS`). |
| valkey.image.pullPolicy | string | `"IfNotPresent"` | Image pull policy. |
| valkey.image.repository | string | `"docker.io/valkey/valkey"` | Image repository. |
| valkey.image.tag | string | `"8-alpine"` | Image tag. |
| valkey.resources | object | `{"limits":{"memory":"256Mi"},"requests":{"cpu":"50m","memory":"64Mi"}}` | Resource requests and limits. |
