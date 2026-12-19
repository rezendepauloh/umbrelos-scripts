🌐 **Language / Idioma:** **English** | [Português (PT-BR)](deduplicacao_hardlinks_disk1.pt-BR.md)

# 🔗 Deduplication and Hardlinks on `disk1` (`homelab_hardlinks.sh`)

Operational guide for keeping active seeding in **qBittorrent** and an organized library in **Jellyfin / Radarr / Sonarr** while occupying **only 1x the disk space** on `/home/umbrel/umbrel/external/disk1/media`.

---

## 1. How It Works in the `arr-stack` Architecture

- All containers in the stack (`qbittorrent`, `radarr`, `sonarr`, and `bazarr`) mount the same root point:
  - Host: `/home/umbrel/umbrel/external/disk1/media`
  - Container: `/media`
- Unified subfolders inside `/media`:
  - `/media/torrents` (qBittorrent downloads and seeds)
  - `/media/movies` (Radarr Root Folder)
  - `/media/series` (Sonarr Root Folder)
- Because everything is under the same `/media` bind mount on the same `ext4` filesystem, new automatic imports from **Radarr** and **Sonarr** natively create **hardlinks** instead of physically copying files.
- For compatibility with older seeds started before the unification, `qbittorrent` also keeps `/downloads` mapped and Radarr/Sonarr have a *Remote Path Mapping* from `/downloads/` → `/media/torrents/`.

> [!NOTE]
> A **hardlink** makes two different paths point to the same set of data (the same inode on `ext4`). You can rename or move the file inside `movies/` or `series/` to match Jellyfin's naming convention without breaking the seed in `torrents/`, and deleting one side does not delete the other.

---

## 2. Utility `scripts/utils/homelab_hardlinks.sh`

It can be run both from **Pop!_OS** (it automatically connects to the Mini PC via SSH) and directly on the **Mini PC** (`/home/umbrel/umbrelos-scripts/scripts/utils/homelab_hardlinks.sh`).

### A. Check current status (read-only, instant)
```bash
./scripts/utils/homelab_hardlinks.sh status
```
Lists how many files `>= 10 MiB` in `torrents/`, `movies/`, and `series/` are already hardlinked and how many are candidates for deduplication.

### B. Simulate and apply deduplication to existing copies
1. **Fast simulation (`--dry-run --fast`):** validates by exact size + SHA-256 of 3 blocks of 1 MiB (start, middle, and end) — takes a few seconds:
```bash
./scripts/utils/homelab_hardlinks.sh dedup --dry-run --fast
```
2. **Apply in fast mode (`--apply --fast`):** replaces duplicate copies in `movies/` and `series/` with hardlinks pointing to the inode in `torrents/`:
```bash
./scripts/utils/homelab_hardlinks.sh dedup --apply --fast
```
3. **Full byte-by-byte verification (optional, slower on USB HDD):** omit the `--fast` flag to compute the full SHA-256 of each candidate file before replacing:
```bash
./scripts/utils/homelab_hardlinks.sh dedup --apply
```

> [!TIP]
> The script automatically ignores incomplete downloads (`.!qB` and the `incomplete/` folder), files smaller than `10 MiB` (configurable via `--min-mb`), and files that already share the same inode (`nlink > 1`).

### C. Organize future manual downloads without duplicating space
When you download a torrent manually in qBittorrent (in `/home/umbrel/umbrel/external/disk1/media/torrents/`) and want to place it in Jellyfin with an organized name:

- **For a single file (e.g., `.mkv` movie):**
```bash
./scripts/utils/homelab_hardlinks.sh link \
  "/home/umbrel/umbrel/external/disk1/media/torrents/Filme.2026.1080p.DUAL.mkv" \
  "/home/umbrel/umbrel/external/disk1/media/movies/Filme [2026] [1080p] [DUAL]/Filme [2026] [1080p] [DUAL].mkv"
```
- **For an entire folder (e.g., TV show season):**
```bash
./scripts/utils/homelab_hardlinks.sh link \
  "/home/umbrel/umbrel/external/disk1/media/torrents/Minha.Serie.S01.1080p" \
  "/home/umbrel/umbrel/external/disk1/media/series/Minha Serie/Season 01"
```
  After creating the hardlink, you can freely rename the files inside `Season 01` to match Jellyfin's convention without affecting the seed in qBittorrent.
