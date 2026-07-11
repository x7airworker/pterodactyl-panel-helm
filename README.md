# Pterodactyl Helm Chart

Helm chart for deploying the [Pterodactyl Panel](https://github.com/pterodactyl/panel) on Kubernetes, with optional in-chart MySQL and Redis.

## What This Chart Deploys

- Pterodactyl Panel Deployment + Service
- Pterodactyl environment Secret (mounted with `envFrom`)
- Init container that runs database migrations on startup:
	- `php artisan migrate --seed --force`
- Optional MySQL Deployment + Service + Secret + PVC
- Optional Redis Deployment + Service + PVC
- Optional Ingress

## Prerequisites

- Kubernetes cluster
- Helm 3.x

## Install

```bash
helm install pterodactyl . \
	--namespace pterodactyl \
	--create-namespace
```

## Upgrade

```bash
helm upgrade pterodactyl . \
	--namespace pterodactyl
```

## Uninstall

```bash
helm uninstall pterodactyl --namespace pterodactyl
```

## Quick Start Configuration

At minimum you should override sensitive defaults:

```yaml
pterodactyl:
	env:
		app:
			key: "base64:REPLACE_ME"
		db:
			password: "REPLACE_ME"
		hashids:
			salt: "REPLACE_ME"

mysql:
	auth:
		password: "REPLACE_ME"
		rootPassword: "REPLACE_ME"
```

Install with your own values file:

```bash
helm upgrade --install pterodactyl . \
	--namespace pterodactyl \
	--create-namespace \
	-f values.yaml
```

## Ingress and APP_URL

If `pterodactyl.env.app.url` is empty, APP_URL is auto-inferred as follows:

- If ingress is enabled, APP_URL uses the first ingress host
- Uses `https://` when `ingress.tls` is configured, otherwise `http://`
- If ingress is disabled, fallback is `http://<release-fullname>`

Example:

```yaml
ingress:
	enabled: true
	className: nginx
	hosts:
		- host: pterodactyl.example.com
			paths:
				- path: /
					pathType: ImplementationSpecific
	tls:
		- secretName: pterodactyl-tls
			hosts:
				- pterodactyl.example.com
```

## Database and Redis Modes

### Option A: Use in-chart MySQL and Redis (default)

```yaml
mysql:
	enabled: true

redis:
	enabled: true
```

When enabled, empty panel env fields are auto-inferred:

- `pterodactyl.env.db.host` -> `<release>-mysql`
- `pterodactyl.env.db.port` -> `mysql.service.port`
- `pterodactyl.env.db.database/username/password` -> `mysql.auth.*`
- `pterodactyl.env.redis.host` -> `<release>-redis`
- `pterodactyl.env.redis.port` -> `redis.service.port`
- `pterodactyl.env.redis.password` -> `redis.auth.password` (or `"null"` when empty)

### Option B: Use external MySQL and Redis

```yaml
mysql:
	enabled: false

redis:
	enabled: false

pterodactyl:
	env:
		db:
			host: mysql.example.internal
			port: "3306"
			database: panel
			username: pterodactyl
			password: "REPLACE_ME"
		redis:
			host: redis.example.internal
			port: "6379"
			password: ""
```

## Persistence

MySQL and Redis persistence are enabled by default with PVCs.

```yaml
mysql:
	persistence:
		enabled: true
		accessModes: [ReadWriteOnce]
		size: 10Gi
		storageClass: ""

redis:
	persistence:
		enabled: true
		accessModes: [ReadWriteOnce]
		size: 10Gi
		storageClass: ""
```

Set `storageClass` to your cluster class name, or leave empty for the cluster default.

## Important Values

| Key | Description | Default |
|---|---|---|
| `replicaCount` | Pterodactyl panel replicas | `1` |
| `image.repository` | Panel image repository | `ghcr.io/pterodactyl/panel` |
| `image.tag` | Panel image tag | `latest` |
| `service.type` | Panel Service type | `ClusterIP` |
| `service.port` | Panel Service port | `80` |
| `ingress.enabled` | Enable Ingress | `false` |
| `pterodactyl.env.app.key` | Laravel APP_KEY | `base64:change-me` |
| `pterodactyl.env.db.*` | Panel DB settings | See values file |
| `pterodactyl.env.redis.*` | Panel Redis settings | See values file |
| `mysql.enabled` | Deploy in-chart MySQL | `true` |
| `mysql.auth.*` | MySQL credentials | See values file |
| `mysql.persistence.enabled` | Enable MySQL PVC | `true` |
| `redis.enabled` | Deploy in-chart Redis | `true` |
| `redis.auth.password` | Redis password (`--requirepass`) | `""` |
| `redis.persistence.enabled` | Enable Redis PVC | `true` |

## Validate Chart

```bash
helm lint .
```

## Notes

- This chart currently uses Deployment resources for MySQL and Redis (not StatefulSets).
- Secrets are generated from Helm values. For production, consider integrating with an external secret manager workflow.
