🌐 **Language / Idioma:** **English** | [Português (PT-BR)](issues_e_pendencias.pt-BR.md)

# Pending Issues and Open Tasks (Homelab umbrelOS)

This document centralizes all identified pending items, points of attention, and upcoming test steps for the **umbrelOS** ecosystem on the **Blackview MP100 Pro**.

---

## 🎯 Issue 1: BeTor ↔ Prowlarr ↔ Sonarr / Radarr Integration (COMPLETED / VALIDATED ✅)

### 📌 Status
- **Status:** **Resolved and Validated!** 🎉
- The local **BeTor Catalog** definition (`betor.yml`) was fixed and hardened against null fields (`torrent_size`) and missing keys.
- Fast internal communication via `http://betor-api:8000` operating without Cloudflare.
- Category mapping adjusted (`5000: TV`, `2000: Movies`), allowing Sonarr to find and score Brazilian Dual Audio 5.1 episodes.
- Periodic scraping routine configured via host cronjob (`/etc/cron.d/betor-sync`) every 6 hours, with automatic post-boot persistence in `homelab-daemon.sh`.

---

## 🎯 Issue 2: Arr-Stack Download Paths and Destinations (COMPLETED / VALIDATED ✅)

### 📌 Status
- **Status:** **Resolved and Validated!** 🎉
- `arr-stack` Compose fully aligned with the new MergerFS-free architecture:
  - `qbittorrent`: `/downloads` pointing directly to `/home/umbrel/umbrel/external/disk1/media/torrents`.
  - `radarr`: `/movies` pointing to `/home/umbrel/umbrel/external/disk1/media/movies` and `/downloads` to `/torrents`.
  - `sonarr`: `/tv` pointing to `/home/umbrel/umbrel/external/disk1/media/series` and `/downloads` to `/torrents`.
  - `jellyseerr`: migrated to the modern official image **`ghcr.io/seerr-team/seerr:latest` (v3.4.1)**.
  - Timezone standardized to `TZ=America/Campo_Grande` (UTC-4).
- End-to-end download-to-disk flow validated:
  `Jellyseerr (Seerr) -> Prowlarr/BeTor -> Radarr/Sonarr -> qBittorrent -> disk1/media/movies` (7.5 GB movie *The Housemaid* successfully imported into the physical movies folder).

---

## 🚨 Issue 3 (Pending): Jellyfin Auto-Refresh via Arr-Stack Notification (Radarr/Sonarr Connect)

### 📌 Identified Problem:
- Radarr and Sonarr download and import the file properly into `/home/umbrel/umbrel/external/disk1/media/movies` (which in Jellyfin is `/downloads/media/movies`).
- However, the *Library Refresh* does not happen instantaneously/automatically after the download finishes:
  1. The Jellyfin API notification configured in **Settings > Connect** (Radarr/Sonarr) needs to be validated at the exact import trigger (`On File Import` / `On Upgrade`).
  2. Jellyfin's real-time filesystem monitoring (*inotify*) inside the official Umbrel App Store container does not automatically detect bind mount events without an external API trigger (`/Library/Refresh`).
- **Goal:**
  - Ensure that notifications sent by Radarr/Sonarr make Jellyfin refresh the library immediately after download, without needing to manually click *"Scan All Libraries"*.

---

## 🚨 Issue 4 (Pending): PT-BR Subtitle Configuration and Validation in Bazarr

### 📌 Identified Problem:
- Bazarr is running on port `:6767`, but still needs practical end-to-end validation:
  1. Connect Radarr and Sonarr API Keys inside Bazarr.
  2. Configure free subtitle providers (OpenSubtitles.com, Subdl, Legendas.tv).
  3. Ensure automatic download of Brazilian Portuguese (`pt-BR`) `.srt` files saved alongside video files on `disk1/media`.
- **Goal:**
  - Validate the workflow so every newly imported movie or episode automatically receives Portuguese subtitles without manual intervention.

### 🧪 Quick Next Step:
- [ ] Test interactive search (👤🔍) or download with another series in Sonarr (e.g., *House of the Dragon*, *Lanternas*, or *The Last of Us*) to confirm continuous automated downloads.

