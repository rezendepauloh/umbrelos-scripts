🌐 **Language / Idioma:** **English** | [Português (PT-BR)](README.pt-BR.md)

# 📑 Complete Catalog of Services, Ports, and Configuration Roadmap

> This directory modularly documents all ports, credentials, network parameters, and end-to-end configuration roadmaps for each layer of the umbrelOS Homelab on the Blackview MP100 Pro.

---

## 🗺️ Modular Configuration Index

| Module / Stage | File | What It Documents |
| :--- | :--- | :--- |
| **01. General Table** | [`01_tabela_geral_portas_e_roteiro.md`](01_tabela_geral_portas_e_roteiro.md) | Unified catalog of all 20+ services, ports, initial credentials, and flowchart. |
| **02. Foundation & Network** | [`02_etapa1_fundacao_rede_samba.md`](02_etapa1_fundacao_rede_samba.md) | Tailscale setup, AdGuard Home (`*.pk.local`), NPM port 80 redirection, and Samba. |
| **03. Dockge & Stacks** | [`03_etapa2_dockge_e_gerenciamento.md`](03_etapa2_dockge_e_gerenciamento.md) | First access to Dockge (`:5001`), admin creation, and centralized stack management. |
| **04. Download & Indexers**| [`04_etapa3_qbittorrent_prowlarr.md`](04_etapa3_qbittorrent_prowlarr.md) | qBittorrent (`:8085`) password recovery, CSRF bypass, Prowlarr (`:9696`) and BeTor setup. |
| **05. Content Management**| [`05_etapa4_radarr_sonarr_bazarr.md`](05_etapa4_radarr_sonarr_bazarr.md) | Connecting Radarr (`:7878`), Sonarr (`:8989`), Bazarr (`:6767`), Dual Audio rules, and full cleanup. |
| **06. Media & Cloud** | [`06_etapa5_streaming_e_nuvem.md`](06_etapa5_streaming_e_nuvem.md) | Jellyfin with QuickSync (`:8096`), Jellyseerr (`:5055`), Nextcloud (`:8081`), and Immich Photos (`:2283`). |
| **07. Smart Home** | [`07_etapa5_home_assistant.md`](07_etapa5_home_assistant.md) | Home Assistant (`:8123`): HACS, Xiaomi robot vacuum, ICSee PTZ WebRTC cameras, Tuya, Alexa, and Samsung TVs. |
| **08. Domains & Power**| [`08_dominios_npm_rotinas_e_energia.md`](08_dominios_npm_rotinas_e_energia.md) | Complete table of `*.pk.local` domains with SSL, background cronjobs, and 24/7 BIOS/Power settings. |

---

### 💡 Recommended Reading and Deployment Roadmap
To set up an environment from scratch or validate new services, follow the sequential order of the documents numbered `01` through `08`.
