🌐 **Language / Idioma:** **English** | [Português (PT-BR)](README.pt-BR.md)

# 📚 Technical Documentation — umbrelOS Homelab

> Welcome to the documentation and engineering hub for the **umbrelOS Homelab** running on the **Blackview MP100 Pro** (Intel Core i5-12450H, 16GB DDR4 RAM, 1TB NVMe, 3TB external HDDs).

This folder organizes all operational manuals, architectural decisions, context reports, automated tests, and system pending items in a clear, modular, and traceable way.

---

## 🗂️ Structure and Navigation Map

```text
Docs/
├── README.md                                 # This unified central index (EN)
│
├── 📖 guias/                                 # Practical operation, maintenance, and setup manuals
│   ├── catalogo_servicos_e_portas/           # Modular catalog of ports, apps, and credentials
│   │   ├── README.md                         # Service catalog index
│   │   ├── 01_tabela_geral_portas_e_roteiro.md
│   │   ├── 02_etapa1_fundacao_rede_samba.md
│   │   ├── 03_etapa2_dockge_e_gerenciamento.md
│   │   ├── 04_etapa3_qbittorrent_prowlarr.md
│   │   ├── 05_etapa4_radarr_sonarr_bazarr.md
│   │   ├── 06_etapa5_streaming_e_nuvem.md
│   │   ├── 07_etapa5_home_assistant.md
│   │   └── 08_dominios_npm_rotinas_e_energia.md
│   ├── guia_autonomia_e_manutencao_remota.md # 1-command scripts (Dashboard, Cleanup, Rollback)
│   ├── atualizacao_containers_docker.md      # Safe updates for custom stacks and store apps
│   ├── backups_retencao_e_sincronizacao.md   # Backups on disk3, retention (7), and lightweight Pop!_OS sync
│   ├── betor_sincronizacao.md                # BeTor synchronization and systemd timer
│   ├── deduplicacao_hardlinks_disk1.md       # Deduplication and hardlinks in /media on disk1
│   ├── dns_local_e_dominios_pk_local.md      # Local DNS verification and *.pk.local domains
│   ├── fluxo_pedidos_jellyseerr_arr_betor.md # Full Jellyseerr -> Arr-Stack -> BeTor -> Jellyfin flow
│   ├── guia_nextcloud_volumes_externos.md    # Restoring Nextcloud external volumes after updates
│   ├── persistencia_volumes_loja_umbrel.md   # Automatic persistence (--fix-mounts) for Umbrel store volumes
│   ├── recuperacao_hds_e_samba.md            # Post-outage diagnostics and UUID remounting
│   ├── reparo-discos-ext4.md                 # ext4 diagnostics and repair (fsck.ext4) on external disks
│   ├── reparo-zrok.md                        # Automatic diagnostics and repair for zrok v2 public tunnels
│   ├── restauracao_tailscale_serve.md        # Restoring Tailscale Serve HTTPS routes
│   ├── recuperacao_containers_docker.md      # Docker container recovery (restarting/exited/PID loops)
│   ├── restauracao_nginx_proxy_manager.md    # Restoring Nginx Proxy Manager Proxy Hosts
│   ├── restauracao_samba.md                  # Restoring smb.conf and Samba immutable lock
│   ├── restauracao_certificados_ssl.md       # Restoring local CA and wildcard SSL certificates
│   ├── restauracao_iptv_jellyfin.md          # Restoring M3U IPTV list in Jellyfin
│   ├── pos_instalacao_portas_e_testes.md     # Transition index and ports summary
│   ├── acesso_mobile_android_samsung.md      # Access via Samsung / Android smartphones
│   ├── iptv_e_guia_epg_jellyfin.md           # XMLTV guide and curated IPTV for Jellyfin
│   ├── backup_rapido_ntfs_e_formatacao.md    # Initial migration and ext4 partitioning
│   └── deploy_projetos_dev_coolify_npm.md    # Orchestration and deployment of dev stacks
│
├── 🏛️ arquitetura/                           # Core decisions and engineering topology
│   ├── blindagem_falhas_energia.md           # Strategy against corruption and dirty shutdowns
│   ├── formatacao_hds_mergerfs_snapraid.md   # Reasons for 100% native architecture without virtual layers
│   ├── dns_dominios_locais_npm.md            # AdGuard Home + Nginx Proxy Manager (*.pk.local)
│   ├── zrok_acesso_remoto.md                 # Public Zero-Trust tunnels via zrok v2
│   ├── cloudflare_tunnels_acesso_remoto.md   # Alternative Cloudflare tunnels
│   └── instalacao_certificado_ssl_homelab.md # Local Certificate Authority (CA) and HTTPS
│
├── 🧪 testes/                                # Validation and automated testing
│   └── suite_de_testes_e_integridade.md      # Test suite manual (Python + Bash / Unit + Integration)
│
├── 🚨 issues/                                # Pending items and improvements log
│   └── issues_e_pendencias.md                # Homologation roadmap (BeTor, TVs, Issue 9 .env)
│
└── 📋 relatorios/                            # History and context records
    └── nova_conversa_contexto.md             # Project timeline and accumulated decisions
```

