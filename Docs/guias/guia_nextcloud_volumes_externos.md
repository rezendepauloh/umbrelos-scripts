🌐 **Language / Idioma:** **English** | [Português (PT-BR)](guia_nextcloud_volumes_externos.pt-BR.md)

# Guide: Restoring Nextcloud External Volumes After Updates

## Why Does the Error Happen?

In our homelab, Nextcloud's **`Compartilhado`** (`/storage/shared`) and **`Meus Arquivos`** (`/storage/users`) folders are mapped directly to **`disk2`** (`/home/umbrel/umbrel/external/disk2/`).

When **Nextcloud is updated via the umbrelOS App Store**, Umbrel overwrites `/home/umbrel/umbrel/app-data/nextcloud/docker-compose.yml` with the default store template, removing the custom `/storage/users` and `/storage/shared` volumes.

As a result, the Nextcloud client (Pop!_OS / Desktop / Mobile) starts displaying:
- `Compartilhado: The folder is not accessible on the server.`
- `Meus Arquivos: The folder is not accessible on the server.`

> **Important:** The data on `disk2` is not lost; only the mount mapping inside the `nextcloud_web_1` container was removed by the update.

---

## How to Fix Quickly

Run the utility script [fix_nextcloud_volumes.sh](../../scripts/utils/fix_nextcloud_volumes.sh) directly **on Pop!_OS** (it detects the environment and connects via SSH automatically) or **on the Mini PC**:

```bash
./scripts/utils/fix_nextcloud_volumes.sh
```

### What the script does:
1. Checks whether `/storage/users` and `/storage/shared` are missing from `/home/umbrel/umbrel/app-data/nextcloud/docker-compose.yml`.
2. Re-injects both volumes into the `web` and `cron` services (supporting both modern umbrelOS 2.0 syntax and classic 1.x syntax).
3. Cleanly restarts the Nextcloud app via `umbreld client apps.restart.mutate --appId nextcloud`.
4. Validates that `/storage/users` and `/storage/shared` are mounted and accessible inside the `nextcloud_web_1` container.

---

## Automatic Prevention on Boot

The `/data/bin/homelab-daemon.sh` daemon also automatically checks and re-injects these volumes during server startup. If the issue happens immediately after an App Store update without rebooting the Mini PC, simply run the command above.
