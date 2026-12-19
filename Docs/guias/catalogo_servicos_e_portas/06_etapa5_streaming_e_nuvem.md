🌐 **Language / Idioma:** **English** | [Português (PT-BR)](06_etapa5_streaming_e_nuvem.pt-BR.md)

# 🍿 Stage 5: Streaming and Family Cloud (Jellyfin, Nextcloud, Immich, Jellyseerr)

### 🔹 STAGE 5: Streaming, Discovery, and Family Cloud

#### 5.1. Jellyfin (Streaming Server)

> [!NOTE]
> **How umbrelOS maps native Jellyfin:**
> The official Jellyfin container from the Umbrel App Store has access to the `/downloads` folder (which on the host points to `/home/umbrel/umbrel/home/Downloads`).
> So that Jellyfin can see your media from MergerFS storage (`/mnt/storage/media`), we created persistent *bind mounts*:
> ```bash
> sudo mkdir -p /home/umbrel/umbrel/home/Downloads/{Movies,Series,Music}
> sudo mount --bind /mnt/storage/media/movies /home/umbrel/umbrel/home/Downloads/Movies
> sudo mount --bind /mnt/storage/media/series /home/umbrel/umbrel/home/Downloads/Series
> sudo mount --bind /mnt/storage/media/music /home/umbrel/umbrel/home/Downloads/Music
> ```
> *(Already persisted in `/etc/fstab` with the `nofail` flag).*

1. **Access:** **`http://jellyfin.pk.local`** (or `http://192.168.0.8:8096`).
2. **Welcome Wizard:**
   - Create the administrator username and password.
   - Select your preferred language: **Português (Brasil)**.
3. **Add Media Libraries:**
   - Click **Add Media Library**:
     - **Content type: Movies** ➡️ Display name: `Filmes` ➡️ Folders (+): select **`/downloads/media/movies`** (which maps natively to `disk1`).
     - **Content type: Shows** ➡️ Display name: `Séries` ➡️ Folders (+): select **`/downloads/media/series`** (which maps natively to `disk1`).
     - **Content type: Music** (optional) ➡️ Folders (+): select **`/downloads/media/music`**.
   - Metadata language: **Portuguese**, Country: **Brazil**.
   > [!NOTE]
   > **Arr-Stack Integration Status (Pending Full Validation):**
   > Files downloaded and imported by Radarr/Sonarr already land automatically in the correct folders on `disk1`. However, automatic notification via **Settings > Connect** (Jellyfin API Key) to trigger an instant scan after download completion needs fine-tuning so the library updates without manual intervention on the *"Scan All Libraries"* button.

4. **Enable Hardware Transcoding (Intel Quick Sync Video - QSV):**
   - Go to the sidebar menu (3-bar icon) ➡️ **Dashboard** ➡️ **Playback**.
   - Under **Hardware acceleration**, select: **Intel QuickSync (QSV)**.
   - Enable the hardware decoders supported by the i5-12450H: `H264`, `HEVC`, `VC1`, `VP9`, `AV1`.
   - Click **Save** at the bottom.

5. **Official "Intro Skipper" Plugin (Netflix-style Skip Intro Button):**
   - Go to **Dashboard ➡️ Plugins ➡️ Catalog ➡️ Repositories (+)**:
     - Add: `https://intro-skipper.org/manifest.json`
   - In the plugin catalog, install **Intro Skipper** and restart the container:
     ```bash
     sudo docker restart jellyfin_server_1 jellyfin_app_proxy_1
     ```
   - In **Dashboard ➡️ Plugins ➡️ Intro Skipper**, enable *"Automatically analyze new media"*. When playing any episode with a recognized intro, the **Skip Intro** button appears on screen!

6. **Live TV (IPTV and EPG Guide):**
   - In **Dashboard ➡️ Live TV**:
     - **M3U Tuner:** `https://iptv-org.github.io/iptv/countries/br.m3u`
     - **XMLTV Guide (EPG):** `https://iptv-org.github.io/epg/guides/br/guide.epg.in.xml`
   > [!NOTE]
   > **Reality of commercial free-to-air broadcasters (Record, Band, SBT):**
   > Public educational and state channels (such as **Canal Futura**, **TV Cultura**, **TV Brasil**) stream with permanent direct links without restrictions and work instantly in Jellyfin.
   > **Record Nacional** and **Band**, however, use protected Akamai/PlayPlus streaming infrastructure with short-lived JWT tokens and regional IP restrictions. In public open GitHub lists, the Record link (`http://170.84.165.204/Record_HD/index.m3u8`) frequently returns `403 Forbidden` when the origin server rotates keys. For reliable Record on the living room TV, **Record News (Pluto TV)** streaming channels work continuously, or you can use a private/dedicated M3U list with an integrated relay proxy.