---

## 🎯 Issue 5: External HDD Mount Point Drift After Power Outage (`disk1 (2)` and `disk2 (2)`) (COMPLETED / VALIDATED ✅)

### 📌 Status
- **Status:** **Resolved and Validated with a Real Reboot!** 🎉
- **Identified Root Cause:**
  - The official umbrelOS daemon (`umbreld` - `external-storage.ts` module) mounts USB drives at `/home/umbrel/umbrel/external/<label>`.
  - On abrupt shutdowns (dirty shutdown due to power outage), the canonical folders remained on the filesystem as orphan directories, causing `getUniqueName()` to mount drives under suffixed paths like `disk1 (2)` and `disk2 (2)`.
- **Implemented and Validated Solution in `homelab-daemon.sh`:**
  1. **Duplicate Cleanup:** Preemptively unmounts and removes directories with the `*(2)` suffix.
  2. **Canonical Mount by Hardware UUID:** Binds mount points directly to UUIDs (`UUID=fc0b5d7b-...` for `disk1`, `UUID=490440f1-...` for `disk2`, and `UUID=e106affb-...` for `disk3`).
  3. **Samba Hardening:** Protects `/etc/samba/smb.conf` with the immutable attribute (`chattr +i`) and waits for official containers to stabilize before restarting `smbd`, `nmbd`, and `wsdd2`.
- **Test Validation:** Performed a cold reboot on the mini PC; all 3 drives mounted in under 1 second at their canonical paths, 100% of the 43 containers came up cleanly, and all Samba shares (`//192.168.0.8/Compartilhado` and `/Midia`) responded immediately.

---

## 🚨 Issue 6 (Pending): Two-Way Audio (Talkback) and Automatic Unmute on ICSee Camera (WebRTC / ONVIF)

### 📌 Identified Problem:
- **Video Streaming and PTZ Validated:** The fullscreen panel via `custom:webrtc-camera` displays real-time video with zero latency and the directional buttons (Up, Down, Left, Right) successfully rotate the camera. 30s recording and snapshots also work normally.
- **Identified Pending Items:**
  1. **Two-Way Audio (Microphone / Talkback):** When triggering the microphone shortcut in WebRTC, the user's voice is not played through the ICSee camera's speaker (Xiongmai XM530 chip). The proprietary ICSee stream on port `34567` (Sofia/NetSurveillance protocol) or the return codec (G.711 A-law / AAC) requires specific two-way audio channel negotiation or a dedicated go2rtc proxy.
  2. **Unmuted Audio Initialization (Unmute by Default):** Modern browsers block media autoplay with active sound due to security policy (*Autoplay Policy*), ignoring `muted: false` without prior user interaction on the page.
- **Goal:**
  - Investigate and validate sending two-way audio directly to the camera speaker without relying on the ad-filled official app.
---

## 🚨 Issue 7 (Pending): Wake-On-LAN and Direct App/Channel Launching on Samsung Smart TVs (Tizen OS)

### 📌 Identified Problem:
- **Remote Navigation and Keypad Validated:** The remote control panel with D-Pad (`remote.send_command`), directional buttons, OK, Home, Return, volume, and numeric keypad responds immediately when the TV is on.
- **Identified Pending Items:**
  1. **Wake-On-LAN with TV in Standby:** When attempting to turn on the Living Room Samsung TV (`UN70CU7700GXZD` / MAC `1c:af:4a:d4:c6:e2`) or the Paumila Projector via the Power button during deep standby, the TV's Wi-Fi interface powers down the network chip and the broadcast WOL magic packet (`192.168.0.255:9`) does not wake the device (common on mesh/Claro Wi-Fi networks that block broadcast packets without an Ethernet cable or SmartThings proxy).
  2. **Direct App Launching (`select_source`):** Home Assistant's default `samsungtv` integration only exposes physical hardware input sources (e.g., `HDMI1`, `HDMI2`, `TV`), returning the error `does not support source <App>` when trying to launch streaming apps (Prime Video, YouTube, Disney+, Jellyfin, Samsung TV Plus) directly by input name.
