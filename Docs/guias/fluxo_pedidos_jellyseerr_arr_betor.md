🌐 **Language / Idioma:** **English** | [Português (PT-BR)](fluxo_pedidos_jellyseerr_arr_betor.pt-BR.md)

# 🎬 Daily Request and Download Workflow (Jellyseerr → Arr-Stack → BeTor → Hardlinks)

Practical guide to the recommended workflow for requesting movies and TV shows in **Dual Audio (PT-BR / EN)** without duplicating disk space on `disk1`.

---

## 1. Standard Workflow (Automatic)

```
Jellyseerr (pedidos.pk.local / :5055)
   │
   ▼ sends the request
Radarr (Movies :7878) / Sonarr (TV Shows :8989)
   │
   ▼ searches indexers (BeTor Priority=1 + Custom Format Dual Audio +1500)
Prowlarr (:9696) ──▶ Catálogo BeTor (betor-api:8000) / YTS / TPB
   │
   ▼ sends the magnet (radarr / tv-sonarr category)
qBittorrent (:8085) ──▶ saves to /media/torrents/
   │
   ▼ upon reaching 100%, Radarr/Sonarr automatically create a hardlink
/media/movies/ or /media/series/ ──▶ Jellyfin (:8096)
```

> [!IMPORTANT]
> **Do not use the *"Add release to download client"* button directly in Prowlarr** for movies/TV shows you want in Jellyfin. Prowlarr only sends the torrent to the `prowlarr` category without notifying Radarr/Sonarr, so the file is neither renamed nor automatically hardlinked.

---

## 2. How to Check or Swap a Selected Release

1. **Request the title in Jellyseerr** (`pedidos.pk.local` or `:5055`).
2. **Check in Radarr (`:7878`), Sonarr (`:8989`), or qBittorrent (`:8085`)** which release was started.
3. **If it is not the desired version** (e.g., English-only or unsuitable size):
   - In **qBittorrent**, cancel and delete the torrent (checking the option to delete temporary files) — or remove it from the **Activity** tab in Radarr/Sonarr.
   - In **Radarr/Sonarr**, open the movie/show page and click **Interactive Search (👤🔍)**.
   - Manually pick the desired release (e.g., `Catálogo BeTor`, `WEBDL-1080p`, `+1500`, `DUAL`) by clicking the download icon on the right.
4. When the download finishes in qBittorrent, Radarr/Sonarr automatically create the **hardlink** in `/media/movies/` or `/media/series/`, keeping the seed active in `/media/torrents/` using **1x** the disk space.

---

## 3. Active Prioritization Rules

- **Primary Indexer:** `Catálogo BeTor` configured with **Priority `1`** in Prowlarr, Radarr, and Sonarr (TPB `25`, YTS/1337x/EZTV `50`).
- **Custom Format (`Dual Audio PT-BR`):** score **`+1500`** across all Radarr and Sonarr quality profiles for releases containing `DUAL`, `DUBLADO`, `PT-BR`, `BRAZILIAN`, `PORTUGUESE`, or `NACIONAL`.
- **Protection against huge files:** `Remux-1080p` disabled in Radarr's `HD-1080p` profile.

---

## 4. If You Download Something Manually

If you download a torrent outside Radarr/Sonarr (or directly via Prowlarr):
- To organize it in Jellyfin without duplicating space, use the utility documented in [deduplicacao_hardlinks_disk1.md](deduplicacao_hardlinks_disk1.md):
  ```bash
  ./scripts/utils/homelab_hardlinks.sh link "<source_in_torrents>" "<dest_in_movies_or_series>"
  ```
