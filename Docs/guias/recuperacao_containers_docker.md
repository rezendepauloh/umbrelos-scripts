🌐 **Language / Idioma:** **English** | [Português (PT-BR)](recuperacao_containers_docker.pt-BR.md)

<!-- doc-ref: scripts/utils/homelab_recuperar_containers.sh -->

# Docker Container Recovery (`homelab_recuperar_containers.sh`)

This guide explains how to diagnose and recover Docker containers stuck in a `restarting` loop, `exited`, `dead`, or `unhealthy` state on the umbrelOS Mini PC (`192.168.0.8`).

## Common Cause: Stale PID Files (e.g., `betor-scrapyd`)

After an abrupt shutdown or power outage, some services leave a stale PID file inside the container's writable layer. A classic example is `betor-scrapyd` (Twisted/Scrapyd):

```text
Another twistd server is running, PID 1
```

When Docker restarts the container, the new process is also PID `1`, sees the old `twistd.pid` file pointing to PID `1`, and aborts immediately. Recreating the container with `docker compose up -d --force-recreate` clears the stale writable layer and restores normal operation.

## Usage

The utility script [homelab_recuperar_containers.sh](../../scripts/utils/homelab_recuperar_containers.sh) can be executed from the **Pop!_OS Desktop** (connects via SSH to `umbrel@192.168.0.8`) or directly on the **Mini PC**:

| Command | Action |
| :--- | :--- |
| `./scripts/utils/homelab_recuperar_containers.sh --status` | Lists containers in `restarting`, `exited`, `dead`, or `unhealthy` state with their Compose metadata and last log lines (default). |
| `./scripts/utils/homelab_recuperar_containers.sh --fix` | Automatically recovers failing containers: runs `docker compose --env-file /data/config.env -f <compose> up -d --force-recreate <service>` for Compose services, or `docker restart` for standalone containers. |
| `./scripts/utils/homelab_recuperar_containers.sh --stack <name>` | Force-recreates all services of a specific custom stack under `compose/<name>/docker-compose.yml` (e.g., `betor`, `arr-stack`, `management`, `tunnels`). |
| `./scripts/utils/homelab_recuperar_containers.sh --help` | Shows usage and available flags. |

## Examples

### 1. Check for failing containers (Pop!_OS Desktop or Mini PC)
```bash
./scripts/utils/homelab_recuperar_containers.sh --status
```

### 2. Automatically recover all failing containers
```bash
./scripts/utils/homelab_recuperar_containers.sh --fix
```

### 3. Force-recreate the BeTor stack
```bash
./scripts/utils/homelab_recuperar_containers.sh --stack betor
```