---

## 🚀 Most Used Quick Links

### 1. Daily Routines and Maintenance
- **How backup (disk3 + Pop!_OS) and 7-snapshot retention work:** [Backups, Retention, and Synchronization](guias/backups_retencao_e_sincronizacao.md)
- **How to monitor Mini PC health:** [Autonomy and Remote Maintenance Guide](guias/guia_autonomia_e_manutencao_remota.md)
- **What to do if an HDD disappears or the USB cable disconnects:** [HDD and Samba Recovery](guias/recuperacao_hds_e_samba.md)
- **How to diagnose and repair ext4 / I/O errors (`fsck.ext4`) on disks:** [External Disk Diagnostics and Repair](guias/reparo-discos-ext4.md)
- **How to diagnose and repair stuck/orphaned zrok v2 tunnels:** [Public Tunnels Diagnostics and Repair (`zrok v2`)](guias/reparo-zrok.md)
- **How to restore Tailscale Serve (`config/tailscale`):** [Tailscale Serve Restoration](guias/restauracao_tailscale_serve.md)
- **How to recover restarting/exited Docker containers:** [Docker Container Recovery](guias/recuperacao_containers_docker.md)
- **How to restore Nginx Proxy Manager (`config/npm`):** [Nginx Proxy Manager Restoration](guias/restauracao_nginx_proxy_manager.md)
- **How to restore Samba (`config/samba`):** [Samba Restoration](guias/restauracao_samba.md)
- **How to restore SSL Certificates (`config/ssl`):** [SSL Certificates Restoration](guias/restauracao_certificados_ssl.md)
- **How to restore the IPTV List (`config/iptv`):** [IPTV List Restoration](guias/restauracao_iptv_jellyfin.md)
- **How to run integrity tests:** [Test and Integrity Suite](testes/suite_de_testes_e_integridade.md)

### 2. Application Settings and Ports
- **Ports and Credentials Table:** [Catalog 01 - Ports and Services](guias/catalogo_servicos_e_portas/01_tabela_geral_portas_e_roteiro.md)
- **Home Assistant (Cameras, Xiaomi, Alexa, TVs):** [Catalog 07 - Home Assistant](guias/catalogo_servicos_e_portas/07_etapa5_home_assistant.md)
- **Streaming and Cloud (Jellyfin, Immich, Nextcloud):** [Catalog 06 - Streaming and Cloud](guias/catalogo_servicos_e_portas/06_etapa5_streaming_e_nuvem.md)
- **Secure Remote Access Away from Home:** [zrok v2 Tunnel Architecture](arquitetura/zrok_acesso_remoto.md)

---

## 🛡️ Canonical Repository Principles
Before any intervention on the server, consult the central guidelines in:
👉 **[`AGENTS.md`](../AGENTS.md)** (Topology, passwords, static IP `192.168.0.8`, `sudo` rules, and Rugix OS).
