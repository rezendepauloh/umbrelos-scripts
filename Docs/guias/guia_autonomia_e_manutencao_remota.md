🌐 **Language / Idioma:** **English** | [Português (PT-BR)](guia_autonomia_e_manutencao_remota.pt-BR.md)

# 🛠️ Homelab Autonomy and Remote Maintenance Guide

> **Objective:** This manual documents the suite of executable scripts developed so you can diagnose, audit, and maintain your Mini PC (`umbrelOS`) with **100% autonomy directly from your Pop!_OS desktop**, without needing constant AI assistance or complex manual SSH commands.

---

## 📌 Overview of Utilities in `scripts/utils/`

<!-- doc-ref: lib/common.sh::log_info -->
<!-- doc-ref: setup_umbrelos.sh::run_all -->

| Script | Primary Function | When to Use |
| :--- | :--- | :--- |
| **[`homelab_verificar_quedas.sh`](../../scripts/utils/homelab_verificar_quedas.sh)** | Active outage analyzer for ports returning 502 Bad Gateway/000, crash-looping containers, OOMKilled, and disk I/O errors. | When Dozzle shows everything 'Up' but the app is unreachable, returns 502 Bad Gateway, or uploads stall. |
| **[`homelab_restaurar_servicos.sh`](../../scripts/utils/homelab_restaurar_servicos.sh)** | Smart container restorer and disk/bind-mount self-healer with `--service`, `--stack`, or `--all` flags. | To revive Immich, Jellyfin, Nextcloud, or any stuck stack without rebooting the mini PC. |
| **[`homelab_dashboard_saude.sh`](../../scripts/utils/homelab_dashboard_saude.sh)** | Complete dashboard for CPU, memory, temperature, power-on hours, and SMART disk health. | To monitor physical hardware health, uptime, and HDD condition. |
| **[`recuperar_hds_remoto.sh`](../../scripts/utils/recuperar_hds_remoto.sh)** | Unmounts ghost mounts with I/O errors, remounts by UUID, and restores Samba/Jellyfin. | When a Samba folder disappears or a USB cable wobbles/disconnects. |
| **[`homelab_atualizar_stacks.sh`](../../scripts/utils/homelab_atualizar_stacks.sh)** | Scans Compose stacks, pulls new images, and only recreates what changed. | Periodically (e.g., weekly) to keep apps up to date. |
| **[`homelab_limpeza_docker.sh`](../../scripts/utils/homelab_limpeza_docker.sh)** | Prunes dangling images, dead containers, and truncates huge Docker logs. | When you want to free gigabytes of space on the NVMe SSD. |
| **[`homelab_auditar_zrok.sh`](../../scripts/utils/homelab_auditar_zrok.sh)** | Tests the 6 zrok v2 tunnels and Tailscale with HTTP status codes. | Before leaving home to ensure external links are working. |
| **[`homelab_backup_pre_upgrade.sh`](../../scripts/utils/homelab_backup_pre_upgrade.sh)** | Full snapshot of databases, app-data, compose, and `/data` on `disk3` and Pop!_OS. | Mandatory before migrating umbrelOS versions or critical apps. |
| **[`homelab_rollback.sh`](../../scripts/utils/homelab_rollback.sh)** | Restores the previous OS version (Rugix A/B), databases, app-data, or stacks. | In case of post-OS-update failure or app/database corruption. |
| **[`homelab_auditar_e_sincronizar_backups.sh`](../../scripts/utils/homelab_auditar_e_sincronizar_backups.sh)** | Compares snapshots on `disk3` vs Pop!_OS, audits dump integrity, and syncs via rsync with 7/8 retention rule. | To verify backups reached the PC, check Immich/Nextcloud dumps, and sync on demand. |
| **[`homelab-backup-semanal.sh`](../../scripts/utils/homelab-backup-semanal.sh)** | Local snapshot on `disk3` and remote mirroring via smart rsync to Pop!_OS. | Automatic via cron/timer or manual before making major changes. |
| **[`homelab_ajuda.sh`](../../scripts/utils/homelab_ajuda.sh)** | Interactive dashboard with a formatted list of all diagnostic and quick-recovery utilities. | Displayed automatically when opening the Web Terminal (`ttyd`) or via the `ajuda` command. |

---

