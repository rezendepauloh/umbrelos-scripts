🌐 **Language / Idioma:** **English** | [Português (PT-BR)](reparo-zrok.pt-BR.md)

# Public Tunnels Diagnostics and Repair (`zrok v2`)

This guide documents how to diagnose and automatically repair public zrok v2 tunnels (`zrok-karteman`, `zrok-diarios`, `zrok-investimentos`, `zrok-cloud`, and `zrok-jellyfin`) when they fail due to orphaned/stuck shares or API rate limits, using `scripts/utils/homelab_reparar_zrok.sh`.

<!-- doc-ref: scripts/utils/homelab_reparar_zrok.sh::find_share_token_for_name -->
<!-- doc-ref: scripts/utils/homelab_reparar_zrok.sh::delete_share_with_retry -->

## When to use

- One or more `zrok-*` containers appear as `Exited (1)` or `Exited (2)` after a power outage or abrupt reboot.
- Container logs show orphaned share conflicts:
  `name '<name>' in namespace 'public' is in use by share '<token>'; run 'zrok2 delete share <token>' to release it`.
- Container logs show API rate-limiting:
  `the zrok service is busy, retry shortly`.
- `scripts/utils/homelab_auditar_zrok.sh` reports HTTP `404` for a public tunnel after the boot stagger window (`~90s`).

## Execution (Pop!_OS or Mini PC)

The script automatically detects whether it is running locally on the Mini PC (`/data/zrok/.zrok2` present) or on Pop!_OS (executing commands remotely via SSH on `umbrel@192.168.0.8`).

### 1. Diagnostics (read-only)

```bash
./scripts/utils/homelab_reparar_zrok.sh --check
```

Checks:
- Current Docker container status for all 5 zrok tunnels.
- Active/orphaned share tokens mapped to each reserved name via `zrok2 overview --json`.
- Recent error logs for any stopped containers.

### 2. Automatic Repair

Repair all stopped/failed tunnels (skips containers already `Up`):

```bash
./scripts/utils/homelab_reparar_zrok.sh --repair
```

Repair a specific tunnel (accepts full container name or short alias: `karteman`, `diarios`, `investimentos`, `cloud`, `jellyfin`):

```bash
./scripts/utils/homelab_reparar_zrok.sh --repair jellyfin
```

Force recreation even if containers are currently running, with a custom anti-rate-limit cooldown:

```bash
./scripts/utils/homelab_reparar_zrok.sh --repair all --force --delay 20
```

## Validation

Because `compose/tunnels/docker-compose.yml` uses staggered boot delays (`20s` to `80s`), wait about `90s` after repair and run the auditor:

```bash
./scripts/utils/homelab_auditar_zrok.sh
```