- **Goal:**
  - Evaluate integrating the TV via **SamsungTV Smart** (HACS / SmartThings API) to map installed application IDs (Tizen App IDs) and enable direct shortcuts.
---

## 🚨 Issue 8 (Pending): Dedicated Control and Integration of Bedroom TV (Pop!_OS 2nd Monitor)

### 📌 Identified Problem:
- **Different Device:** **Bedroom TV** (`media_player.bedroom_tv`) is not a conventional Tizen Smart TV like the living room one, but rather the second monitor connected to Paulo's Pop!_OS workstation.
- **Identified Pending Items:**
  1. **Dedicated Remote Control on Dashboard:** Create a dedicated panel and remote control for `Bedroom TV` in Home Assistant (just like was done for the Living Room TV and Paumila Projector).
  2. **Display Command and Control Mapping:** Check the current integration type (whether UPnP/DLNA, Cast, or Pop!_OS system commands via SSH/HA Agent/MQTT) to determine which media, volume, mute, power (DPMS/screen on/off), and input commands are reliably supported.
- **Goal:**
  - Create a control card with a layout adapted for `Bedroom TV` and validate media and power control directly from Home Assistant.

---

## 🎯 Issue #1 (GitHub #1): Environment Variable Unification (`.env` vs `config.env`) (COMPLETED / VALIDATED ✅)

### 📌 Status
- **Status:** **Resolved and Validated in Production on umbrelOS!** 🎉
- **Identified Root Cause:**
  - Existence of two redundant files (canonical `/data/config.env` and script-generated static `/home/umbrel/umbrelos-scripts/.env`).
  - The secondary `.env` file contained a static subset of variables, outdated since the MergerFS era (`/mnt/storage`), and omitted passwords and credentials (`SYSTEM_PASSWORD`, `KAMILA_PASSWORD`, `SAMBA_USER_1`, `BETOR_MONGO_*`), triggering the Docker Compose warning: `The "SYSTEM_PASSWORD" variable is not set. Defaulting to a blank string.`.
- **Implemented and Validated Solution:**
  1. **Single Source of Truth (`config.env` / `/data/config.env`):**
     - `config.env.example` and `config.env` were updated with 100% of required variables (`BETOR_MONGO_USER`, `BETOR_MONGO_PASSWORD`, `STORAGE_BASE_DIR`, `USER_1_DIR`, `USER_2_DIR`, etc.).
     - Canonical variables were synced to `/data/config.env` on the server, maintaining restricted security permissions (`chmod 644`).
  2. **Transparent Symlink Architecture:**
     - `/home/umbrel/umbrelos-scripts/.env` is now a dynamic symlink pointing directly to `/data/config.env` (`ln -sfn /data/config.env .env`).
     - Infrastructure stack subdirectories (`compose/management/.env`, `compose/arr-stack/.env`, `compose/betor/.env`, `compose/tunnels/.env`) also received symlinks pointing to `/data/config.env`, allowing direct `docker compose` executions from the terminal or Dockge without missing variables.
     - Independent stacks with their own secrets (`karteman`, `verifica-nomes-diarios-oficiais`, `paulo-investimentos-pessoais`) preserved their private `.env` files without interference.
  3. **Elimination of Redundant Generation:**
     - Static generation via `cat <<EOF > "$ENV_FILE"` in `scripts/setup/04_docker_custom_stacks.sh` was completely removed.
     - All orchestration scripts (`homelab-daemon.sh`, `homelab_atualizar_stacks.sh`, `04_docker_custom_stacks.sh`, `start_zrok_tunnels.sh`) now consume the canonical `$ENV_FILE` and explicitly pass `--env-file "$ENV_FILE"`.
  4. **Hardening and Automated Tests:**
     - **Unit (`tests/unit/test_config_consistency.py`):** Added `test_05_unified_env_architecture_and_no_legacy_dotenv_generation` to prevent regression of hardcoded `.env` files.
     - **Remote Integration (`tests/integration/test_config_unification.sh`):** Validates the presence of the new variables on the server, symlink integrity, and runs `docker compose config` across all stacks to confirm zero warnings. 100% of the 14 tests passed!

---

## 🧪 Issue 2: Test Battery and Validation of Remaining Services

