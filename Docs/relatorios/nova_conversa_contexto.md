🌐 **Language / Idioma:** **English** | [Português (PT-BR)](nova_conversa_contexto.pt-BR.md)

# Consolidated Context and Working Guidelines: umbrelOS on Blackview MP100 Pro

> **Instruction for AI in a New Context:**
> This document represents the state of the art and canonical truth of the Homelab.
> Read carefully before proposing any intervention.
>
> **Mandatory working guidelines:**
> 1. **Keep scripts and compose files synchronized:** Any change validated on the server must be immediately reflected in the repository (`scripts/`, `compose/`, `config/`).
> 2. **Explicit terminal instructions:** Always clearly distinguish commands for **Pop!_OS (Desktop)** from commands for **Mini PC SSH (`umbrel@umbrel.local` / `192.168.0.8`)**.
> 3. **100% Native Architecture (No MergerFS / No SnapRAID):** The system now operates directly on umbrelOS mounts, guaranteeing stability and 3 TB of usable storage.

---

## 1. Hardware, System, and Network Topology

- **Equipment:** Blackview MP100 Pro Mini PC (Intel Core i5-12450H 12th Gen, 16GB DDR4 RAM, 1TB internal NVMe).
- **Operating System:** **umbrelOS 1.x** (Debian GNU/Linux 13 trixie / Debian snapshot, immutable root filesystem via Rugix OS).
- **Local Network:**
  - **Mini PC Static IP:** `192.168.0.8` (`enp1s0` interface pinned via NetworkManager on the mini PC itself).
  - **Router Limitation (Claro Sagemcom `192.168.0.1`):** The ISP Claro blocks HTTP/HTTPS administrative access to the router (`192.168.0.1`), preventing DHCP reservations and direct DNS settings on the device. All static IP and DNS management is handled directly on the mini PC and AdGuard Home.
  - **Pop!_OS Desktop IP:** `192.168.0.16` (User: `rezendepauloh`).
  - **Centralized Local DNS:** AdGuard Home (`http://192.168.0.8:8095`), wildcard `*.pk.local -> 192.168.0.8`.
  - **Nginx Proxy Manager:** `http://192.168.0.8:81` (HTTP Port 8088 / HTTPS 8443).
  - **Shared Docker Network:** `homelab_network` (shared bridge between custom compose stacks and App Store apps).

---

## 2. Native Storage Topology (3 TB Real Usable Space)

Drives are connected via USB 3.0 and mounted natively and directly by umbrelOS at `/home/umbrel/umbrel/external/`:

| Label / Mount Point | Physical Disk | UUID | Primary Role | Connected Services |
| :--- | :--- | :--- | :--- | :--- |
| **`disk1`** (`.../external/disk1`) | 1TB Seagate ext4 | `fc0b5d7b-1706-4461-9e1e-9d3f61e7bab0` | **Media & Torrents** | Jellyfin (`/media`), Radarr, Sonarr, qBittorrent |
| **`disk2`** (`.../external/disk2`) | 1TB A-DATA ext4 | `490440f1-8f2e-41fd-bc27-00632adec790` | **Cloud & Users** | Nextcloud ("Meus Arquivos", "Compartilhado"), Samba, Immich |
| **`disk3`** (`.../external/disk3`) | 1TB Samsung ext4 | `e106affb-35da-4e93-a92d-e1ef5df32bb5` | **Local Backups** | Local backups, contingency dumps |

- **Jellyfin Mapping:** Direct bind mount `/home/umbrel/umbrel/external/disk1/media -> /home/umbrel/umbrel/home/Downloads/media`.
- **Nextcloud Mapping:** Volumes mounted directly at `/storage/users` and `/storage/shared` in `app-data/nextcloud/docker-compose.yml`.

---

## 3. Current State of Services and What Has Been Validated ✅

1. **Jellyfin:**
   - 100% operational reading from `disk1`. All TV show episodes play smoothly without errors.
2. **Nextcloud:**
   - Volumes pointing directly to `disk2`. "Meus Arquivos" and "Compartilhado" folders operational.
3. **Samba Server:**
   - **100% Validated and Stable!** 🚀
   - Canonical file at `/data/samba/smb.conf` and credentials at `/data/samba/passdb.tdb`.
   - Active shares: `[Paulo]`, `[Kamila]`, `[Compartilhado]` (on `disk2`) and `[Midia]` (on `disk1`).
   - Double post-boot hardening implemented in the daemon, preventing umbrelOS from stopping the service or overwriting `smb.conf`.
4. **Autonomous Boot and Orchestration (100% Resolved):**
   - Pre-start hook activates the independent daemon `/data/bin/homelab-daemon.sh`.
   - Custom Docker networks fixed with `external: true` on `homelab_network`.
   - 100% of the 36 applications (native and custom) start automatically after a cold reboot.