#### 5.2. Jellyseerr (`http://pedidos.pk.local` or `:5055`)
1. Create the administrator account or sign in with integrated login.
2. Select **Jellyfin** as the media server:
   - **Jellyfin URL:** `http://192.168.0.8` *(use the machine's static IP, as `umbrel.local` via mDNS does not resolve inside Docker containers)*.
   - **Port:** `8096`
   - Sign in with the username and password created in Jellyfin.
3. Connect **Radarr** (`http://radarr:7878`) and **Sonarr** (`http://sonarr:8989`) by entering their respective API Keys.
4. *Proven result:* When requesting any content through Jellyseerr (`http://pedidos.pk.local`):
   - If already available, Sonarr/Radarr locates it via Prowlarr and sends it to qBittorrent immediately.
   - If the movie is upcoming/in theaters, it is registered and monitored in Radarr; as soon as it hits the internet in WEB-DL/BluRay, the download happens automatically with zero human intervention!

#### 5.3. Nextcloud (Personal Cloud & Family Sharing)

Umbrel's official Nextcloud has been fully validated and integrated with the **physical external HDDs and Samba**:

1. **Web Access and Credentials:**
   - Local URL: `http://umbrel.local:8081` (or `http://192.168.0.8:8081` / `http://nuvem.pk.local`).
   - General Administrator User: `umbrel` (password from Umbrel initial dashboard / `SYSTEM_PASSWORD`).
   - Personal User Paulo: `paulo` | Password: `<set in config.env / profile>`.
   - Personal User Kamila: `kamila` | Password: `<set in config.env / profile>`.

   > 💡 **How to Recover or Reset User Passwords via Command Line (`occ`):**
   > If you forget a password or have authentication issues, you can reset it directly over SSH (`umbrel@192.168.0.8`):
   > ```bash
   > NC_CONTAINER=$(sudo docker ps --format '{{.Names}}' | grep -E 'nextcloud.*(app|web|server)' | head -n 1)
   >
   > # 1. List registered users in the system
   > sudo docker exec -u www-data "$NC_CONTAINER" php occ user:list
   >
   > # 2. Interactively reset the password (minimum 10 characters)
   > sudo docker exec -it -u www-data "$NC_CONTAINER" php occ user:resetpassword <username>
   > ```

2. **Unified Storage Architecture (Nextcloud ↔ Samba ↔ External HDDs):**
   - Nextcloud's core runs fast on the NVMe SSD, while **all personal and shared files are written directly to the physical external HDDs (`disk2`)** via the official *External Storage Support* (`files_external`) app:
     - **`Meus Arquivos` (Paulo):** Points to `/storage/users/paulo` (the exact Samba share `smb://192.168.0.8/Paulo`). Visible exclusively to Paulo.
     - **`Meus Arquivos` (Kamila):** Points to `/storage/users/kamila` (Samba share `smb://192.168.0.8/Kamila`). Visible exclusively to Kamila.
     - **`Compartilhado`:** Points to `/storage/shared` (Samba share `smb://192.168.0.8/Compartilhado`). Visible and editable by both!
   - *Practical result:* Any file added via Samba on Pop!_OS appears in Nextcloud. Any file uploaded through the Nextcloud mobile app lands in the exact same Samba folder!

3. **Persistent Volume Mapping in Compose:**
   - In `/home/umbrel/umbrel/app-data/nextcloud/docker-compose.yml`:
     ```yaml
     volumes:
       - ${APP_DATA_DIR}/data/nextcloud:/var/www/html
       - /home/umbrel/umbrel/external/disk2/users:/storage/users
       - /home/umbrel/umbrel/external/disk2/shared:/storage/shared
     ```

4. **Remote Access via Tailscale (`trusted_domains` and `trusted_proxies` Configuration):**
   - When accessing Nextcloud from a smartphone via Tailscale (`http://<TAILSCALE_IP>:8081` or `http://<MAGIC_DNS>:8081`), Nextcloud blocks access by default displaying *"Access through untrusted domain"*.
   - **Canonical and Persistent Solution via `occ` (run over SSH on the mini PC):**
     ```bash
     NC_CONTAINER=$(sudo docker ps --format '{{.Names}}' | grep -E 'nextcloud.*(app|web|server)' | head -n 1)

     # 1. Add Tailscale IP and MagicDNS to trusted domains
     sudo docker exec -u www-data "$NC_CONTAINER" php occ config:system:set trusted_domains 3 --value="<YOUR_TAILSCALE_IP>"
     sudo docker exec -u www-data "$NC_CONTAINER" php occ config:system:set trusted_domains 4 --value="<YOUR_TAILSCALE_MAGICDNS>"
     sudo docker exec -u www-data "$NC_CONTAINER" php occ config:system:set trusted_domains 5 --value="192.168.0.8"
     sudo docker exec -u www-data "$NC_CONTAINER" php occ config:system:set trusted_domains 6 --value="nuvem.pk.local"
     sudo docker exec -u www-data "$NC_CONTAINER" php occ config:system:set trusted_domains 7 --value="umbrel.local"

     # 2. Configure Tailscale subnet and LAN as trusted proxies
     sudo docker exec -u www-data "$NC_CONTAINER" php occ config:system:set trusted_proxies 0 --value="100.64.0.0/10"
     sudo docker exec -u www-data "$NC_CONTAINER" php occ config:system:set trusted_proxies 1 --value="192.168.0.0/16"

     # 3. Verify the updated list
     sudo docker exec -u www-data "$NC_CONTAINER" php occ config:system:get trusted_domains
     ```
   - This change writes directly to Nextcloud's persistent `config/config.php` file in the Umbrel volume, remaining active across reboots.

5. **How to Connect and Sync on All Devices (Official Apps):**

   > 💡 **Golden Connectivity Tip:**
   > - **At Home (Local Wi-Fi):** Use `http://192.168.0.8:8081` or `http://nuvem.pk.local` (or `http://umbrel.local:8081`).
   > - **Away from Home / 4G / 5G / Anywhere:** Enable the **Tailscale** VPN on the device and use the Tailscale address (e.g., `http://<TAILSCALE_IP>:8081` or `http://<YOUR_TAILSCALE_MAGICDNS>:8081`).
   > - **Top Recommendation:** If you keep Tailscale active on your smartphone, tablet, or laptop, you can register the Tailscale address directly in the app; it will then sync 100% transparently both at home and away!

   - 📱 **Android (Samsung Smartphones & Tablets - Galaxy / Tab):**
     1. Install the official **Nextcloud** app from the Google Play Store.
     2. Upon opening, tap **Log in**.
     3. In the server address field, enter:
        `http://<TAILSCALE_IP>:8081` (or `http://192.168.0.8:8081` if on Wi-Fi).
     4. An internal browser window will open requesting login: sign in with `paulo` (or `kamila`) and the respective password.
     5. Tap **Grant access**.
     6. **Tip for Photo Backup (Auto Upload):**
        - In the app's sidebar menu, go to **Auto upload**.
        - Enable the `Camera` (DCIM) folder.
        - Check *"Only upload when charging"* and *"Only upload via Wi-Fi"* as preferred.

   - 🍏 **iOS / iPadOS (iPhone and iPad):**
     1. Install the **Nextcloud** app from the Apple App Store.
     2. Open the app and tap **Log in**.
     3. Enter the address: `http://<TAILSCALE_IP>:8081` (or `http://192.168.0.8:8081`).
     4. Authenticate with your personal account (`paulo` or `kamila`).
     5. Nextcloud on iOS integrates natively with Apple's **Files** app!
        - Open the **Files** app, tap the three dots (`...`) ➡️ **Edit Sidebar**, and toggle **Nextcloud** on.
        - You will be able to save Word documents, PDFs, notes, and spreadsheets directly to Nextcloud just like iCloud Drive.

   - 🐧 **Linux (Pop!_OS Desktop):**
     - **Option 1 (Official Sync Client - Google Drive/Dropbox Style):**
       - Install the official desktop client via Flatpak or APT:
         ```bash
         flatpak install flathub com.nextcloud.desktopclient.nextcloud
         # or: sudo apt install nextcloud-desktop
         ```
       - Open Nextcloud, enter the server address (`http://192.168.0.8:8081` or Tailscale IP), authenticate in the browser, and choose which local folder to keep synced.
     - **Option 2 (Direct Local Network Access - Zero Disk Space Used):**
       - On Pop!_OS, the fastest way to access the same files is via **Samba (Nautilus)**:
         Press `Ctrl + L` in Nautilus and connect to `smb://192.168.0.8/Paulo` or `smb://192.168.0.8/Compartilhado`. Anything you place there instantly appears in Nextcloud.

   - 🪟 **Windows (PC / Laptop):**
     1. Download the official **Nextcloud Desktop Client** installer at [nextcloud.com/install](https://nextcloud.com/install/#install-clients).
     2. Install and open the program.
     3. Click **Log in** and enter `http://192.168.0.8:8081` (or Tailscale IP).
     4. Authorize in the web browser with your username and password.
     5. Nextcloud will create a folder in your Windows Explorer (with Virtual Files / on-demand support), letting you view everything without downloading unnecessary gigabytes.

#### 5.4. File Synchronization: Nextcloud Desktop Client (Active) & Syncthing (Strategic Standby)

1. **Active Sync Engine (Nextcloud Desktop Client):**
   - The **Nextcloud Desktop Client** app (installed via Flatpak on Pop!_OS and official client on Windows 11) is the official and exclusive engine for syncing personal and shared document folders:
     - `Meus Arquivos` ➡️ Synced with `/home/umbrel/umbrel/external/disk2/users/<user>` and accessible via Samba (`\\192.168.0.8\<User>`).
     - `Compartilhado` ➡️ Synced with `/home/umbrel/umbrel/external/disk2/shared` and accessible via Samba (`\\192.168.0.8\Compartilhado`).
   - On Pop!_OS, the client is already configured in autostart (`21_autostart_config.sh`) running with `--background`.
   - **Golden Rule:** Do not use other automatic sync programs (such as Syncthing) operating on the same local Nextcloud folder to avoid *file lock* contention and duplicates.

2. **Syncthing (Operational in Homelab / Standby on Clients):**
   - The **Syncthing** container runs in the `management` stack (`http://192.168.0.8:8384` or `http://syncthing.pk.local:8384`) and is 100% functional.
   - The package and firewall rules (`22000/tcp`, `22000/udp`, `21027/udp`) are already integrated into the Pop!_OS automation scripts (`04_pacotes_base_dev.sh` and `26_limpeza_otimizacao.sh`).
   - Keep it as a backup/standby tool for workflows where Nextcloud is not ideal (e.g., continuous P2P syncing of heavy source-code directories, local git repositories, or high-write-rate temporary folders).

#### 5.5. Immich (Self-Hosted Google Photos with AI, Facial Recognition, and Mobile Backup)

**Immich** is the definitive modern alternative to Google Photos / Apple Photos. It runs on port `:2283` (`http://192.168.0.8:2283` or `http://fotos.pk.local`):

1. **Secure Photo Storage on External HDD (`disk2/immich`):**
   - Original photo files, videos, thumbnails, and backups are stored directly on the dedicated disk:
     `/home/umbrel/umbrel/external/disk2/immich`
   - The volume is kept persistent by `homelab-daemon.sh`, ensuring Umbrel App Store updates do not reset the mount point.

2. **First Access and Administrator Setup:**
   - Open in your browser: `http://192.168.0.8:2283` (or `http://fotos.pk.local`).
   - Click **Getting Started** and create the main Administrator account (`Paulo`).
   - In the admin panel (**Administration** ➡️ **User Management**):
     - Create the user for `Kamila` with email and a strong password.
     - *(Optional)* Enable **Partner Sharing** so you and Kamila can view each other's photos directly in the main timeline or in separate tabs.

3. **Mobile App Setup (Android and iOS):**
   - Download the official **Immich** app from the [Google Play Store](https://play.google.com/store/apps/details?id=app.alextran.immich) or the [Apple App Store](https://apps.apple.com/app/immich/id1613945652).
   - Upon opening the app, enter the **Server Endpoint URL**:
     - *On home Wi-Fi:* `http://fotos.pk.local:2283` (or `http://192.168.0.8:2283`).
     - *Away from home / 4G / 5G:* Connect the **Tailscale** VPN on your phone and use the mini PC's Tailscale IP (e.g., `http://<TAILSCALE_IP>:2283`).
   - Sign in with your account.
   - In the **Backup** tab:
     - Select the camera albums you want to sync (`DCIM/Camera`, `WhatsApp Images`, etc.).
     - Enable *Background backup*.
