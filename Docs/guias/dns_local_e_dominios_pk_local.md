🌐 **Language / Idioma:** **English** | [Português (PT-BR)](dns_local_e_dominios_pk_local.pt-BR.md)

# Local DNS and `*.pk.local` Domains Guide

This guide explains how local name resolution (`*.pk.local`) works in the homelab, why new devices (such as Windows PCs or phones) need manual adjustment, and how to diagnose/fix issues using the automated script.

---

## 1. How the Architecture Works

1. **AdGuard Home (`192.168.0.8:53` / dashboard `:8095`):**
   - Acts as the local DNS server.
   - Has a *wildcard* rule resolving `*.pk.local` → `192.168.0.8`.
2. **Nginx Proxy Manager (`192.168.0.8:81` / HTTP `:8088` / HTTPS `:8443`):**
   - Receives requests for `*.pk.local` domains and forwards them internally to each service (Immich, Jellyfin, Dockge, Nextcloud, etc.).

> **Why doesn't the Claro router do this by itself?**
> The ISP router (`192.168.0.1`) blocks changing the DNS server via DHCP. Because of this, any new device on the network receives Claro's default DNS — which does not know about `*.pk.local`.

---

## 2. Diagnostic and Fix Script (`homelab_verificar_dns.sh`)

To quickly check if local DNS and the Reverse Proxy are working from Pop!_OS:

```bash
./scripts/utils/homelab_verificar_dns.sh
```

### What it checks:
1. **Local resolution:** Tests whether `fotos.pk.local`, `jellyfin.pk.local`, and `dockge.pk.local` resolve to `192.168.0.8`.
2. **Services on the Mini PC:** Tests AdGuard Home's DNS port (`53`) and Nginx Proxy Manager (`:8088` and `:8443`).
3. **Pop!_OS configuration:** Confirms that the active connection in `NetworkManager` is configured with DNS `192.168.0.8`.

### Automatic fix (`--fix`)
If any item fails, run with `--fix`:
```bash
./scripts/utils/homelab_verificar_dns.sh --fix
```
The `--fix` mode:
- Reapplies `ipv4.dns 192.168.0.8` and `ipv4.dns-search ~pk.local` to the active Pop!_OS connection.
- Restarts the AdGuard Home container on the Mini PC via SSH, if necessary.

---

## 3. Configuration on Other Devices (Windows 11 / Mobile)

On devices that do not use the Pop!_OS script:
- **Option A (Manual DNS):** In network settings (Wi-Fi/Ethernet), change IPv4 DNS from *Automatic* to *Manual* and enter **`192.168.0.8`**.
- **Option B (Windows `hosts` file):** Add `192.168.0.8 <domain>.pk.local` to `C:\Windows\System32\drivers\etc\hosts` (as Administrator).
- **Ports:** Since umbrelOS's default ports `80`/`443` are redirected or occupied by the dashboard, access via the Reverse Proxy uses **`:8088` (HTTP)** or **`:8443` (HTTPS)** (e.g., `http://fotos.pk.local:8088` or `https://fotos.pk.local:8443`).