5. **External Backup Strategy (Pop!_OS Desktop - 3-2-1 Rule):**
   - Passwordless SSH key configured between Umbrel and Pop!_OS (`rezendepauloh@192.168.0.16`).
   - Destination: `/mnt/storage_930/Backups_Homelab/` (retains last 7 backups).
   - Script installed at `/data/bin/backup-para-popos.sh`.
6. **Arr-Stack and Physical Media Storage (100% Validated):** 🚀
   - `arr-stack` Compose pointing natively to `disk1` (no MergerFS).
   - Jellyseerr updated to the modern official version **`v3.4.1` (Seerr)**.
   - Timezone set to `America/Campo_Grande` (UTC-4).
   - Full download and import flow validated: `The Housemaid (2025)` downloaded by qBittorrent and imported by Radarr into `/home/umbrel/umbrel/external/disk1/media/movies/`.
7. **Hardened Git Repository and Decoupled Code (100% Completed):** 🔒
   - Full security audit prior to the initial commit.
   - Robust `.gitignore` protecting `config.env`, `.env`, `config/samba/smb.conf`, SSH keys/certificates, logs, and container `data/` directories.
   - Clean, sanitized templates created: `config.env.example` and `config/samba/smb.conf.example`.
   - All *hardcoded* data removed from scripts (`03_samba_setup.sh`, `homelab-daemon.sh`, `02_storage_setup.sh`, `06_backup_popos.sh`). The system dynamically consumes variables from `/data/config.env` or `config.env`.
   - Documentation links fixed to relative Markdown paths.

8. **Nextcloud 100% Validated & Cross-Platform:** ☁️
   - Volumes mapped with persistence on `disk2` (`/storage/users`, `/storage/shared`).
   - Mobile and desktop access via Tailscale (`trusted_domains` and `trusted_proxies`) 100% operational.
   - Volume auto-reinjection routine implemented in the daemon to survive Umbrel App Store updates.
   - Password reset/recovery procedure validated via CLI (`occ user:resetpassword`).
9. **Dockge & Dozzle 100% Operational:** 📊
   - Dockge (`:5001`) cleanly managing the `management`, `arr-stack`, and `betor` stacks.
   - Dozzle (`:8888`) validated for real-time log streaming and memory/CPU usage metrics across all containers.
10. **Power Outage Hardening & Automated Test Suite:** 🛡️
    - The homelab was hardened and tested with a real cold reboot: all 3 external HDDs mount by UUID in 1s with no duplicate `*(2)` folders.
    - Samba protected with immutable attribute (`chattr +i`) against `umbreld` overwrites.
    - Automated Bash test suite developed in `tests/run_all.sh` with 56 assertions covering disks, network, Samba, Docker, and HTTP ports.

---

## 4. Priority Focus for the New Conversation: Immich (Self-Hosted Google Photos & Mobile Backup) 🎯

### 🚨 Priority 1: Setup, Storage on `disk2`, and Mobile Backup
- **Goal:** Establish the family photo and video backup hub (replacing Google Photos and iCloud) via **Immich**, ensuring:
  1. **External HDD Storage (`disk2/immich`):** Ensure uploads, thumbnails, and encoded videos are saved on `disk2` with hardened persistence in `homelab-daemon.sh` against Umbrel App Store updates.
  2. **Accounts and Sharing:** Create the Admin user (`Paulo`), user account (`Kamila`), and configure **Partner Sharing** (integrated partner timeline).
  3. **Mobile Connection (Android / iOS):** Configure the official Immich app on smartphones with background backup active over both home Wi-Fi (`fotos.pk.local` / `192.168.0.8:2283`) and **Tailscale** away from home.
  4. **Machine Learning Acceleration:** Validate the `immich_machine-learning_1` container for facial recognition and Portuguese semantic search (CLIP/Smart Search).

- **Current Status of Immich Containers in the Homelab:**
  - `immich_server_1`: Healthy (Port `2283`)
  - `immich_machine-learning_1`: Healthy (Port `3003`)
  - `immich_postgres_1`: Healthy (Vectorchord + pgvectors)
  - `immich_redis_1` & `immich_app_proxy_1`: Healthy and operational

---

## 5. Immediate Diagnostic Command Script

When starting the new conversation about Immich, run in your Pop!_OS terminal:

```bash
# 1. Run the integrity test suite to confirm 100% Homelab health
cd ~/Documentos/DevProjects/Bash/umbrelos-scripts
./tests/run_all.sh

# 2. Check Immich container status on the mini PC
ssh -i ~/.ssh/id_ed25519 umbrel@192.168.0.8 "sudo docker ps --filter 'name=immich' --format 'table {{.Names}}\t{{.Status}}\t{{.Ports}}'"

# 3. Check permissions and storage of the Immich folder on disk2
ssh -i ~/.ssh/id_ed25519 umbrel@192.168.0.8 "ls -la /home/umbrel/umbrel/external/disk2/immich"
```
