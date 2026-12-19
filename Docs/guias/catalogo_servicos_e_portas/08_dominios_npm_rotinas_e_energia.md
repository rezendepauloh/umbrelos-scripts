🌐 **Language / Idioma:** **English** | [Português (PT-BR)](08_dominios_npm_rotinas_e_energia.pt-BR.md)

# 🛡️ Local NPM Domains (*.pk.local), Routines, and 24/7 Power

## 3. Friendly Domains Table in NPM (`*.pk.local`) with Native HTTPS

All services have a local wildcard SSL certificate issued by our private Certificate Authority (`Homelab Root CA`), enabling 100% secure access via `https://` without browser warnings.

| Desired Domain | Tailscale Access | Forward Host / Container | Internal Port | SSL / HTTPS | Websockets | Description / Service |
| :--- | :--- | :--- | :---: | :---: | :---: | :--- |
| `https://umbrel.pk.local` | `https://umbrel.tail9accc5.ts.net` | `172.18.0.1` *(host)* | `80` | Active 🔒 | Yes ✅ | Main umbrelOS Dashboard |
| `https://dockge.pk.local` | `http://umbrel.tail9accc5.ts.net:5001` | `dockge` | `5001` | Active 🔒 | Yes ✅ | Docker Stacks Manager |
| `https://npm.pk.local` | `http://umbrel.tail9accc5.ts.net:81` | `127.0.0.1` *(NPM)* | `81` | Active 🔒 | Yes ✅ | Nginx Proxy Manager Web UI |
| `https://dozzle.pk.local` | `http://umbrel.tail9accc5.ts.net:8888` | `dozzle` | `8080` | Active 🔒 | Yes ✅ | Real-Time Log Viewer |
| `https://it.pk.local` *(or tools)* | `http://umbrel.tail9accc5.ts.net:8080` | `it-tools` | `80` | Active 🔒 | No | IT Utilities (IT-Tools) |
| `https://terminal.pk.local` | `http://umbrel.tail9accc5.ts.net:7681` | `ttyd` | `7681` | Active 🔒 | Yes ✅ | Web Terminal (ttyd) |
| `https://syncthing.pk.local` | `http://umbrel.tail9accc5.ts.net:8384` | `syncthing` | `8384` | Active 🔒 | No | File Synchronization |
| `https://torrent.pk.local` | `http://umbrel.tail9accc5.ts.net:8085` | `qbittorrent` | `8085` | Active 🔒 | No | Web BitTorrent Client |
| `https://pedidos.pk.local` | `http://umbrel.tail9accc5.ts.net:5055` | `jellyseerr` | `5055` | Active 🔒 | Yes ✅ | JellySeerr (Media Requests) |
| `https://prowlarr.pk.local` | `http://umbrel.tail9accc5.ts.net:9696` | `prowlarr` | `9696` | Active 🔒 | No | Indexer Manager |
| `https://jackett.pk.local` | `http://umbrel.tail9accc5.ts.net:9117` | `jackett` | `9117` | Active 🔒 | No | Legacy Indexers |
| `https://radarr.pk.local` | `http://umbrel.tail9accc5.ts.net:7878` | `radarr` | `7878` | Active 🔒 | No | Movie Automation |
| `https://sonarr.pk.local` | `http://umbrel.tail9accc5.ts.net:8989` | `sonarr` | `8989` | Active 🔒 | No | Series Automation |
| `https://bazarr.pk.local` | `http://umbrel.tail9accc5.ts.net:6767` | `bazarr` | `6767` | Active 🔒 | No | Subtitle Automation |
| `https://jellyfin.pk.local` | `http://umbrel.tail9accc5.ts.net:8096` | `192.168.0.8` *(host)* | `8096` | Active 🔒 | Yes ✅ | Jellyfin Streaming Server |
| `https://fotos.pk.local` | `http://umbrel.tail9accc5.ts.net:2283` | `192.168.0.8` *(host)* | `2283` | Active 🔒 | Yes ✅ | Immich Photo Gallery |
| `https://home.pk.local` | `http://umbrel.tail9accc5.ts.net:8123` | `192.168.0.8` *(host)* | `8123` | Active 🔒 | Yes ✅ | Home Assistant Automation |
| `https://nuvem.pk.local` | `http://umbrel.tail9accc5.ts.net:8081` | `192.168.0.8` *(host)* | `8081` | Active 🔒 | Yes ✅ | Nextcloud File Cloud |
| `https://adguard.pk.local` | `http://umbrel.tail9accc5.ts.net:8095` | `192.168.0.8` *(host)* | `8095` | Active 🔒 | No | AdGuard Home DNS Sinkhole |
| `https://karteman.pk.local` | `http://umbrel.tail9accc5.ts.net:8091` | `karteman-app` | `8081` | Active 🔒 | Yes ✅ | Karteman Platform |
| `https://investimentos.pk.local` | `http://umbrel.tail9accc5.ts.net:8094` | `192.168.0.8` *(host)* | `8094` | Active 🔒 | Yes ✅ | Personal Investments App |
| `https://diarios.pk.local` | `http://umbrel.tail9accc5.ts.net:8093` | `verifica-diarios-app` | `8093` | Active 🔒 | Yes ✅ | Official Gazettes Checker Bot |

---

## 4. Automatic Background Routines

You don't need to worry about data integrity, as two essential routines are already active:

1. **Daily SnapRAID Sync (03:00):**
   - Syncs parity on the 3rd external HDD with new data added to disks 1 and 2.
   - Log available at: `/var/log/snapraid-sync.log`.

2. **Database Backups (04:00):**
   - Generates compressed `.sql.gz` dumps of PostgreSQL and SQLite databases (Immich, Nextcloud, etc.).
   - Files saved in: `/mnt/storage/backups/databases/` (with 7-day retention).

---

## 5. Power Management: 24/7 Server Mode and Power Saving (Idle)

For a home lab to run seamlessly without interruptions, the system was configured to **never suspend or hibernate**, while still saving power with maximum efficiency:

1. **How Idle (Smart Idling) works:**
   - **Processor (Intel Core i5-12450H):** When no one is streaming or downloading, the kernel enters low-power states (*C-States*). Voltage and clock speed drop drastically, drawing only ~5W to 10W at the wall. The system remains 100% awake and ready to respond in milliseconds.
   - **External Drives (USB HDDs):** `hdparm` manages disk spindown to save power when there is no read/write activity.

2. **What was disabled (Outage Prevention):**
   - **Suspend/Sleep:** Would turn off the network interface and freeze containers.
   - **Hibernate:** Would power down the machine completely.
   - **Idle Action (`IdleAction=ignore`):** `systemd-logind` does not force suspend due to lack of terminal/keyboard activity.

3. **Applied commands (recorded in `01_system_prep.sh`):**
   ```bash
   # Mask suspend and hibernate targets
   sudo systemctl mask sleep.target suspend.target hibernate.target hybrid-sleep.target

   # Configure systemd-logind to ignore suspend events
   sudo bash -c 'cat << "EOF" > /etc/systemd/logind.conf.d/99-homelab-nosleep.conf
   [Login]
   HandleLidSwitch=ignore
   HandleLidSwitchExternalPower=ignore
   HandleSuspendKey=ignore
   HandleHibernateKey=ignore
   IdleAction=ignore
   EOF'
   sudo systemctl restart systemd-logind
   ```