## 🌐 Interactive Web Terminal (`ttyd`)
If you are away from your Pop!_OS computer (for example, on your phone, Kamila's laptop, or in another room) and need to run diagnostics or recovery scripts:

- **Local URL:** [http://192.168.0.8:7681](http://192.168.0.8:7681)
- **Secure Login:** Username `umbrel` and your `SYSTEM_PASSWORD`.
- **Built-in Auto-Help:** As soon as you authenticate, the terminal opens in `/home/umbrel/umbrelos-scripts` and automatically displays the utilities guide on screen.
- **Terminal Shortcuts:** Type `ajuda` or `homelab-ajuda` at any time to review the recommended commands.

---

## 🚀 How to Run Each Utility from Pop!_OS

Open your terminal in the repository root folder:
```bash
cd ~/Documentos/DevProjects/Bash/umbrelos-scripts
```

### 1. Hardware and Disk Health Dashboard
```bash
./scripts/utils/homelab_dashboard_saude.sh
```
Displays:
- **Uptime:** Continuous uptime and boot date.
- **CPU & RAM:** Processing load, Intel CPU temperature, and RAM usage.
- **Space:** Table with NVMe, `disk1` (Media), `disk2` (Cloud/Photos), and `disk3` (Backups).
- **SMART:** Status (`PASSED`), total power-on hours for each HDD, and individual temperature.
- **USB Bus:** Alerts if any USB cable was recently disconnected.
- **Containers:** Overall Docker container status.

---

### 2. 1-Click HDD and Samba Recovery
If you bump a USB cable or a network share appears empty in Nautilus:
```bash
./scripts/utils/recuperar_hds_remoto.sh
```
The script remounts the Seagate, A-DATA, and Samsung drives by their canonical UUIDs, restores the Jellyfin and Immich bind mounts, and restarts Samba without requiring you to reboot the Mini PC.

---

### 3. Automatic Docker Stack Updater
```bash
./scripts/utils/homelab_atualizar_stacks.sh
```
It iterates through the `management`, `arr-stack`, and `tunnels` stacks, silently downloads images, and recreates only containers that have a newer version, keeping all data and databases intact.

---

### 4. Preventive Docker Cleanup
```bash
./scripts/utils/homelab_limpeza_docker.sh
```
Removes leftovers from old Docker updates and truncates logs exceeding 300 MB, reclaiming usable space on the NVMe SSD.

---

### 5. Remote Access Auditor (zrok & Tailscale)
```bash
./scripts/utils/homelab_auditar_zrok.sh
```
Instantly checks:
- Umbrel Dashboard shielding (`umbrel-paulo.shares.zrok.io` -> validates that it remains `SHIELDED / CLOSED`)
- Nextcloud (`cloud-paulo.shares.zrok.io`)
- Jellyfin (`jellyfin-paulo.shares.zrok.io`)
- Karteman (`karteman-paulo.shares.zrok.io`)
- Verifica Diários (`diarios-paulo.shares.zrok.io`)
- Personal Investments (`investimentos-paulo.shares.zrok.io`)
- Ping to the Tailscale IP (`100.88.159.41`)
Returning in seconds whether the 5 public tunnels are green `[ONLINE]` and whether the admin dashboard remains protected.

---

### 6. Full Pre-Upgrade Snapshot (Maximum Safety)
Before clicking any major umbrelOS version upgrade (e.g., 2.0.x) or database upgrades:
```bash
./scripts/utils/homelab_backup_pre_upgrade.sh
```
The script performs a safe freeze with:
1. Full SQL dumps of all databases (`immich_db.sql.gz`, `nextcloud_db.sql.gz`, `karteman_db.sql.gz`).
2. Backup of the entire `app-data/` directory of official services (Jellyfin, Nextcloud, Immich, etc.).
3. Backup of all custom Docker Compose stacks.
4. Backup of persistent configurations in `/data` (excluding Rugix mounts).
5. Backup of user files and shared directories on `disk2`.
6. Immediate write to **`disk3`** on the Mini PC and remote mirroring over the network to Pop!_OS at **`/mnt/storage_930/Backups_Homelab/pre_upgrade_<DATE>`**.

---

### 7. Rollback and Recovery in Case of Failure
If a system update breaks umbrelOS or corrupts an application's data:
```bash
./scripts/utils/homelab_rollback.sh
```
The script opens an interactive menu allowing you to choose exactly what to restore:
- **Option 1 (Operating System Rollback):** Switches the Rugix OS A/B boot slot, making the mini PC immediately reboot into the previous umbrelOS version.
- **Option 2 (Full Snapshot Restore):** Restores databases, app configuration files, `/data`, and stacks from the snapshot saved on `disk3`.
- **Option 3 (Granular Database Restore):** Lets you individually restore the Nextcloud (MariaDB), Immich (Postgres), or Karteman (Postgres) database.
- **Option 4 (Specific App Restore):** Restores only the configuration folder of a single broken app (e.g., `jellyfin`, `nextcloud`, `adguard-home`, `home-assistant`).

---

### 8. Outage Analysis and Service Diagnostics (502 Bad Gateway & Crash Loops)
If Dozzle indicates containers are running, but opening the browser gives **`502 Bad Gateway`**, **`Connection Refused`**, or massive photo/media uploads stall:
```bash
./scripts/utils/homelab_verificar_quedas.sh
```
The script audits the system across 4 layers in under 5 seconds:
1. **Storage and I/O:** Tests real reads on all 3 HDDs and bind mounts (`Downloads/media` and `immich/upload`). Detects ghost mounts (when a USB cable wobbles and the disk re-enumerates from `/dev/sda` to `/dev/sdd`, leaving the container with `EIO: i/o error`).
2. **Docker Containers:** Detects containers in continuous restart (`Restarting`), dead with error (`ExitCode != 0`), killed due to out-of-memory (`OOMKilled`), or with failing internal healthchecks (`unhealthy`).
3. **HTTP Endpoint Audit:** Performs real tests on the 21 local service ports and the Umbrel Gateway, detecting `502`, `503`, `504` codes or dead ports.
4. **Affected Log Inspection:** Automatically collects the last 15 error lines from the failing container and indicates the exact recovery command to run.

---

### 9. Smart Service Restorer & Storage Self-Healing
To revive stuck services, repair zombie mounts, or restore Immich/Jellyfin/Nextcloud after heavy uploads or USB cable wobbles:

#### A. Smart Mode (Automatic Self-Healing)
```bash
./scripts/utils/homelab_restaurar_servicos.sh
```
Scans the Homelab state and only touches what actually has a problem (if only Immich is down, it restores only Immich and its dependencies without taking down the rest of the system).

#### B. Specific Immich Recovery (Photos & AI)
```bash
./scripts/utils/homelab_restaurar_servicos.sh --service immich
```
Runs the full Immich self-healing chain:
1. Checks if `disk2` has an I/O error and remounts by UUID if needed.
2. Reapplies the Immich `/upload` bind mount.
3. Restarts the databases (`immich_postgres_1` and `immich_redis_1`).
4. Restarts the AI and application engines (`immich_machine-learning_1` and `immich_server_1`).
5. Validates the API via HTTP 200 and confirms service restoration.

#### C. Specific Jellyfin or Nextcloud Recovery
```bash
# Restore Jellyfin Media Server (re-attaches media bind mount on disk1)
./scripts/utils/homelab_restaurar_servicos.sh --service jellyfin

# Restore Nextcloud File Cloud
./scripts/utils/homelab_restaurar_servicos.sh --service nextcloud
```

#### D. Restarting Custom Compose Stacks
```bash
# Recreate Arr stack (qBittorrent, Prowlarr, Radarr, Sonarr, Bazarr)
./scripts/utils/homelab_restaurar_servicos.sh --stack arr-stack

# Recreate Management stack (Dockge, Dozzle, IT-Tools, NPM)
./scripts/utils/homelab_restaurar_servicos.sh --stack management

# Recreate zrok v2 Remote Tunnels stack
./scripts/utils/homelab_restaurar_servicos.sh --stack tunnels
```

#### E. Full General Recovery (Full Force)
```bash
./scripts/utils/homelab_restaurar_servicos.sh --all
```
Runs the full forced unmount cleanup (`umount -l`) of zombie mount points, remounts the 3 canonical HDDs by their hardware UUIDs, reapplies all media/photo bind mounts, and restarts Samba and all official and custom containers.

---

### 10. On-Demand Backup Audit and Synchronization (`disk3` <-> Pop!_OS)
Allows you to audit backup status, database integrity, and raw user data (Immich photos, Nextcloud files, and Samba folders) at any time, pulling pending snapshots to your desktop:

```bash
# 1. Only check / audit databases and raw data (without transferring files):
./scripts/utils/homelab_auditar_e_sincronizar_backups.sh --check

# 2. Automatically audit and sync all missing snapshots:
./scripts/utils/homelab_auditar_e_sincronizar_backups.sh

# 3. Force immediate sync with deduplication and retention cleanup (7/8):
./scripts/utils/homelab_auditar_e_sincronizar_backups.sh --sync
```

What the script does:
1. **Compares:** Lists existing snapshots on the Mini PC (`disk3`) and on Pop!_OS (`/mnt/storage_930/Backups_Homelab`).
2. **Audits SQL Databases:** Validates the size and integrity of **Immich** (`immich_db.sql.gz`), **Nextcloud** (`nextcloud_db.sql.gz`), and **Karteman** (`karteman_db.sql.gz`) dumps.
3. **Audits Raw User Data:** Validates the size and presence of **Immich Photos/Videos** (`immich_photos/`), **Nextcloud Files** (`nextcloud_users/`), and **Samba Shared Folders** (`shared/`), comparing them against active sizes on `disk2`.
4. **Smart Synchronization:** Uses `rsync` with `--link-dest` (hardlink deduplication) and `sudo rsync` to transfer only changed blocks of photos and documents with permissions preserved.
5. **7/8 Snapshot Policy:** Keeps exactly the 7 most recent backups; when the 8th is synced, it automatically removes the oldest snapshot both locally and remotely.