We need to run practical end-to-end tests and validate the configurations of the following installed services:

### 1. Dockge (`http://dockge.pk.local` or port `:5001`) & Dozzle (`:8888`) (COMPLETED / VALIDATED ✅)
- [x] Validate that the `management`, `arr-stack`, and `betor` stacks appear properly in the UI.
- [x] Test compose editing, real-time log viewing, and Start / Stop / Restart commands via the browser.
- [x] Dozzle installed and validated on port `:8888` (`http://umbrel.local:8888`), providing real-time log streaming, CPU/memory usage, and filters for every single container on the Docker daemon (both native Umbrel apps and custom stacks).

### 2. Uptime Kuma (`http://status.pk.local` or port `:3001`)
- [ ] Create initial administrator account.
- [ ] Register HTTP monitors for all internal services (`jellyfin.pk.local`, `sonarr.pk.local`, `radarr.pk.local`, `umbrel.local`, etc.).
- [ ] Validate that pings and uptime statuses turn green on the dashboard.

### 3. Nextcloud (`http://nuvem.pk.local` or port `:8081`) (COMPLETED / VALIDATED ✅)
- [x] Web access and onboarding of the `umbrel` administrator completed.
- [x] Personal accounts created for `paulo` and `kamila` with strong passwords.
- [x] `files_external` app enabled and integrated with external HDD storage (`disk2`).
- [x] `Meus Arquivos` (private) and `Compartilhado` folders integrated end-to-end with Samba shares (`smb://192.168.0.8/Paulo`, `Kamila`, `Compartilhado`).
- [x] Persistent volumes mapped in the official Compose (`/home/umbrel/umbrel/app-data/nextcloud/docker-compose.yml`).
- [x] Permissions and automation routines updated in `homelab-daemon.sh` (with post-update volume auto-reinjection).
- [x] Remote access via Tailscale (VPN) 100% validated on smartphones/remote devices with `trusted_domains` and `trusted_proxies` persisted in `config.php` via `occ`.
- [x] Password recovery and reset routine validated via CLI (`occ user:resetpassword`).
- [x] **Continuous Sync on Desktops/Laptops:** Validated with the official **Nextcloud Desktop Client** (`com.nextcloud.desktopclient.nextcloud` on Pop!_OS in autostart with `--background` and official app on Windows 11). Avoids duplication and write contention with other sync engines.
- [x] **Syncthing (Strategic Standby):** Syncthing container (`:8384`, `:22000`, `:21027`) operational in the Homelab and UFW firewall rules/package included in Pop!_OS automation (`popos-workstation-setup`), kept on standby for ad-hoc use cases outside Nextcloud's scope.

### 4. Immich (`http://fotos.pk.local` or port `:2283`)
- [ ] Validate and point photo storage to the dedicated HDD (`disk2/immich`), ensuring persistence in `homelab-daemon.sh` across Umbrel app updates.
- [ ] Access `http://192.168.0.8:2283` (or `http://fotos.pk.local`) and create the initial administrator account.
- [ ] Create user accounts for `Paulo` and `Kamila` and enable shared libraries / Partner Sharing.
- [ ] Configure mobile apps (Android / iOS) with automatic camera backup connected over the local network (`fotos.pk.local`) and via Tailscale.

