# Changelog

## [2.0.0](https://github.com/Sironite/helm-paperless-ngx/compare/paperless-ngx-v1.1.0...paperless-ngx-v2.0.0) (2026-12-30)


### ⚠ BREAKING CHANGES

* **deps:** update docker.io/gotenberg/gotenberg docker tag to v9 ([#7](https://github.com/Sironite/helm-paperless-ngx/issues/7))
* **deps:** update docker.io/valkey/valkey docker tag to v9 ([#8](https://github.com/Sironite/helm-paperless-ngx/issues/8))

### Features

* **deps:** update docker.io/gotenberg/gotenberg docker tag to v9 ([#7](https://github.com/Sironite/helm-paperless-ngx/issues/7)) ([7c779d5](https://github.com/Sironite/helm-paperless-ngx/commit/7c779d52bb21be4e4810f95aa4f74a35207c16be))
* **deps:** update docker.io/valkey/valkey docker tag to v9 ([#8](https://github.com/Sironite/helm-paperless-ngx/issues/8)) ([16633b8](https://github.com/Sironite/helm-paperless-ngx/commit/16633b8c15ef4412d9fcb659b3d72e12d1f82ba8))

## [1.1.0](https://github.com/Sironite/helm-paperless-ngx/compare/paperless-ngx-v1.0.1...paperless-ngx-v1.1.0) (2026-12-30)


### Features

* **deps:** update docker.io/apache/tika docker tag to v3.4.0.0 ([#3](https://github.com/Sironite/helm-paperless-ngx/issues/3)) ([a2eef08](https://github.com/Sironite/helm-paperless-ngx/commit/a2eef084c58b5c652ef011dd3b35a819514a408b))
* **deps:** update docker.io/gotenberg/gotenberg docker tag to v8.40 ([#4](https://github.com/Sironite/helm-paperless-ngx/issues/4)) ([a47565b](https://github.com/Sironite/helm-paperless-ngx/commit/a47565b54b5914713ac412f9cba34bca99118edd))

## [1.0.1](https://github.com/Sironite/helm-paperless-ngx/compare/paperless-ngx-v1.0.0...paperless-ngx-v1.0.1) (2026-12-24)


### Bug Fixes

* send a Host header in probes and use the full OIDC discovery URL in the example ([6364b54](https://github.com/Sironite/helm-paperless-ngx/commit/6364b54cab52e58059b3154ca6b74cf51bb54def))

## 1.0.0 (2026-12-24)


### Features

* initial Paperless-ngx chart ([abd9fd1](https://github.com/Sironite/helm-paperless-ngx/commit/abd9fd146201ab31b7d6f749b2ac31b660d07825))


### Bug Fixes

* restore restic snapshots to / so the export lands in its original path ([b11c205](https://github.com/Sironite/helm-paperless-ngx/commit/b11c205db9949461e3091953c55a3e70b80659e1))
