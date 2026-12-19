🌐 **Language / Idioma:** **English** | [Português (PT-BR)](01_tabela_geral_portas_e_roteiro.pt-BR.md)

# 📊 General Table of Services, Ports, and Credentials

# Post-Installation Guide, Ports, Credentials, and Configuration Roadmap

Congratulations! If you have made it this far, your entire **umbrelOS** ecosystem on the **Blackview MP100 Pro** has been successfully deployed: the 3 HDDs mounted natively and directly (**3 TB usable: disk1, disk2, disk3**), daily smart backup to the Pop!_OS desktop, the **Samba** server, the media and download stack (**Arr Stack + qBittorrent**), and the management and reverse proxy infrastructure (**Dockge, NPM, Uptime Kuma, IT-Tools, Syncthing**).

This guide gathers all ports, credentials, and **the recommended logical order** to configure each application without rework.

---

## 1. General Table of Services and Ports

| Service | URL / Port | Initial User | Initial Password | What to do on first access |
| :--- | :--- | :--- | :--- | :--- |
| **umbrelOS Dashboard** | `http://umbrel.local` | Set during setup | Set during setup | Install Jellyfin, Immich, Nextcloud, AdGuard |
| **Tailscale Web** | `http://umbrel.local:8240` | Your Tailscale account | Your Tailscale account | Authenticate the mini PC on your personal Mesh network |
| **Nginx Proxy Manager (NPM)** | `http://umbrel.local:81` | `admin@example.com` | `changeme` | The system forces email and password change on 1st login |
| **Dockge** | `http://umbrel.local:5001` | *(Created on screen)* | *(Created on screen)* | Create admin user to manage the stacks |
| **Dozzle (Real-Time Logs)** | `http://umbrel.local:8888` | *No authentication* | *No authentication* | Monitor logs/consoles of ALL 36+ containers |
| **qBittorrent Web UI** | `http://umbrel.local:8085` | `admin` | Printed in log | See command in Step 3 to retrieve/change password |
| **Uptime Kuma** | `http://umbrel.local:3001` | *(Created on screen)* | *(Created on screen)* | Create admin account to monitor containers |
| **IT-Tools** | `http://umbrel.local:8080` | *No authentication* | *No authentication* | Developer utilities (JSON, hash, etc.) |
| **Syncthing Web UI** | `http://umbrel.local:8384` | *No initial password* | *No initial password* | Set user/password in Actions ➡️ Settings |
| **Jellyseerr** | `http://umbrel.local:5055` | *(Created on screen)* | *(Created on screen)* | Connect to Umbrel's native Jellyfin |
| **Radarr (Movies)** | `http://umbrel.local:7878` | *No initial password* | *No initial password* | Set password in Settings ➡️ General |
| **Sonarr (Series)** | `http://umbrel.local:8989` | *No initial password* | *No initial password* | Set password in Settings ➡️ General |
| **Prowlarr (Indexers)** | `http://umbrel.local:9696` | *No initial password* | *No initial password* | Connect indexers and sync with Radarr/Sonarr |
| **Jackett** | `http://umbrel.local:9117` | *No password* | *No password* | Copy API Key if using specific indexers |
| **Bazarr (Subtitles)** | `http://umbrel.local:6767` | *No initial password* | *No initial password* | Connect with Radarr/Sonarr and OpenSubtitles |
| **FlareSolverr** | `http://umbrel.local:8191` | *No interface* | *Proxy Service* | Used internally by Prowlarr for Cloudflare bypass |
| **BeTor (National API)** | `http://umbrel.local:8005` | *No interface* | *National Searcher* | On-demand stack in Dockge for Comando Torrents and Bludv |
| **Home Assistant** | `http://home.pk.local` (`:8123`) | Created in onboarding | Created in onboarding | Home automation, Xiaomi, ICSee, Rojeco, and Alexa |

---

## 2. 🗺️ Step-by-Step Configuration Roadmap (Recommended Order)

Configuring services in the order below avoids redoing work, as the Arr Stack and multimedia applications depend on one another:

```
[1. Foundation & Network] ──> [2. Dockge & Passwords] ──> [3. Download & Indexers] ──> [4. Media Automation] ──> [5. Streaming & Cloud]
 (Tailscale, AdGuard,          (Change passwords and        (qBittorrent + Prowlarr)     (Radarr, Sonarr,         (Jellyfin, Jellyseerr,
      NPM, and Samba)              create admins)                                             Bazarr)               Immich, Nextcloud)
```

---