### 5. Home Assistant (`http://home.pk.local` or port `:8123`) (COMPLETED / VALIDATED ✅)
- [x] Web access and `paulo` admin account creation completed with timezone `America/Campo_Grande` (UTC-4).
- [x] Community store **HACS** installed and authorized via GitHub.
- [x] **Xiaomi Robot Vacuum (Clemildo):** Validated via `Xiaomi Miot Auto` (HACS) integration connected in Cloud mode.
- [x] **ICSee Cameras (Xiongmai):** Validated via native `ONVIF` protocol (`192.168.0.4:8899`) and `custom:webrtc-camera`, with low-latency video, continuous PTZ rotation with corrected axes, snapshot/screenshot buttons, and 30s `.mp4` recording with direct download.
- [x] **Rojeco Pet Feeder (Hector food):** Validated via native `Tuya` integration with portion and meal controls.
- [x] **Alexa (Amazon Echo):** Validated via `Alexa Media Player` (HACS) integration on the `amazon.com.br` domain, enabling voice notifications and media playback.
- [ ] **Smart Displays & TVs (Full Remote Control & Wake-On-LAN):**
  - **Living Room TV (TV Paumila):** Samsung model `UN70CU7700GXZD` (`192.168.0.5`, MAC `1c:af:4a:d4:c6:e2`) - D-Pad, Color, and Numeric remote control validated ✅; Wake-On-LAN and app shortcuts open in Issue 7.
  - **Living Room/Bedroom Projector (Projetor Paumila):** Samsung The Freestyle model `SP-LSP3BLAXZA` (`192.168.0.13`, MAC `80:8a:bd:2e:1a:d8`) - Full remote control validated ✅; Wake-On-LAN and app shortcuts open in Issue 7.
  - **Bedroom TV:** Second monitor of the Pop!_OS workstation (`media_player.bedroom_tv`) - Open in Issue 8 for dedicated control creation and command mapping.
  - **Wake-On-LAN Fix:** Explicit `wake_on_lan` automation configured in `automations.yaml` and `configuration.yaml` (deep standby fine-tuning under investigation in Issue 7).

### 6. IT-Tools (`http://it.pk.local` or port `:8080`)
- [ ] Validate loading of developer tools (hash generator, JSON formatter, Docker Run to Compose converter, etc.).

### 7. Networking, Static IP Pinning, and Local NPM / AdGuard Resolution (`*.pk.local`) (COMPLETED / VALIDATED ✅)
- [x] **Static IP `192.168.0.8` Persistence:** Fixed and validated via NetworkManager (`nmcli connection modify 'Wired connection 1' ipv4.addresses 192.168.0.8/24 ipv4.gateway 192.168.0.1 ipv4.dns '127.0.0.1 1.1.1.1' ipv4.method manual`) and persisted in `homelab-daemon.sh` and `/data/config.env`. The mini PC now assumes `192.168.0.8` autonomously without depending on DHCP assignment after power outages.
- [x] **Critical Claro Router Limitation (Sagemcom):** The default Claro router (`192.168.0.1`) completely blocks access to its web admin interface over HTTP/HTTPS on ports 80/443. Since it is impossible to configure DHCP reservations or change DNS directly in Claro's firmware, **all static IP bindings, DNS, and routing are managed externally** by the mini PC's NetworkManager, AdGuard Home (`192.168.0.8:53 / :8095`), and Nginx Proxy Manager.
- [x] **Custom Applications Auto-Start (Dockge / Homelab):** The `karteman`, `verifica-nomes-diarios-oficiais`, and `paulo-investimentos-pessoais` stacks were integrated into `homelab-daemon.sh`, ensuring all personal applications start automatically on cold boot.
- [ ] **Jellyfin Validation on Samsung Smart TVs (Tizen):** Validate access in the official Samsung TV app and The Freestyle Projector via `http://192.168.0.8:8096` or reverse proxy.

### 8. Inspecting Logs and Consoles of Native Umbrel Apps in Dockge / Dozzle (COMPLETED / VALIDATED ✅)
- [x] **Adopted Solution (Option B - Dozzle):** Implemented and validated **Dozzle** (`http://umbrel.local:8888` / `http://dozzle.pk.local`) in the `management` stack. It efficiently monitors the Docker socket (`/var/run/docker.sock`), providing continuous log streaming, instant search, and resource consumption metrics for 100% of containers (both native Umbrel and custom).

---

## 🛡️ Ongoing Project Guidelines
- **Keep code and scripts always up to date:** Any runtime adjustment must be reflected in the scripts under `scripts/*.sh` and in `compose/**/*.yml`.
- **Keep documentation always in sync:** Keep the guide [Docs/guias/pos_instalacao_portas_e_testes.md](../guias/pos_instalacao_portas_e_testes.md) always up to date.
- **Command clarity:** Always specify where each command should be executed:
  - 💻 **On your computer (Pop!_OS):** Local network, DNS, and test commands.
  - 🖥️ **Over SSH on the mini PC (`umbrel@umbrel`):** Docker, systemd, and system administration commands.
