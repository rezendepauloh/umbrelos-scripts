🌐 **Language / Idioma:** **English** | [Português (PT-BR)](atualizacao_containers_docker.pt-BR.md)

# Homelab Docker Container Update Guide

This guide explains how to safely and automatically update all containers in the homelab's custom stacks (including **Dozzle**, **Dockge**, **Uptime Kuma**, **Arr-Stack**, **BeTor**, and **Tunnels**), as well as differentiating what is updated via script and what is updated through the umbrelOS App Store.

---

## 1. Unified Update Script

The repository already includes the canonical script:
- [`scripts/utils/homelab_atualizar_stacks.sh`](../../scripts/utils/homelab_atualizar_stacks.sh)

It can be run **directly from Pop!_OS (Desktop)** — connecting via SSH to the Mini PC (`192.168.0.8`) — or locally on the server itself.

### What it does:
1. Loads the canonical environment file (`/data/config.env`) and ensures the `.env` symlink exists.
2. Iterates through all custom stacks in `/home/umbrel/umbrelos-scripts/compose/`:
   - `management` (Dockge, **Dozzle**, Uptime Kuma, IT-Tools, Syncthing)
   - `arr-stack` (Jellyseerr, Radarr, Sonarr, Prowlarr, Bazarr, qBittorrent, Flaresolverr)
   - `tunnels` (zrok tunnels / remote access)
   - `betor` (BeTor API, Scrapyd, Workers, MongoDB, Redis)
3. Runs `docker compose --env-file /data/config.env pull` to download new images.
4. Runs `docker compose --env-file /data/config.env up -d` — **recreating only the containers that actually had an image update**, preserving volumes and configurations.
5. Removes old dangling images (`docker image prune -f`) to avoid wasting space on the NVMe.

---

## 2. How to Use (Pop!_OS)

In the repository root directory (`~/Documentos/DevProjects/Bash/umbrelos-scripts`):

### Full update (default)
```bash
./scripts/utils/homelab_atualizar_stacks.sh
```

### Simulation (`--dry-run`)
To only check which stacks would be checked without changing anything:
```bash
./scripts/utils/homelab_atualizar_stacks.sh --dry-run
```

### Update without removing old images (`--no-prune`)
```bash
./scripts/utils/homelab_atualizar_stacks.sh --no-prune
```

---

## 3. What About Official Umbrel App Store Apps?

Apps installed from the **umbrelOS App Store** (such as **Nextcloud**, **Jellyfin**, **Immich**, **AdGuard Home**, **Home Assistant**, **Tailscale**) are managed directly by the umbrelOS daemon.

- **Do not** manually update them via `docker compose pull` outside the store, because umbrelOS manages versions, database migrations, and its own volumes.
- To update them, access the umbrelOS web dashboard (`http://192.168.0.8` or `http://umbrel.local`) and click **Update** when an update is available.

---

## 4. Additional Cleanup and Post-Update Health

After updating the stacks, you can verify that all containers came up healthy with:
```bash
./scripts/utils/homelab_dashboard_saude.sh
```

If you need to perform a deeper cleanup of build cache or unused volumes:
```bash
./scripts/utils/homelab_limpeza_docker.sh
```
