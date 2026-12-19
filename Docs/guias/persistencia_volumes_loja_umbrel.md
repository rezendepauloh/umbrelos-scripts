🌐 **Language / Idioma:** **English** | [Português (PT-BR)](persistencia_volumes_loja_umbrel.pt-BR.md)

# Volume and Bind Mount Persistence After umbrelOS App Store Updates

When official apps from the umbrelOS App Store (such as **Nextcloud** and **Jellyfin**) are updated through the dashboard, `umbreld` regenerates the app's `docker-compose.yml`. During this process, custom mappings (such as the `/storage/users` and `/storage/shared` volumes from `disk2` in Nextcloud) may be removed.

To solve this **automatically** (Option 1) and **manually on demand** (Option 3), the homelab includes two mechanisms integrated into `homelab-daemon.sh`.

<!-- doc-ref: scripts/daemons/homelab-daemon.sh::ensure_jellyfin_bind_mount -->
<!-- doc-ref: scripts/daemons/homelab-daemon.sh::ensure_immich_bind_mount -->
<!-- doc-ref: scripts/daemons/homelab-daemon.sh::ensure_nextcloud_volumes -->

---

## 1. Automatic Mode (`systemd.path` Watcher)

The server (`192.168.0.8`) has a `systemd` watcher monitoring the file `/home/umbrel/umbrel/app-data/nextcloud/docker-compose.yml`:

- **`.path` Unit:** `/etc/systemd/system/homelab-fix-mounts.path`
- **`.service` Unit:** `/etc/systemd/system/homelab-fix-mounts.service`

Whenever the Umbrel App Store updates Nextcloud and overwrites `docker-compose.yml`, `systemd` detects the change and automatically executes:

```bash
/data/bin/homelab-daemon.sh --fix-mounts
```

This fast mode (`--fix-mounts`) does **not** restart networking, Samba, or other custom stacks — it only checks and reapplies:
1. The **Jellyfin** media bind mount (`/home/umbrel/umbrel/external/disk1/media` → `/home/umbrel/umbrel/home/Downloads/media`).
2. The **Immich** photos/uploads bind mount (`/home/umbrel/umbrel/external/disk2/immich/upload` → `/home/umbrel/umbrel/app-data/immich/data/upload`).
3. The `disk2` volumes (`/storage/users` and `/storage/shared`) in **Nextcloud**'s `docker-compose.yml`, recreating the Nextcloud containers if they were removed.

---

## 2. Manual Mode (If Something Goes Wrong)

If after updating any app from the Umbrel App Store you notice that Nextcloud, Immich, or Jellyfin lost access to the external disks, simply run **directly from Pop!_OS (Desktop)**:

```bash
./scripts/utils/homelab_fix_mounts.sh
```

This script connects via SSH to the server (`umbrel@192.168.0.8`), runs `sudo /data/bin/homelab-daemon.sh --fix-mounts` using the local `config.env`, and displays the last lines of `/data/homelab-daemon.log`.

---

## 3. Verifying and Maintaining the Watcher on the Server

Useful commands on the **Mini PC via SSH (`umbrel@192.168.0.8`)**:

```bash
# Check if the automatic watcher is active
systemctl status homelab-fix-mounts.path

# View logs of the service that applies the fix
journalctl -u homelab-fix-mounts.service -n 20 --no-pager
```

> [!NOTE]
> Since the root partition (`/`) of umbrelOS is immutable (Rugix OS), after a major operating system version upgrade (e.g., `1.x` → `2.0`), verify with `systemctl status homelab-fix-mounts.path` that the units in `/etc/systemd/system/` remain active.
