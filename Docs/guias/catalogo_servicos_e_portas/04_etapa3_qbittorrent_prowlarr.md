🌐 **Language / Idioma:** **English** | [Português (PT-BR)](04_etapa3_qbittorrent_prowlarr.pt-BR.md)

# 📥 Stage 3: Download Client and Indexers (qBittorrent + Prowlarr)

### 🔹 STAGE 3: Download Client and Indexers (qBittorrent + Prowlarr)

Movie and series automation depends on a download client and torrent searchers.

#### 3.1. Retrieve the qBittorrent Password, Allow Reverse Proxy, and Change Password
By default, recent versions of qBittorrent block access through a Reverse Proxy (`torrent.pk.local`) returning `Unauthorized` due to CSRF validation.

To allow access via reverse proxy and retrieve the temporary password, run over SSH on Umbrel:
```bash
# 1. Stop qBittorrent
sudo docker stop qbittorrent

# 2. Disable CSRF protection and Host validation to allow the local domain
CONF_FILE="/home/umbrel/umbrelos-scripts/compose/arr-stack/data/qbittorrent/config/qBittorrent/qBittorrent.conf"
sudo sed -i '/WebUI\\CSRFProtection/d' "$CONF_FILE" 2>/dev/null || true
sudo sed -i '/WebUI\\HostHeaderValidation/d' "$CONF_FILE" 2>/dev/null || true
sudo bash -c "cat << 'EOF' >> '$CONF_FILE'
WebUI\CSRFProtection=false
WebUI\HostHeaderValidation=false
EOF"

# 3. Start qBittorrent and view the temporary password
sudo docker start qbittorrent
sudo docker logs qbittorrent 2>&1 | grep "temporary password"
```

1. Copy the displayed password (e.g., `Qg5TjNefp`).
2. Open in your browser: **`http://torrent.pk.local`** (or `http://umbrel.local:8085`).
3. Sign in with:
   - **Username:** `admin`
   - **Password:** The copied temporary password.
4. Inside qBittorrent:
   - Go to menu: **Tools** ⚙️ ➡️ **Options** ➡️ **Web UI** tab.
   - Change the username and set your new permanent password.
   - In the **Downloads** tab, confirm that the default save path is `/media/torrents/` (which maps internally to `/home/umbrel/umbrel/external/disk1/media/torrents`).
   - Save at the bottom.

#### 3.2. Configure Prowlarr (`http://prowlarr.pk.local` or `:9696`)

1. **Initial access and credentials:**
   - Access **`http://prowlarr.pk.local`** and set your username and password in **Settings ➡️ General** (Authentication Method: *Forms*).

2. **Configure the FlareSolverr Proxy (Cloudflare Protection Bypass):**
   > [!IMPORTANT]
   > Public sites like 1337x and TorrentGalaxy enable Cloudflare bot protection. FlareSolverr solves challenges automatically in the background.
   - Go to **Settings ➡️ Indexers**.
   - In the **Indexer Proxies** section, click **`+`** and select **FlareSolverr**.
   - Fill in:
     - **Name:** `FlareSolverr`
     - **Tags:** `flaresolverr` *(Press Enter to lock the tag! If left empty, Prowlarr marks the proxy as `Disabled`)*.
     - **Host:** `http://flaresolverr:8191`
     - **Request Timeout:** `60` seconds.
   - Click **Test** (should return a green `✓`) and then **Save**.

3. **Add Indexers in Prowlarr:**
   - Go to **Indexers ➡️ Add Indexer**:
     - **Catálogo BeTor (Brazilian National PT-BR / Dual Audio Searcher):**
       - The custom definition file (`betor.yml`) is installed at `/config/Definitions/Custom/betor.yml` in Prowlarr.
       - In the indexer search, look for **Catálogo BeTor** (or **BeTor**).
       - **Base URL:** `http://betor-api:8000/` (connects directly to the local API of the BeTor stack managed in Dockge).
       - **Tags:** Leave blank (do not use the `flaresolverr` tag, as communication is internal and direct between containers).
       - Click **Test** (should return a green `✓`) and click **Save**.
       - Set **Priority to `1`** so Sonarr and Radarr always prefer the Brazilian catalog!
     - **The Pirate Bay** (TPB): Add with Priority `2`.
     - **YTS:** Add directly for compact original HD/4K movies.
     - **1337x:**
       - Scroll to the bottom of the modal (or click the top-left gear *Show Advanced*).
       - In the **Tags** field, add `flaresolverr` (Enter).
       - Click **Test** and save.
     - **TorrentGalaxy:** Add with the `flaresolverr` tag.
     - **EZTV:** Focused on TV series episodes and seasons.

4. **Sync with Radarr and Sonarr:**
   - In the **Indexers** menu, click the circular **Sync App Indexers** (🔄) button.
   - Prowlarr will instantly inject Catálogo BeTor into Sonarr and Radarr.

5. **Connect the Download Client (qBittorrent):**
   - Go to **Settings ➡️ Download Clients**:
   - Click **`+`** and select **qBittorrent**:
     - **Name:** `qBittorrent`
     - **Host:** `qbittorrent` (internal communication on the `homelab_network` Docker network).
     - **Port:** `8085`
     - **Username:** `admin` (or the username you set in qBittorrent).
     - **Password:** Your configured qBittorrent password.
   - Click **Test** (should display a green `✓`) and then **Save**.

> [!TIP]
> **How BeTor Works in the Homelab (High-Speed Local API + Continuous Scraping):**
>
> 1. **Local Architecture (Zero Cloudflare and Instant Response):**
>    - BeTor runs locally in the stack managed by **Dockge** (`compose/betor/docker-compose.yml`), listening on internal port `8005` (`http://betor-api:8000`).
>    - In Prowlarr, the **Catálogo BeTor** indexer connects directly to the local API (`http://betor-api:8000/`) without needing the `flaresolverr` tag, eliminating delays and internet Cloudflare blocks.
>    - Mapped categories: `5000` (TV), `5030` (TV/SD), `5040` (TV/HD), `2000` (Movies), `2030` (Movies/SD), `2040` (Movies/HD).
>
> 2. **Continuous Catalog Scanning and Updating:**
>    - **Automatic Cron Routine:** Every 6 hours (`/etc/cron.d/betor-sync`), the system triggers the ScrapyD spiders (`comando-torrents` and `bludv`) to feed MongoDB with the latest dubbed/dual-audio movie and series releases.
>    - **To manually force a search for a specific movie or series at any time:**
>      Run over SSH on the mini PC:
>      ```bash
>      sudo docker exec -it prowlarr curl -s -X POST http://betor-scrapyd:6800/schedule.json -d project=betor -d spider=comando-torrents -d search="series-name"
>      sudo docker exec -it prowlarr curl -s -X POST http://betor-scrapyd:6800/schedule.json -d project=betor -d spider=bludv -d search="series-name"
>      ```
>    - New torrents land in the local MongoDB within seconds and become immediately available in Sonarr and Radarr searches!

---
