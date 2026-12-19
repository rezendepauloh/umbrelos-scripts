🌐 **Language / Idioma:** **English** | [Português (PT-BR)](zrok_acesso_remoto.pt-BR.md)

# External Remote Access with zrok v2 (Zero-Trust & Zero Cost)

This document describes the implementation, architecture, and maintenance of the secure public tunnel using **zrok v2**, enabling access to internal homelab services (such as **Karteman**) from any external or corporate network with strict firewall restrictions (such as the MPMS Fortinet firewall), at **zero cost** and with a **fixed public HTTPS URL**.

---

## 1. Why zrok v2?

- **True Zero Cost (R\$ 0.00):** No need to purchase or renew a custom domain (`.com.br`, `.xyz`, etc.).
- **Fixed, Reserved URL:** zrok v2 lets you reserve an exclusive name (e.g., `https://karteman-paulo.shares.zrok.io`) that neither expires nor changes randomly after reboots.
- **Corporate Firewall Bypass:** Because the outbound connection is initiated from inside the homelab over standard TLS/HTTPS (Port 443), it bypasses port blocks and UDP/WireGuard (Tailscale) blocks.
- **Internationally Valid SSL Certificate:** HTTPS traffic is publicly signed by the `*.shares.zrok.io` certificate authority, opening seamlessly in any browser without needing to install additional certificates.

---

## 2. Topology and Architecture in the Homelab

```mermaid
flowchart LR
    subgraph WAN [Internet / External Network]
        Client["External Device\n(MPMS / 5G / Mobile)"]
    end

    subgraph ZrokCloud [zrok.io Global Edge]
        ZrokEdge["karteman-paulo.shares.zrok.io\n(Official Public HTTPS)"]
    end

    subgraph MiniPC [umbrelOS Mini PC - 192.168.0.8]
        ZrokClient["Docker Container: zrok-karteman\n(openziti/zrok2:latest)"]
        KartemanApp["Docker Container: karteman-app\n(Network: homelab_network:8081)"]
    end

    Client -->|HTTPS 443| ZrokEdge
    ZrokClient -.->|Secure Outbound Tunnel| ZrokEdge
    ZrokClient -->|Internal HTTP 8081| KartemanApp
```

---

## 3. Configuration and Persistence on umbrelOS

umbrelOS has an immutable root filesystem via Rugix. For this reason, all zrok authentication and identity data are stored on the persistent partition:

- **Persistent Identity Directory:** `/data/zrok/.zrok2`
- **Mounted Volume in Container:** `/data/zrok/.zrok2 -> /home/ziggy/.zrok2`
- **Environment Variables:** Centralized in `config.env` (and `/data/config.env`):
  ```bash
  ZROK_ENABLE_TOKEN="<your_token_here>"
  ZROK_UNIQUE_NAME="karteman-paulo"
  ```

---

## 4. Docker Compose Declaration, Fail-Closed Hardening, and Anti Rate Limit (HTTP 429)

The 5 public application tunnels are organized in the `compose/tunnels/docker-compose.yml` stack, connecting directly to the `homelab_network` bridge.

> [!IMPORTANT]
> **Security Hardening:**
> - **umbrelOS Admin Dashboard Closed:** The `zrok-umbrel` tunnel was permanently disabled so the operating system's master dashboard is never exposed on the public internet (external administrative access is only via Tailscale VPN).
> - **Fail-Closed Authentication:** Tunnels with Basic Auth (`zrok-diarios` and `zrok-investimentos`) strictly validate the presence of `SYSTEM_PASSWORD` and `KAMILA_PASSWORD` before starting; if either variable is empty, the container aborts with an error (`exit 1`) instead of bringing up an unprotected tunnel.

### Resilience Against Power Outages, Reboots, and Rate Limits:
The public zrok API (`api-v2.zrok.io`) enforces a strict rate limit when multiple tunnels from the same environment attempt to connect simultaneously. To ensure **100% autonomy and resilience** during server reboots or container updates:
1. **Staggered Startup:** Each container executes an incremental `sleep` (`0s`, `20s`, `40s`, `60s`, `80s`) in its entrypoint before invoking `zrok2 share`.
2. **Controlled Backoff (`restart: on-failure:5`):** Replaced the infinite loop of `restart: unless-stopped`, preventing temporary internal network glitches from locking the environment into HTTP 429 blocklists.

