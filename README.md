🌐 **Language / Idioma:** **English** | [Português (PT-BR)](README.pt-BR.md)

# 🚀 umbrelOS Homelab Setup Suite

[![umbrelOS](https://img.shields.io/badge/umbrelOS-v2.x-blue.svg)](https://umbrel.com)
[![Hardware](https://img.shields.io/badge/Hardware-Blackview%20MP100%20Pro-green.svg)](https://www.blackview.hk)
[![Docker](https://img.shields.io/badge/Docker-Ready-2496ED.svg)](https://www.docker.com)
[![License](https://img.shields.io/badge/License-MIT-yellow.svg)](#)

> Complete step-by-step guide and idempotent post-installation automation suite to transform the **Blackview MP100 Pro Mini PC (Intel Core i5-12450H / 16GB RAM / 1TB NVMe)** into a powerful, silent Homelab hub with distributed storage (NVMe + External HDDs).

---

## 📋 Table of Contents
1. [Homelab Overview](#-homelab-overview)
2. [Storage and Services Architecture](#-storage-and-services-architecture)
3. [Step-by-Step Guide: From Scratch to Operational Homelab](#-step-by-step-guide-from-scratch-to-operational-homelab)
   - [Phase 1: Downloading and Preparing the Bootable USB Drive](#phase-1-downloading-and-preparing-the-bootable-usb-drive)
   - [Phase 2: Installation on the Blackview MP100 Pro (Cloning to the 1TB NVMe SSD)](#phase-2-installation-on-the-blackview-mp100-pro-cloning-to-the-1tb-nvme-ssd)
   - [Phase 3: First Access and Initial Setup (Onboarding)](#phase-3-first-access-and-initial-setup-onboarding)
   - [Phase 4: Installing Official Apps from the umbrelOS App Store](#phase-4-installing-official-apps-from-the-umbrelos-app-store)
   - [Phase 5: Preparing the 3 Native External HDDs (3 TB Real Usable Space)](#phase-5-preparing-the-3-native-external-hdds-3-tb-real-usable-space)
   - [Phase 6: Copying Scripts and Running Automation on the Mini PC](#phase-6-copying-scripts-and-running-automation-on-the-mini-pc)
   - [Phase 7: Configuring Local Friendly Domains (*.pk.local)](#phase-7-configuring-local-friendly-domains-pklocal)
4. [Service Configuration and Integrations](#-service-configuration-and-integrations)
   - [Immich (Photos) and Nextcloud (Personal Cloud)](#immich-photos-and-nextcloud-personal-cloud)
   - [Jellyfin (Quick Sync) + Arr-Stack + qBittorrent](#jellyfin-quick-sync--arr-stack--qbittorrent)
   - [Home Assistant and Smart Devices](#home-assistant-and-smart-devices)
   - [Samba Shares on Local Network (Windows / Linux / Smart TVs)](#samba-shares-on-local-network-windows--linux--smart-tvs)
   - [Secure Remote Access (Tailscale & zrok) and Ad Blocking (AdGuard Home)](#secure-remote-access-tailscale--zrok-and-ad-blocking-adguard-home)
5. [Management and Monitoring (Dockge, Uptime Kuma, IT-Tools)](#-management-and-monitoring)
6. [Power Outage Hardening (Crash-Resilience Without UPS)](#-power-outage-hardening-crash-resilience-without-ups)
7. [🧪 Unified Test and Integrity Suite](#-unified-test-and-integrity-suite)
8. [Ports and Services Table](#-ports-and-services-table)

---

## 🌟 Homelab Overview

The **Blackview MP100 Pro** was designed with ideal specifications for modern homelabs:
- **Processor**: Intel Core i5-12450H (8 cores, 12 threads up to 4.4GHz).
- **Integrated GPU**: Intel UHD Graphics with **Intel Quick Sync Video** (real-time hardware video decoding/transcoding).
- **Memory**: 16 GB DDR4.
- **Internal Storage**: 1 TB NVMe M.2 SSD (high-performance I/O).
- **External Storage**: 2 or 3 External USB HDDs (bulk storage for movies, series, backups, heavy Immich and Nextcloud uploads).

---

## 🏗️ Storage and Services Architecture

```
+--------------------------------------------------------------------------------+
|                        MINI PC BLACKVIEW MP100 PRO                             |
|                                                                                |
|  [ 1TB NVMe SSD ]                                                              |
|  ├── umbrelOS 1.x (Debian-based Operating System)                              |
|  ├── Docker Containers & Configuration Volumes                                 |
|  └── High-Performance Databases:                                               |
|      ├── PostgreSQL (Immich & Nextcloud)                                       |
|      └── SQLite / Catalog Databases (Jellyfin, Home Assistant)                 |
|                                                                                |
|  [ 3x Native External USB HDDs (3 TB Real Usable Space) ]                      |
|  ├── disk1 (/home/umbrel/umbrel/external/disk1 - 1TB Seagate):                 |
|  │   └── media/ (movies, series, music, torrents) -> Jellyfin & Arr-Stack      |
|  ├── disk2 (/home/umbrel/umbrel/external/disk2 - 1TB A-DATA):                  |
|  │   ├── users/ (paulo, kamila) -> Personal Samba & Nextcloud "My Files"       |
|  │   ├── shared/                -> Samba & Nextcloud "Shared"                  |
|  │   └── immich/upload/         -> Photos & Videos (Samba [Fotos] & Immich)    |
|  └── disk3 (/home/umbrel/umbrel/external/disk3 - 1TB Samsung):                 |
|      └── backups/               -> Local contingency backups                   |
|                                                                                |
|  [ Automated External Backup Strategy (3-2-1 Rule) ]                           |
|  └── Daily cron -> rsync SSH -> Pop!_OS Desktop (/mnt/storage_930)             |
|      (Smart ping, .sql.gz DB dumps, 7-day retention)                           |
+--------------------------------------------------------------------------------+
```

---

## 📖 Step-by-Step Guide: From Scratch to Operational Homelab

### Phase 1: Downloading and Preparing the Bootable USB Drive

1. **Download the umbrelOS Image**:
   - Visit the official umbrelOS website or repository: [umbrel.com](https://umbrel.com).
   - The downloaded file for x86_64 PCs is compressed: `umbrelos-amd64.img.xz`.

2. **How to Prepare the USB Drive (Choose Option A or B)**:

   #### 🔹 Option A: Using Your Ventoy USB Drive (Recommended)
   Ventoy **does not recognize double-compressed extensions (`.xz`)**; it needs the raw decompressed `.img` file:
   
   - **Step 1: Decompress `.img.xz` on Pop!_OS**:
     Open the terminal in the folder where you downloaded the image (usually `Downloads`):
     ```bash
     cd /mnt/storage_700/Downloads/
     # Decompress keeping the original file (-k) or without -k to save space:
     unxz -k umbrelos-amd64.img.xz
     ```
     *This will generate the raw decompressed file: `umbrelos-amd64.img`.*

   - **Step 2: Copy to Ventoy**:
     - Copy `umbrelos-amd64.img` directly to your Ventoy USB drive partition.
     - *(Ventoy compatibility tip)*: If your Ventoy does not list the `.img` in the boot menu, rename the file on the USB drive to add the `.vtoy` extension:
       ```text
       umbrelos-amd64.img.vtoy
       ```
       *(The `.vtoy` suffix forces Ventoy to treat the raw disk image in hard disk emulation mode).*

   ---

   #### 🔹 Option B: Flashing Directly to the USB Drive (Balena Etcher or Popsicle)
   > ⚠️ **Warning**: This option formats the entire USB drive, overwriting Ventoy if used on the same drive.
   - **Balena Etcher** and **Popsicle** accept `.img.xz` directly without needing to decompress first:
     ```bash
     popsicle
     ```
   - Select `umbrelos-amd64.img.xz`, choose the USB drive, and click **Flash**.

---

### Phase 2: Installation on the Blackview MP100 Pro (Cloning to the 1TB NVMe SSD)

> 💡 **How umbrelOS behaves**: When flashing the image to a USB drive with Balena Etcher, the system boots directly from the USB drive (as an immutable Rugix/overlayfs system). The procedure below wipes the factory Windows installation and permanently clones umbrelOS to the high-speed internal 1TB NVMe SSD.

1. **Initial Connections**:
   - Connect the Blackview MP100 Pro to power, an Ethernet cable (connected to your router), and the flashed USB drive.
   - Temporarily connect a keyboard and HDMI monitor.
   - *(Recommendation)*: Leave external HDDs disconnected during this step to avoid any confusion between disks.

2. **Boot from USB Drive**:
   - Power on the Mini PC and repeatedly press `Del` or `F7` to enter the **Boot / UEFI BIOS** menu.
   - Select the USB drive as the first boot option.
   - Press `F10` to save and reboot.

3. **Login to the umbrelOS Terminal**:
   - When the system loads on screen, it will display:
     ```text
     Your Umbrel is now accessible at:
       http://umbrel.local
       http://192.168.0.X

     umbrel login:
     ```
   - Log in directly using the keyboard:
     - **Username**: `umbrel`
     - **Password**: `umbrel`

4. **Check Disks**:
   - Type in the terminal:
     ```bash
     lsblk
     ```
   - Identify the disks:
     - `sda`: USB drive (with the active system's mounted partitions).
     - `nvme0n1`: Internal 1TB NVMe SSD (with the old factory Windows partitions).

5. **Wipe Windows and Clone umbrelOS to the NVMe**:
   - **Step A: Wipe all old Windows signatures and partitions**:
     ```bash
     sudo wipefs --all --force /dev/nvme0n1
     ```
     *(Sudo password: `umbrel`)*.
   
   - **Step B: Clone the system directly from the USB drive (`sda`) to the NVMe (`nvme0n1`)**:
     ```bash
     sudo dd if=/dev/sda of=/dev/nvme0n1 bs=4M status=progress conv=fsync
     ```
     *(Wait about 1 to 3 minutes for the copy to finish).*

6. **Power Off and Remove the USB Drive**:
   - Once the `dd` command finishes, power off the Mini PC:
     ```bash
     sudo poweroff
     ```
   - Remove the USB drive from the computer port and power on the Blackview MP100 Pro.

7. **Post-Cloning Fine-Tuning (Expand Partition and Avoid RAID Error)**:
   > ⚠️ **Why this step is necessary**: `dd` clones the partition table at the exact size of the previous USB drive (~124GB). For umbrelOS to recognize the **full 1024GB (1TB) of the NVMe** and avoid landing on `/raid-error`, log in via SSH (`ssh umbrel@umbrel.local`) or the local terminal and run:

   - **Step A: Expand partition 6 to 100% of the disk**:
     ```bash
     sudo parted /dev/nvme0n1 resizepart 6 100%
     ```
     *(If parted displays a message about fstab, it is just a success notice).*

   - **Step B: Format the data partition as ext4 with the label `data`**:
     ```bash
     sudo mkfs.ext4 -F -L data /dev/nvme0n1p6
     ```

   - **Step C: Initialize the canonical umbrelOS directory structure**:
     ```bash
     sudo mkdir -p /mnt/temp_data
     sudo mount /dev/nvme0n1p6 /mnt/temp_data
     sudo mkdir -p /mnt/temp_data/umbrel-os/{var/log,var/lib/docker,home,var/lib/systemd/timesync,kopia,state}
     sudo chown -R 1000:1000 /mnt/temp_data/umbrel-os/home
     sudo umount /mnt/temp_data
     ```

   - **Step D: Reboot**:
     ```bash
     sudo reboot
     ```
   - umbrelOS will automatically mount the partition with the **full ~1TB** and load the clean onboarding screen (`/onboarding`)!

---

### Phase 3: First Access and Initial Setup (Onboarding)

1. On your Pop!_OS computer (connected to the same Wi-Fi/wired network):
   - Open your browser and navigate to:
     ```text
     http://umbrel.local
     ```
   - *(Or via the Mini PC's IP: `http://umbrel.local`)*.
2. Follow the on-screen umbrelOS welcome wizard:
   - Create your username and master administrator password.
   - Store your credentials safely.

---

### Phase 4: Installing Official Apps from the umbrelOS App Store

> 💡 **Why install these apps through the UI first?**
> Immich, Nextcloud, Home Assistant, and AdGuard Home have deep integration with the Umbrel OS (desktop icons, integrated backups, and single sign-on). Our script prepares the infrastructure that these apps consume!

Open the **App Store** inside the Umbrel web dashboard and install:
1. **AdGuard Home**: Will serve as our DNS server and whole-home ad blocker.
2. **Immich**: Photo and video server for you and Kamila.
3. **Nextcloud**: Private file cloud.
4. **Home Assistant**: Smart home automation hub.
5. **Tailscale**: Mesh VPN for secure remote access away from home.
6. **Jellyfin**: Media streaming server with hardware acceleration.

---

### Phase 5: Preparing the 3 Native External HDDs (3 TB Real Usable Space)
 
> 🛡️ **Native and Direct Storage Architecture (3x 1TB HDDs = 3TB)**:
> - **HDD 1 (`disk1` - 1TB ext4 Seagate)**: Media & Downloads (Jellyfin, Radarr, Sonarr, qBittorrent).
> - **HDD 2 (`disk2` - 1TB ext4 A-DATA)**: Cloud & Users (Nextcloud "My Files", "Shared", Samba `[Paulo]`, `[Kamila]`, `[Compartilhado]`, `[Fotos]`, Immich).
> - **HDD 3 (`disk3` - 1TB ext4 Samsung)**: Local Backups and contingency.
> - **External Backup (3-2-1 Rule)**: Smart daily routine syncing to the Pop!_OS Desktop with 7-day retention.

#### 1. Format the 3 HDDs as `ext4` with Native Labels:
After backing up your files, format each partition of the 3 HDDs as `ext4` with standardized labels that umbrelOS recognizes immediately:

```bash
# Format with the corresponding label:
sudo mkfs.ext4 -F -L disk1 /dev/sdX1    # For HDD 1 (Media)
sudo mkfs.ext4 -F -L disk2 /dev/sdY1    # For HDD 2 (Cloud / Samba)
sudo mkfs.ext4 -F -L disk3 /dev/sdZ1    # For HDD 3 (Local Backups)
```

---

### Phase 6: Copying Scripts and Running Automation on the Mini PC

#### 1. Send the Project Folder to the Mini PC via SSH (No GitHub required!):
In your **Pop!_OS** terminal (inside the project folder), run:

```bash
# Sends the entire folder directly to umbrel's home over the local network:
rsync -avzP --exclude '.git' ~/Documentos/DevProjects/Bash/umbrelos-scripts umbrel@umbrel.local:~/
```
*(If you prefer `scp`: `scp -r ~/Documentos/DevProjects/Bash/umbrelos-scripts umbrel@umbrel.local:~/`)*.

#### 2. Connect via SSH and Run the Automation:
1. Plug the 3 HDDs into the USB ports of the Blackview MP100 Pro.
2. Connect via SSH from your Pop!_OS:
   ```bash
   ssh umbrel@umbrel.local
   ```
3. Enter the copied folder:
   ```bash
   cd ~/umbrelos-scripts
   ```
4. Get the UUIDs of the 3 formatted HDDs:
   ```bash
   lsblk -f
   ```
5. Copy and fill in the UUIDs in `config.env`:
   ```bash
   cp config.env.example config.env
   nano config.env
   ```
   *Fill in `DISK1_UUID`, `DISK2_UUID`, and `PARITY_UUID`.*

6. Run the unified installer (interactive, or with `--all` to run all enabled modules without a menu):
   ```bash
   sudo ./setup_umbrelos.sh
   # or full non-interactive mode:
   sudo ./setup_umbrelos.sh --all
   ```
   *The installer will run all modules:*
   - MergerFS mount and SnapRAID setup (daily parity at 03:00);
   - Samba shares creation (`Media`, `Backups`, `Paulo`, `Kamila`);
   - Launch of complementary Docker stacks (**qBittorrent**, **Prowlarr**, **Jackett**, **Radarr**, **Sonarr**, **Bazarr**, **Jellyseerr**, **Dockge**, **Syncthing**, **Nginx Proxy Manager**, **Uptime Kuma**, and **IT-Tools**);
   - UFW firewall adjustments and power outage hardening (strict journaling and daily database backup at 04:00).

---

### Phase 7: Configuring Local Friendly Domains (`*.pk.local`)

> 📖 See the detailed guide at: [Docs/arquitetura/dns_dominios_locais_npm.md](Docs/arquitetura/dns_dominios_locais_npm.md).

So you never have to type port numbers again (e.g. `:8085`, `:8989`), configure this in just 2 steps:

1. **Step 1 (AdGuard Home - 1 single rule)**:
   - Open **AdGuard Home** from the Umbrel dashboard.
   - Go to **Filters > DNS rewrites** and add:
     - Domain: `*.pk.local`
     - IP: `192.168.0.8`
2. **Step 2 (Nginx Proxy Manager - `http://umbrel.local:81`)**:
   - Log in with `admin@example.com` / `changeme`.
   - Add Proxy Hosts using internal container names (e.g. `pedidos.pk.local` -> `http://jellyseerr:5055`, `torrent.pk.local` -> `http://qbittorrent:8085`, etc.).

---

## ⚙️ Service Configuration and Integrations

### Immich (Photos) and Nextcloud (Personal Cloud)

1. **Immich (Photos & Videos - Native Sync)**:
   - Install **Immich** from the umbrelOS App Store.
   - The vector database and PostgreSQL run on the 1TB NVMe (ensuring instant facial search and fast AI recognition with the i5-12450H).
   - Photo and video storage points to the mounted folder on the external HDD: `/mnt/storage/immich/library`.
   - **How to sync**: You and Kamila use the **official Immich app** on your phones (iOS/Android). The app sends metadata (GPS, camera, date) directly to the database and triggers automatic facial recognition (do not use Syncthing for Immich; the official app handles the complete workflow).

2. **Nextcloud + Syncthing (Personal Cloud & Ultra-Fast P2P Sync)**:
   - Install **Nextcloud** from the umbrelOS App Store.
   - Bulky file data is stored in `/mnt/storage/nextcloud/data`.
   - **Syncthing (`http://umbrel.local:8384`)**:
     - Used to sync documents, work folders, notes (e.g. Obsidian), and files in real time between your Pop!_OS, Kamila's laptop/phone, and the Homelab.
     - Uses continuous P2P protocol (bypassing WebDAV/PHP slowness).
     - You can enable the **"External storage support"** app in Nextcloud and point it to the Syncthing folder, allowing you to view and share these files via the Nextcloud web UI as well!

---

### Jellyfin (Quick Sync) + Arr-Stack + qBittorrent

1. **Hardware Transcoding in Jellyfin**:
   - Go to the Jellyfin dashboard under **Dashboard > Playback > Transcoding**.
   - Select **Intel QuickSync (QSV)**.
   - Enable hardware decoding for H.264, HEVC (H.265), VP9, and AV1 (natively supported by 12th-gen Intel architecture).
   - Map the library pointing to `/mnt/storage/media/movies`, `/mnt/storage/media/series`, and `/mnt/storage/media/music`.
2. **Arr-Stack and Download Automation**:
   - The `docker-compose` in `compose/arr-stack/` automatically launches:
     - **Prowlarr (`http://umbrel.local:9696`)**: Modern Arr-family manager that automatically syncs your indexers with Radarr and Sonarr.
     - **Jackett (`http://umbrel.local:9117`)**: Complementary torrent translator proxy, great for public, international, and certain Brazilian private trackers that work better via Jackett.
     - **Radarr & Sonarr**: Add movies and series with automatic quality monitoring (1080p / 4K).
     - **qBittorrent**: Web UI at `http://umbrel.local:8085` configured to save to `/mnt/storage/media/torrents`.
     - **Bazarr**: Automatically downloads Portuguese (PT-BR) subtitles as soon as a movie/episode finishes downloading.
     - **Jellyseerr**: Streaming-style dashboard at `http://umbrel.local:5055` where you and Kamila can search for any movie or series and request it with 1 click.

---

### Home Assistant and Smart Devices

Install **Home Assistant** directly from the umbrelOS App Store. The machine has plenty of headroom to manage all smart home devices:
- **Alexa**: Integration via Amazon Alexa / Nabu Casa app or Hue emulation.
- **ROJECO Pet Feeder**: Integration via Tuya / Smart Life or LocalTuya.
- **Xiaomi Robot Vacuum**: Official *Xiaomi Miio* integration (maps, zone control, and cleaning automations).
- **Cameras (ICSee App)**: Integration via RTSP / ONVIF protocol using the generic camera integration or *go2rtc* / *WebRTC* in Home Assistant.
- **LG Washing Machine**: *LG ThinQ* integration (phone/Alexa notification when the wash cycle ends).
- **Samsung Air Conditioner**: If it has Wi-Fi, integration via *Samsung SmartThings*. If it is an older IR-only model, simply add a smart USB/Wi-Fi IR blaster (such as Tuya IR or Broadlink) to integrate it into Home Assistant.

---

### Samba Shares on Local Network (Windows / Linux / Smart TVs)

The script automatically configures the following shares in `/etc/samba/smb.conf`:

| Share | Local Path | Access | Description |
| :--- | :--- | :--- | :--- |
| `\\umbrel.local\Media` | `/mnt/storage/media` | Public (Read/Write) | Direct access to movies, music, and series for TVs and PCs |
| `\\umbrel.local\Backups` | `/mnt/storage/backups` | Authenticated Users | Household backup storage |
| `\\umbrel.local\Paulo` | `/mnt/storage/users/paulo` | Paulo Only | Secure personal folder |
| `\\umbrel.local\Kamila` | `/mnt/storage/users/kamila` | Kamila Only | Secure personal folder |

#### How to connect on your Pop!_OS:
1. Open the **Nautilus (Files)** file manager.
2. Click **Other Locations**.
3. In the "Connect to Server" bar, type:
   ```text
   smb://umbrel.local/Media
   ```
4. Bookmark it for instant access from the Pop!_OS sidebar.

---

### Secure Remote Access (Tailscale & zrok) and Ad Blocking (AdGuard Home)

1. **Tailscale (Mesh VPN)**:
   - To access your Jellyfin, Immich, and files away from home without opening dangerous ports on your router (especially useful on CGNAT connections):
     ```bash
     sudo tailscale up
     ```
   - Connect your phones and Pop!_OS to the same Tailscale account. You will get a secure IP (e.g. `100.x.y.z`) accessible from anywhere in the world.
   - **Nextcloud via Tailscale:** Nextcloud is already configured with `trusted_domains` and `trusted_proxies` accepting direct requests via Tailscale IP and MagicDNS without untrusted domain errors (details in [Docs/guias/pos_instalacao_portas_e_testes.md](Docs/guias/pos_instalacao_portas_e_testes.md)).
2. **AdGuard Home** (From the umbrelOS App Store):
   - Acts as your home network's DNS server.
   - Blocks ads, invasive telemetry, and malware before they even reach your Smart TV, computers, and phones.
   - Provides **DNS Rewrites** (`*.pk.local`) for friendly domain navigation.
3. **zrok v2 (Zero-Cost External Remote Access & Firewall Bypass)**:
   - Allows accessing internal homelab services (such as **Karteman**, **Jellyfin**, **Nextcloud**, **Verifica Diários**, and **Investimentos**) from any restrictive external or corporate network (such as corporate firewalls that block WireGuard/Tailscale ports).
   - Requires no custom domain purchase and no router port forwarding (NAT Traversal via outbound TLS).
   - Includes pre-authentication password protection (`Basic Auth`) for services without a native login screen.
   - **Anti Rate-Limit & Power Outage Hardening:** Staggered sequential startup (`0s` to `100s`) and `on-failure:5` backoff policy, preventing concurrency blocks and loops on the public zrok API during server reboots.
   - Architecture details, `compose/tunnels` stack, and active fixed URLs in [Docs/arquitetura/zrok_acesso_remoto.md](Docs/arquitetura/zrok_acesso_remoto.md).

---

## 📊 Management and Monitoring

- **Nginx Proxy Manager (`http://umbrel.local:81`)**:
  Creates friendly local names (*reverse proxy*) like `jellyfin.pk.local` or `pedidos.pk.local`, eliminating the need to remember numeric ports.
- **Dockge (`http://umbrel.local:5001`)**:
  Visual and intuitive interface to inspect your Docker Compose stacks, edit `.env` variables, update images in 1 click, and deploy your own development projects built on Pop!_OS.
- **Syncthing (`http://umbrel.local:8384`)**:
  Ultra-fast continuous P2P document synchronization for Nextcloud.
- **Uptime Kuma (`http://umbrel.local:3001`)**:
  Modern dashboard to monitor internet uptime, check if sites are online, and receive Telegram or Discord notifications if any service goes down.
- **IT-Tools (`http://umbrel.local:8080`)**:
  Handy developer toolbox (JSON converters, hash generators, certificate decoders, regex tester, etc.).

> 📖 **Step-by-Step Local Domains Guide**: See [Docs/arquitetura/dns_dominios_locais_npm.md](Docs/arquitetura/dns_dominios_locais_npm.md) for the complete `*.pk.local` domain table and how to activate it via AdGuard Home.

---

## 🛡️ Power Outage Hardening (Crash-Resilience Without UPS)

> 📖 To deeply understand how these protections work, see: [Docs/arquitetura/blindagem_falhas_energia.md](Docs/arquitetura/blindagem_falhas_energia.md).

Since the Homelab does not yet have a dedicated UPS, the system has been hardened via software to minimize any risk of corruption in case of a sudden power cut:

1. **Strict HDD Journaling and Flush (`commit=5,errors=remount-ro`)**:
   - Write buffers are flushed to disk every 5 seconds. If an I/O error occurs during an outage, the disk self-protects by remounting read-only.
2. **Kernel Tuning (`sysctl`)**:
   - Dirty memory pages are flushed continuously (`vm.dirty_writeback_centisecs = 500`).
3. **Systemd Journald Persistence**:
   - Periodic sync every 1 minute to prevent boot history corruption on the NVMe SSD.
4. **Automated Database Backup Routine (`scripts/setup/06_backup_databases.sh`)**:
   - Every day at **04:00 AM**, the script generates a compressed `.sql.gz` dump of **Immich's PostgreSQL** and **Nextcloud's database** in `/mnt/storage/backups/databases/`.
   - If a severe outage corrupts any database, you can restore the previous night's state in under 2 minutes.

---

## 🧪 Unified Test and Integrity Suite

The project includes a complete integration and health test suite in **Native Bash** (inspired by the visual architecture of *Sistema Karteman*), allowing you to audit the homelab either from your personal desktop or directly from the Mini PC.

> 📖 **Full Suite Documentation**: See technical details and execution options in [Docs/testes/suite_de_testes_e_integridade.md](Docs/testes/suite_de_testes_e_integridade.md).

### How to Run the Tests:

```bash
# 1. Run from your personal computer (Pop!_OS via SSH):
cd ~/Documentos/DevProjects/Bash/umbrelos-scripts
./tests/run_all.sh

# 2. Run directly on the Mini PC terminal (SSH):
ssh -i ~/.ssh/id_ed25519 umbrel@192.168.0.8 "/home/umbrel/umbrelos-scripts/tests/run_all.sh"

# 3. Run specific modules only:
./tests/run_all.sh storage   # External disks and UUIDs only
./tests/run_all.sh samba     # Samba services and shares only
./tests/run_all.sh docker    # Docker containers and homelab_network only
./tests/run_all.sh http      # Web endpoints availability only
./tests/run_all.sh tunnels   # zrok v2 tunnels and Tailscale audit only
```

---

## 🛠️ Autonomy and Quick Diagnostics Utility Scripts

So you do not need complex terminal commands or AI assistance day-to-day, we built a complete autonomy suite in `scripts/utils/`:

| Script | What it does | Execution Command |
| :--- | :--- | :--- |
| **Health Dashboard** | Displays CPU, RAM, CPU temperature, uptime, and SMART health of all 4 disks (NVMe + 3 HDDs) | `./scripts/utils/homelab_dashboard_saude.sh` |
| **Recover HDDs & Samba** | Unmounts ghost mounts after USB glitches, remounts by canonical UUID, and restores Samba/Jellyfin | `./scripts/utils/recuperar_hds_remoto.sh` |
| **Repair Disks (`ext4` / I/O)** | Diagnoses `ext4`/`read-only` errors in `dmesg` and runs safe `fsck.ext4` with UUID remount | `./scripts/utils/homelab_reparar_discos.sh` |
| **Stack Updater** | Scans Compose stacks, pulls new images, and only recreates containers with newer versions | `./scripts/utils/homelab_atualizar_stacks.sh` |
| **Docker Cleanup** | Prunes dangling images, dead volumes, and truncates excessive logs (> 300MB) to free NVMe space | `./scripts/utils/homelab_limpeza_docker.sh` |
| **Staggered zrok Launcher** | Brings up the 5 public zrok v2 tunnels with safety spacing against public API rate limits | `./scripts/utils/start_zrok_tunnels.sh` |
| **Remote Tunnels Auditor** | Tests external connectivity of all 5 zrok v2 tunnels, panel block, and Tailscale in seconds | `./scripts/utils/homelab_auditar_zrok.sh` |
| **Zrok Tunnels Repair** | Diagnoses and automatically fixes stuck/orphaned zrok v2 shares and rate-limit failures | `./scripts/utils/homelab_reparar_zrok.sh --repair` |
| **Bilingual Docs Validator** | Verifies 1:1 parity between English (`.md`) and Portuguese (`.pt-BR.md`) documentation | `./scripts/check-docs-i18n.sh` |

> 📖 **Complete Autonomy Manual**: See [Docs/guias/guia_autonomia_e_manutencao_remota.md](Docs/guias/guia_autonomia_e_manutencao_remota.md) for details on each utility.

---

## 🚪 Ports and Services Table

> 📖 **Complete Post-Installation, Credentials, and Tests Guide**: See [Docs/guias/pos_instalacao_portas_e_testes.md](Docs/guias/pos_instalacao_portas_e_testes.md) for user details, first login, qBittorrent password, and step-by-step tests.
> 📖 **Dev Projects Deployment**: See [Docs/guias/deploy_projetos_dev_coolify_npm.md](Docs/guias/deploy_projetos_dev_coolify_npm.md) for organizing Python (Streamlit), Node.js, and Coolify projects.

| Service | Default Port | Protocol | Function |
| :--- | :---: | :---: | :--- |
| **umbrelOS Web** | `80` / `443` | HTTP/S | Main Dashboard and App Store |
| **SSH** | `22` | TCP | Remote terminal administration |
| **Samba** | `445`, `139` | TCP | Network file sharing |
| **Nginx Proxy Mgr** | `81` | HTTP | Friendly domains control panel |
| **NPM Proxy HTTP** | `8088` | HTTP | Local domain routing port |
| **Dockge** | `5001` | HTTP | Visual Docker Compose manager |
| **Syncthing Web** | `8384` | HTTP | Control panel and P2P folder pairing |
| **Syncthing Transfer** | `22000` | TCP/UDP | Direct encrypted file transfer |
| **Uptime Kuma** | `3001` | HTTP | Service status monitoring |
| **IT-Tools** | `8080` | HTTP | Developer toolbox |
| **Web Terminal (ttyd)** | `7681` | HTTP | Interactive web terminal with self-help and secure login |
| **Jellyseerr** | `5055` | HTTP | Movie/series discovery and requests |
| **qBittorrent** | `8085` | HTTP | BitTorrent client Web UI |
| **Radarr** | `7878` | HTTP | Movie manager |
| **Sonarr** | `8989` | HTTP | Series and anime manager |
| **Bazarr** | `6767` | HTTP | Automatic subtitle manager |
| **Prowlarr** | `9696` | HTTP | Torrent indexer manager |
| **Jackett** | `9117` | HTTP | Complementary torrent indexer proxy |

---

## 🛠️ Maintenance and Useful Commands

- **Check health of external HDDs and NVMe**:
  ```bash
  sudo smartctl -a /dev/sda    # External HDD
  sudo nvme smart-log /dev/nvme0n1  # Internal NVMe
  ```
- **Check i5-12450H processor temperature**:
  ```bash
  sensors
  ```
- **Restart Samba service**:
  ```bash
  sudo systemctl restart smbd nmbd
  ```
- **Check disk space usage of mounted drives**:
  ```bash
  df -h
  ```
- **Update Live TV EPG (XMLTV) Guide in Jellyfin**:
  ```bash
  /data/bin/generate_epg.sh
  ```

---

## 📂 Repository Directory Structure

```text
umbrelos-scripts/
├── AGENTS.md                  # Canonical guidelines for AI agents, architecture, and Definition of Done
├── README.md                  # Main documentation (English - default)
├── README.pt-BR.md            # Main documentation (Portuguese PT-BR)
├── config.env.example         # Homelab environment variables template
├── lib/
│   └── common.sh              # Shared library for logs, root check, and Bash helpers
├── config/                    # Templates and configuration files
│   ├── iptv/                  # Curated channel list (canais_brasil.m3u)
│   ├── npm/                   # Nginx Proxy Manager Proxy Hosts configs (proxy_host/*.conf)
│   └── samba/                 # Samba configuration template (smb.conf.example)
├── compose/                   # Docker Compose stacks (arr-stack, management, tunnels, betor)
├── Docs/                      # Detailed architecture, test, issue, and routine guides (EN + PT-BR)
│   ├── README.md              # Unified central documentation index (EN)
│   ├── arquitetura/
│   │   ├── blindagem_falhas_energia.md           # Protection against power outages and dirty shutdowns
│   │   ├── cloudflare_tunnels_acesso_remoto.md   # Alternative Cloudflare tunnels guide
│   │   ├── dns_dominios_locais_npm.md            # AdGuard Home + Nginx Proxy Manager (*.pk.local)
│   │   ├── formatacao_hds_mergerfs_snapraid.md   # Decision for 100% native architecture without MergerFS/SnapRAID
│   │   ├── instalacao_certificado_ssl_homelab.md # Client CA installation guide
│   │   └── zrok_acesso_remoto.md                 # Free fixed remote access guide with zrok v2
│   ├── guias/
│   │   ├── acesso_mobile_android_samsung.md      # Mobile access on Samsung / Android smartphones
│   │   ├── atualizacao_containers_docker.md      # Safe updates for custom stacks and apps
│   │   ├── backup_rapido_ntfs_e_formatacao.md    # Initial migration and ext4 partitioning
│   │   ├── backups_retencao_e_sincronizacao.md   # Backups on disk3, retention (7), and Pop!_OS sync
│   │   ├── betor_sincronizacao.md                # BeTor synchronization and systemd timer
│   │   ├── catalogo_servicos_e_portas/           # Modular catalog of ports and stages (01 to 08 + README.md)
│   │   │   ├── README.md
│   │   │   ├── 01_tabela_geral_portas_e_roteiro.md
│   │   │   ├── 02_etapa1_fundacao_rede_samba.md
│   │   │   ├── 03_etapa2_dockge_e_gerenciamento.md
│   │   │   ├── 04_etapa3_qbittorrent_prowlarr.md
│   │   │   ├── 05_etapa4_radarr_sonarr_bazarr.md
│   │   │   ├── 06_etapa5_streaming_e_nuvem.md
│   │   │   ├── 07_etapa5_home_assistant.md
│   │   │   └── 08_dominios_npm_rotinas_e_energia.md
│   │   ├── deduplicacao_hardlinks_disk1.md       # Deduplication and hardlinks in /media on disk1
│   │   ├── deploy_projetos_dev_coolify_npm.md    # Deployment of personal projects and dev stacks
│   │   ├── dns_local_e_dominios_pk_local.md      # Local DNS verification and *.pk.local domains
│   │   ├── fluxo_pedidos_jellyseerr_arr_betor.md # Jellyseerr -> Arr-Stack -> BeTor -> Jellyfin flow
│   │   ├── guia_autonomia_e_manutencao_remota.md # Autonomy utility scripts manual
│   │   ├── guia_nextcloud_volumes_externos.md    # Restoring Nextcloud external volumes
│   │   ├── iptv_e_guia_epg_jellyfin.md           # XMLTV guide and curated IPTV in Jellyfin
│   │   ├── persistencia_volumes_loja_umbrel.md   # Automatic persistence (--fix-mounts) of volumes
│   │   ├── pos_instalacao_portas_e_testes.md     # Post-installation, ports, and tests summary
│   │   ├── recuperacao_hds_e_samba.md            # Post-outage external HDD and Samba recovery
│   │   ├── reparo-discos-ext4.md                 # ext4 diagnostics and repair (fsck.ext4) on external disks
│   │   ├── reparo-zrok.md                        # Automatic diagnostics and repair for zrok v2 public tunnels
│   │   ├── restauracao_tailscale_serve.md        # Restoring Tailscale Serve HTTPS routes
│   │   ├── recuperacao_containers_docker.md      # Docker container recovery (restarting/exited/PID loops)
│   │   ├── restauracao_nginx_proxy_manager.md    # Restoring Nginx Proxy Manager Proxy Hosts
│   │   ├── restauracao_samba.md                  # Restoring smb.conf and Samba immutable lock
│   │   ├── restauracao_certificados_ssl.md       # Restoring local CA and wildcard SSL certificates
│   │   └── restauracao_iptv_jellyfin.md          # Restoring M3U IPTV list in Jellyfin
│   ├── issues/
│   │   └── issues_e_pendencias.md                # Issues, homologations, and pending items log
│   ├── relatorios/
│   │   └── nova_conversa_contexto.md             # Project timeline and accumulated context
│   └── testes/
│       └── suite_de_testes_e_integridade.md      # Test suite and Docs as Code barrier manual
├── scripts/
│   ├── check-docs-i18n.sh     # Automated bilingual documentation parity check (EN <-> PT-BR)
│   ├── setup/                 # Sequential from-scratch setup modules (01 to 07)
│   │   ├── 01_system_prep.sh
│   │   ├── 02_storage_setup.sh
│   │   ├── 03_samba_setup.sh
│   │   ├── 04_docker_custom_stacks.sh
│   │   ├── 05_security_network.sh
│   │   ├── 06_backup_databases.sh
│   │   └── 07_backup_popos.sh
│   ├── daemons/               # Boot and persistence daemons
│   │   └── homelab-daemon.sh
│   └── utils/                 # Maintenance and automation utility scripts
│       ├── backup_pre_upgrade.sh                  # Server-side pre-upgrade snapshot routine
│       ├── fix_nextcloud_volumes.sh               # Quick reinjection of Nextcloud external volumes
│       ├── generate_epg.sh                        # Custom XMLTV EPG generator for Jellyfin
│       ├── homelab_ajuda.sh                       # Interactive help panel and quick commands
│       ├── homelab_atualizar_stacks.sh            # Pull and deploy managed Docker stacks
│       ├── homelab_auditar_e_sincronizar_backups.sh # Audit and sync backups disk3 <-> Pop!_OS
│       ├── homelab_auditar_zrok.sh                # Connectivity audit for public zrok v2 tunnels
│       ├── homelab_reparar_zrok.sh                # Automatic diagnosis & repair for orphaned zrok v2 shares
│       ├── homelab_backup_pre_upgrade.sh          # Pop!_OS trigger for pre-upgrade snapshot
│       ├── homelab-backup-semanal.sh              # Scheduled weekly dumps and copy to Pop!_OS
│       ├── homelab_betor_sync.sh                  # Manual/scheduled BeTor catalog synchronization
│       ├── homelab_dashboard_saude.sh             # Real-time health dashboard (CPU, RAM, Disks, Docker)
│       ├── homelab_fix_mounts.sh                  # Bind mount persistence trigger (--fix-mounts)
│       ├── homelab_hardlinks.sh                   # Audit and deduplication via hardlinks on disk1
│       ├── homelab_limpeza_docker.sh              # Docker cleanup and prune of dangling images/volumes
│       ├── homelab_restaurar_servicos.sh          # Smart container and stack restoration
│       ├── homelab_rollback.sh                    # OS (Rugix A/B), database, and app-data rollback hub
│       ├── homelab_recuperar_containers.sh       # Docker container recovery (restarting/exited/PID loops)
│       ├── homelab_verificar_dns.sh               # Local DNS resolution check (*.pk.local)
│       ├── homelab_verificar_quedas.sh            # Active diagnostics for crashes, 502, OOMKilled, and I/O
│       ├── recuperar_hds_remoto.sh                # Remote HDD remount and Jellyfin bind mount restart
│       ├── homelab_reparar_discos.sh              # ext4 diagnostics and repair (fsck.ext4) on external disks
│       └── start_zrok_tunnels.sh                  # Safe staggered startup for zrok v2 tunnels
├── tests/                     # Automated test suite (Python + Bash)
│   ├── run_all.py             # Python runner with ANSI output, stats, and milliseconds
│   ├── run_all.sh             # Executable wrapper with --unit, --integration, and --bash options
│   ├── test_framework.sh      # Core Bash assertion library
│   ├── README.md              # Complete test execution and structure guide (EN)
│   ├── unit/                  # Unit tests (Bash syntax, YAML, configs, versioning, Docs as Code, fix_mounts)
│   │   ├── test_syntax.py
│   │   ├── test_config_consistency.py
│   │   ├── test_docs_governance.py
│   │   ├── test_versioning.py
│   │   └── test_fix_mounts.sh
│   └── integration/           # Remote infrastructure tests (Hardware, Samba, Docker, HTTP, Tunnels)
│       ├── test_homelab_integration.py
│       ├── test_storage_and_mounts.sh
│       ├── test_samba_services.sh
│       ├── test_docker_stacks.sh
│       ├── test_http_endpoints.sh
│       ├── test_remote_tunnels.sh
│       ├── test_config_unification.sh
│       └── test_betor_arr_hardlinks.sh
└── setup_umbrelos.sh          # Main interactive orchestrator (supports --all)
```

---

Developed with care to transform the **Blackview MP100 Pro** into a high-availability Homelab for the family! 🚀
