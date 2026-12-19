🌐 **Language / Idioma:** **English** | [Português (PT-BR)](cloudflare_tunnels_acesso_remoto.pt-BR.md)

# Guide: Cloudflare Tunnels for Remote Access (Homelab umbrelOS)

This document covers using **Cloudflare Tunnels (Zero Trust)** to securely publish homelab services, bypassing restrictive corporate firewalls (such as the MPMS Fortinet firewall) without opening ports on the home router (CGNAT/NAT) and at zero cost.

---

## 1. Why Cloudflare Tunnel?

- **Zero Port-Forwarding:** The tunnel establishes outbound-only connections to Cloudflare's global network over TCP port `443`.
- **Corporate Firewall Bypass:** Because traffic uses public Cloudflare certificates and standard HTTPS on port 443, firewalls that block VPNs (such as FortiGate blocking WireGuard/Tailscale) treat the traffic as ordinary web browsing.
- **Cost:** 100% free on the Cloudflare Zero Trust Free plan.

---

## 2. Mode 1: Quick Tunnel (TryCloudflare) — Quick Tests Without a Domain

Ideal for quick tests or temporary sharing without needing to register a domain:

```bash
docker run -d \
  --name cloudflare-quick-tunnel \
  --network homelab_network \
  --restart no \
  cloudflare/cloudflared:latest tunnel --url http://karteman-app:8081
```

To find the generated URL:
```bash
docker logs cloudflare-quick-tunnel 2>&1 | grep -o 'https://.*trycloudflare.com'
```

*Note: A new random URL is generated each time the container restarts.*

---

## 3. Mode 2: Persistent Cloudflare Tunnel (with a Fixed Domain)

To have fixed, permanent URLs (e.g., `karteman.yourdomain.com`, `jellyfin.yourdomain.com`):

### Step by Step:
1. **Create a free Cloudflare account:**
   - Go to [dash.cloudflare.com](https://dash.cloudflare.com/) and register a domain (e.g., `.com.br`, `.com`, or a delegated subdomain).
2. **Create the Tunnel in the Zero Trust dashboard:**
   - Go to **Zero Trust** ➡️ **Networks** ➡️ **Tunnels**.
   - Click **Create a Tunnel** ➡️ Select **Cloudflared**.
   - Give the tunnel a name (e.g., `homelab-umbrel`).
   - Copy the tunnel token displayed on screen (e.g., `eyJh...`).
3. **Add the container to Docker Compose:**
   In `compose/management/docker-compose.yml`:
   ```yaml
     cloudflared:
       image: cloudflare/cloudflared:latest
       container_name: cloudflared
       restart: always
       command: tunnel --no-autoupdate run --token ${CLOUDFLARE_TUNNEL_TOKEN}
       networks:
         - homelab_network
   ```
4. **Register Public Routes (Public Hostnames):**
   In the Cloudflare dashboard:
   - Subdomain: `karteman` | Domain: `yourdomain.com` ➡️ Service URL: `http://karteman-app:8081`
   - Subdomain: `investimentos` | Domain: `yourdomain.com` ➡️ Service URL: `http://paulo-investimentos-app:8094`
   - Subdomain: `jellyfin` | Domain: `yourdomain.com` ➡️ Service URL: `http://192.168.0.8:8096`

---

## 4. Extra Authentication Layer (Cloudflare Access)

To protect your public services without exposing the login screen directly to the internet:
1. In the Zero Trust dashboard, go to **Access** ➡️ **Applications**.
2. Add your URL (`karteman.yourdomain.com`).
3. Create a policy allowing only your personal email via an OTP (One-Time PIN) code.
4. When accessing from work, enter your email, receive a 6-digit code, and browse securely.
