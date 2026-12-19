🌐 **Language / Idioma:** **English** | [Português (PT-BR)](05_etapa4_radarr_sonarr_bazarr.pt-BR.md)

# 🎬 Stage 4: Content Managers (Radarr, Sonarr, and Bazarr)

### 🔹 STAGE 4: Content Managers (Radarr, Sonarr, and Bazarr)

Now we sync Prowlarr directly with Radarr and Sonarr so they automatically receive the indexers.

#### 4.1. Connect Prowlarr to Radarr and Sonarr
1. In **Radarr** (`http://umbrel.local:7878`):
   - Go to **Settings ➡️ General** and copy the **API Key**.
2. In **Sonarr** (`http://umbrel.local:8989`):
   - Go to **Settings ➡️ General** and copy the **API Key**.
3. Go back to **Prowlarr** (`http://umbrel.local:9696`):
   - Go to **Settings ➡️ Apps** ➡️ click **+**:
     - Add **Radarr**:
       - Prowlarr Server: `http://prowlarr:9696`
       - Radarr Server: `http://radarr:7878`
       - API Key: Paste Radarr's key.
       - Click **Test** and save.
     - Add **Sonarr**:
       - Prowlarr Server: `http://prowlarr:9696`
       - Sonarr Server: `http://sonarr:8989`
       - API Key: Paste Sonarr's key.
       - Click **Test** and save.
   - Click the **Sync App Indexers** button at the top of the page. Done! All Prowlarr indexers are now automatically available inside Radarr and Sonarr!

#### 4.2. Configure Destination Folders, Dual Audio Rules, and Download Client

- **In Sonarr (`http://sonarr.pk.local`):**
  - **Settings ➡️ Media Management:**
    - **Root Folders:** Add `/media/series/` (which maps natively to `/home/umbrel/umbrel/external/disk1/media/series`).
    - **Season Folder:** Enable the season folder option (`Season {season:00}`). 
      > [!IMPORTANT]
      > Jellyfin requires series to be inside season subfolders (e.g., `Silo/Season 03/ep.mkv`). If episodes are left loose in the series root folder, Jellyfin classifies them as *Season Unknown* and blocks playback with the error *"Could not find a valid media source to play"*.
  - **Settings ➡️ Download Clients:** Add `qBittorrent` (Host: `qbittorrent`, Port: `8085`).
  - **Settings ➡️ Custom Formats (Dual Audio / Dubbed Rule):**
    - Click **`+`** and create a format named `Português / Dual Áudio`.
    - Add the **Language** condition: `Portuguese`.
    - Add the **Release Title** condition: `\b(DUAL|DUBLADO|PT-?BR|BRAZILIAN|PORTUGUESE)\b` *(avoid the word `MULTI`, as European trackers use `MULTI` for English/French/German)*.
    - Go to **Settings ➡️ Profiles ➡️ `HD-1080p`**, scroll to Custom Formats, and assign a score of **`1500`** to this format.
  - **Settings ➡️ Connect (Notify Jellyfin automatically):**
    - Add a **Jellyfin** connection: Host `http://192.168.0.8:8096`, enter the Jellyfin API Key.

- **In Radarr (`http://radarr.pk.local`):**
  - **Settings ➡️ Media Management:**
    - **Root Folders:** Add `/media/movies/` (which maps natively to `/home/umbrel/umbrel/external/disk1/media/movies`).
  - **Settings ➡️ Download Clients:** Add `qBittorrent` (Host: `qbittorrent`, Port: `8085`).
  - **Settings ➡️ Custom Formats:**
    - Create the format `Dual Áudio PT-BR` with the **Release Title** condition: `\b(DUAL|DUBLADO|PT-?BR|BRAZILIAN|PORTUGUESE)\b`.
    - In **Profiles ➡️ `HD-1080p`**, assign a score of **`1500`** to it.
  - **Settings ➡️ Connect:** Add Jellyfin (`http://192.168.0.8:8096`).

#### 4.3. Bazarr (Portuguese Subtitles) - [Pending Validation]
1. Access `http://umbrel.local:6767` (or `http://bazarr.pk.local`).
2. Go to **Settings ➡️ Sonarr** and connect by entering host `sonarr:8989` and Sonarr's API Key.
3. Go to **Settings ➡️ Radarr** and connect by entering host `radarr:7878` and Radarr's API Key.
4. In **Settings ➡️ Providers**, add subtitle providers (OpenSubtitles.com, Subdl, Legendas.tv):
   - Enter credentials if required by the provider.
   - In **Settings ➡️ Languages**, set the default search languages to **Portuguese (Brazil) / pt-BR**.
   > [!NOTE]
   > Practical subtitle synchronization and automatic downloading alongside video files on `disk1` has been documented and is tracked in Issue 4 of [Docs/issues/issues_e_pendencias.md](../../issues/issues_e_pendencias.md) for subsequent testing and validation.

#### 4.4. How to Completely Remove a Movie/Series (Full Cleanup)
If you no longer want a piece of content or want to re-download it from scratch:
1. **In Radarr (Movies) or Sonarr (Series):**
   - Open the movie or series card.
   - Click the red trash icon (**Delete**).
   - **VERY IMPORTANT:** Check the **`Delete files from disk`** box (to remove the videos from the physical movies/series folder on `disk1`) and confirm.
2. **In qBittorrent (`http://torrent.pk.local`):**
   - If the torrent is still in the list as completed/seeding, right-click it ➡️ **Delete** (or press `Shift + Delete`).
   - Check the option: **`Also permanently delete the files`** (cleans up the temporary torrents folder on `disk1`).
3. **In Jellyseerr (`http://pedidos.pk.local`):**
   - Go to the **Requests** menu.
   - Locate the request and click **Delete Request** (to unlink it from the family portal).

#### 4.5. Hand-Picking a Torrent (Interactive Search 👤🔍)
If you don't want Sonarr or Radarr to perform a blind automatic download:
1. Open the Series or Movie page.
2. Click the **person with magnifying glass icon (👤🔍)**:
   - A table with all torrents found across indexers will be displayed in real time.
   - You can check exact filenames, sizes, seed counts, and audio tags.
   - To download a specific release, just click the **download icon (📥)** on the far right of that row!

---
