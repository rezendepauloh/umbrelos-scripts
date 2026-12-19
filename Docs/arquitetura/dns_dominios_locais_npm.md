🌐 **Language / Idioma:** **English** | [Português (PT-BR)](dns_dominios_locais_npm.pt-BR.md)

# 🌐 Friendly Local Domains Guide with Nginx Proxy Manager and Local DNS

This guide shows how to eliminate port numbers (e.g., `:8085`, `:8989`, `:9696`) and access all Homelab services using friendly names from any computer, phone, or Smart TV at home (e.g., `jellyfin.pk.local`, `nuvem.pk.local`, `torrent.pk.local`).

---

## 🏗️ How the Magic Works

```text
[Your Pop!_OS / Phone / Smart TV]
               │
               ▼  Types: "jellyfin.pk.local"
[AdGuard Home (Local DNS & Blocker on Mini PC)]
               │
               ▼  Resolves: "jellyfin.pk.local -> 192.168.0.74" (Mini PC IP)
[Nginx Proxy Manager (Port 8088 / 80)]
               │
               ▼  Reads the domain and dispatches straight to the internal container!
[Docker Container for Jellyfin / Arr / Nextcloud / Immich]
```

---

## 📋 Canonical Table of Suggested Friendly Domains (`*.pk.local`)

| Suggested Domain | Service | Target Host in NPM | Internal Port |
| :--- | :--- | :--- | :---: |
| **`jellyfin.pk.local`** | Movies/TV Shows Server | `172.17.0.1` *(host)* | `8096` |
| **`pedidos.pk.local`** | Jellyseerr (Media Requests) | `jellyseerr` | `5055` |
| **`torrent.pk.local`** | qBittorrent Web UI | `qbittorrent` | `8085` |
| **`filmes.pk.local`** | Radarr | `radarr` | `7878` |
| **`series.pk.local`** | Sonarr | `sonarr` | `8989` |
| **`legendas.pk.local`** | Bazarr | `bazarr` | `6767` |
| **`trackers.pk.local`** | Prowlarr | `prowlarr` | `9696` |
| **`jackett.pk.local`** | Jackett | `jackett` | `9117` |
| **`nuvem.pk.local`** | Nextcloud | `172.17.0.1` *(host)* | *(Umbrel Port)* |
| **`fotos.pk.local`** | Immich | `172.17.0.1` *(host)* | `2283` |
| **`syncthing.pk.local`** | Syncthing | `syncthing` | `8384` |
| **`dockge.pk.local`** | Dockge (Docker Manager) | `dockge` | `5001` |
| **`status.pk.local`** | Uptime Kuma (Monitoring) | `uptime-kuma` | `3001` |
| **`tools.pk.local`** | IT-Tools | `it-tools` | `80` |
| **`proxy.pk.local`** | Nginx Proxy Manager Admin | `nginx-proxy-manager` | `81` |

---

## 🛠️ Step-by-Step Setup

### Step 1: First Access to Nginx Proxy Manager (NPM)
1. In your browser, go to:
   ```text
   http://umbrel.local:81
   ```
2. Default NPM factory credentials:
   - **Email**: `admin@example.com`
   - **Password**: `changeme`
3. The system will prompt you to set your name, a new email, and a new secure password.

---

### Step 2: Add a Proxy Host (Example: Jellyseerr)
1. In the NPM top menu, click **Proxy Hosts** > **Add Proxy Host**.
2. Fill in the fields:
   - **Domain Names**: `pedidos.pk.local` (press Enter after typing).
   - **Scheme**: `http`
   - **Forward Hostname / IP**: `jellyseerr` *(since they are on the same `homelab_network`, you can use the container name! For an Umbrel app like Jellyfin, use the host IP `172.17.0.1`)*.
   - **Forward Port**: `5055`
   - Check:
     - ☑️ **Block Common Exploits**
     - ☑️ **Websockets Support** (essential for Uptime Kuma, Jellyfin, and Dockge).
3. Click **Save**.

---

### Step 3: Make the Entire Home Network Aware of the Domains (Via AdGuard Home)

So Kamila's phone, Smart TVs, and computers resolve `*.pk.local` automatically:

#### In AdGuard Home (Recommended):
1. Install **AdGuard Home** from the umbrelOS App Store.
2. Open AdGuard Home and go to: **Filters** > **DNS Rewrites**.
3. Click **Add DNS rewrite**:
   - **Domain**: `*.pk.local` *(the wildcard captures all subdomains!)*
   - **IP Address**: `192.168.0.8` *(fixed IP of your Blackview Mini PC)*.
4. Save the change.

Done! Now any request to `anything.pk.local` from any device in your home will automatically be routed to the mini PC.

*(Tip: If AdGuard is ever disabled, you can add entries to `/etc/hosts` on computers as a fallback)*:
```text
192.168.0.8  jellyfin.pk.local pedidos.pk.local nuvem.pk.local torrent.pk.local status.pk.local
```
Save and you're done! Type `pedidos.pk.local:8088` in the browser and it will open right away!