```yaml
services:
  # 1. Karteman Clinic Platform (immediate)
  zrok-karteman:
    image: openziti/zrok2:latest
    container_name: zrok-karteman
    restart: on-failure:5
    user: "1000:1000"
    entrypoint: ["/bin/sh", "-c"]
    command:
      - |
        echo "zrok-karteman iniciando...";
        exec zrok2 share public http://karteman-app:8081 -n public:karteman-paulo --headless
    volumes:
      - /data/zrok/.zrok2:/home/ziggy/.zrok2

  # 2. Official Gazettes Checker Bot (waits 20s)
  zrok-diarios:
    image: openziti/zrok2:latest
    container_name: zrok-diarios
    restart: on-failure:5
    user: "1000:1000"
    environment:
      - SAMBA_USER_1=${SAMBA_USER_1:-paulo}
      - SAMBA_USER_2=${SAMBA_USER_2:-kamila}
      - SYSTEM_PASSWORD=${SYSTEM_PASSWORD:?ERRO DE SEGURANCA: SYSTEM_PASSWORD obrigatoria}
      - KAMILA_PASSWORD=${KAMILA_PASSWORD:?ERRO DE SEGURANCA: KAMILA_PASSWORD obrigatoria}
    entrypoint: ["/bin/sh", "-c"]
    command:
      - |
        if [ -z "$$SYSTEM_PASSWORD" ] || [ -z "$$KAMILA_PASSWORD" ]; then
          echo "[ERRO CRÍTICO DE SEGURANÇA] Credenciais Basic Auth vazias. Abortando (Fail-Closed)." >&2
          exit 1
        fi
        sleep 20;
        echo "zrok-diarios iniciando...";
        exec zrok2 share public http://verifica-diarios-app:8093 -n public:diarios-paulo --basic-auth "$${SAMBA_USER_1}:$${SYSTEM_PASSWORD}" --basic-auth "$${SAMBA_USER_2}:$${KAMILA_PASSWORD}" --headless
    volumes:
      - /data/zrok/.zrok2:/home/ziggy/.zrok2

  # 3. Personal Investments App (waits 40s)
  zrok-investimentos:
    image: openziti/zrok2:latest
    container_name: zrok-investimentos
    restart: on-failure:5
    user: "1000:1000"
    environment:
      - SAMBA_USER_1=${SAMBA_USER_1:-paulo}
      - SAMBA_USER_2=${SAMBA_USER_2:-kamila}
      - SYSTEM_PASSWORD=${SYSTEM_PASSWORD:?ERRO DE SEGURANCA: SYSTEM_PASSWORD obrigatoria}
      - KAMILA_PASSWORD=${KAMILA_PASSWORD:?ERRO DE SEGURANCA: KAMILA_PASSWORD obrigatoria}
    entrypoint: ["/bin/sh", "-c"]
    command:
      - |
        if [ -z "$$SYSTEM_PASSWORD" ] || [ -z "$$KAMILA_PASSWORD" ]; then
          echo "[ERRO CRÍTICO DE SEGURANÇA] Credenciais Basic Auth vazias. Abortando (Fail-Closed)." >&2
          exit 1
        fi
        sleep 40;
        echo "zrok-investimentos iniciando...";
        exec zrok2 share public http://paulo-investimentos-app:8094 -n public:investimentos-paulo --basic-auth "$${SAMBA_USER_1}:$${SYSTEM_PASSWORD}" --basic-auth "$${SAMBA_USER_2}:$${KAMILA_PASSWORD}" --headless
    volumes:
      - /data/zrok/.zrok2:/home/ziggy/.zrok2

  # 4. Nextcloud (waits 60s)
  zrok-cloud:
    image: openziti/zrok2:latest
    container_name: zrok-cloud
    restart: on-failure:5
    user: "1000:1000"
    entrypoint: ["/bin/sh", "-c"]
    command:
      - |
        sleep 60;
        echo "zrok-cloud iniciando...";
        exec zrok2 share public http://172.18.0.1:8081 -n public:cloud-paulo --headless
    volumes:
      - /data/zrok/.zrok2:/home/ziggy/.zrok2

  # 5. Jellyfin (waits 80s)
  zrok-jellyfin:
    image: openziti/zrok2:latest
    container_name: zrok-jellyfin
    restart: on-failure:5
    user: "1000:1000"
    entrypoint: ["/bin/sh", "-c"]
    command:
      - |
        sleep 80;
        echo "zrok-jellyfin iniciando...";
        exec zrok2 share public http://172.18.0.1:8096 -n public:jellyfin-paulo --headless
    volumes:
      - /data/zrok/.zrok2:/home/ziggy/.zrok2
```

The `homelab-daemon.sh` script ensures that the `compose/tunnels` stack starts automatically on any system reboot. The utility script `scripts/utils/start_zrok_tunnels.sh` is also available for manual staggered startups.

---

## 5. Active Access URLs

| Service | External Public URL (zrok) | Internal Target | Authentication / Protection |
| :--- | :--- | :--- | :--- |
| 🩺 **Karteman Clinic** | [https://karteman-paulo.shares.zrok.io](https://karteman-paulo.shares.zrok.io) | `http://karteman-app:8081` | Karteman Application Login |
| 🍿 **Jellyfin (Streaming/TV)** | [https://jellyfin-paulo.shares.zrok.io](https://jellyfin-paulo.shares.zrok.io) | `http://172.18.0.1:8096` | Official Jellyfin Login |
| 📰 **Verifica Diários** | [https://diarios-paulo.shares.zrok.io](https://diarios-paulo.shares.zrok.io) | `http://verifica-diarios-app:8093` | 🔒 Fail-Closed Basic Auth (`paulo` / `kamila`) |
| 💰 **Investimentos** | [https://investimentos-paulo.shares.zrok.io](https://investimentos-paulo.shares.zrok.io) | `http://paulo-investimentos-app:8094` | 🔒 Fail-Closed Basic Auth (`paulo` / `kamila`) |
| ☁️ **Nextcloud** | [https://cloud-paulo.shares.zrok.io](https://cloud-paulo.shares.zrok.io) | `http://172.18.0.1:8081` | Nextcloud Login |
| 🛡️ **umbrelOS Dashboard** | *Disabled for Security (`404`)* | `192.168.0.8:80` | External access restricted to Tailscale VPN |
