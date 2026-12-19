🌐 **Language / Idioma:** **English** | [Português (PT-BR)](02_etapa1_fundacao_rede_samba.pt-BR.md)

# 🌐 Stage 1: Foundation, Remote Access, DNS, and Samba

### 🔹 STAGE 1: Foundation, Remote Access, and Local Network

#### 1.1. Enable Tailscale (Secure Access Away from Home)
Since you installed the **Tailscale** app from the **umbrelOS App Store**, it runs in its own container with a dedicated Web interface on port **8240**:
1. Open in your browser: `http://umbrel.local:8240` (or click directly on the Tailscale icon on the Umbrel dashboard).
2. Click **Log In** and authenticate with your account (Google, GitHub, Microsoft, or Apple).
3. Done! The mini PC will immediately appear in your Tailscale dashboard (on your phone or remote computer).

> **Tip (if you prefer using the terminal in the future):**
> To run CLI commands for the Tailscale instance inside Umbrel's container:
> ```bash
> sudo docker exec -it tailscale_web_1 tailscale status
> ```

#### 1.2. Enable Friendly Domains in AdGuard Home (`*.pk.local`)
In the AdGuard Home panel (`http://umbrel.local:8095`):
1. Go to **Filters** ➡️ **DNS rewrites**.
2. Click **Add DNS rewrite**:
   - **Domain name:** `*.pk.local`
   - **IP address:** `192.168.0.8` (fixed static IP of the mini PC).
3. Save. Now any `.pk.local` subdomain will resolve to the mini PC.

##### 📱 How to configure DNS (`192.168.0.8`) on household devices:

- **Samsung Smart TV & Samsung Projector (Tizen OS):**
  1. On the remote control, open **Settings** ➡️ **General** ➡️ **Network**.
  2. Go to **Network Status** ➡️ **IP Settings**.
  3. Change **DNS setting** from *Get automatically* to **Enter manually**.
  4. In the **DNS Server** field, enter: **`192.168.0.8`**.
  5. Press OK. *(Done! The TV/Projector blocks ads and finds Jellyfin via the `jellyfin.pk.local` domain)*.

- **Android Smartphone (Samsung / Xiaomi / Motorola):**
  1. Go to **Settings** ➡️ **Connections** ➡️ **Wi-Fi**.
  2. Tap the **gear icon ⚙️** next to your Wi-Fi network ➡️ **Advanced** (or the pencil icon to edit).
  3. Under **IP settings**, change from *DHCP* to **Static**.
  4. Fill in **DNS 1**: **`192.168.0.8`** (and DNS 2: `1.1.1.1` as fallback) and save.

- **iPhone / iPad (iOS):**
  1. Open **Settings** ➡️ **Wi-Fi** ➡️ tap the blue **(i)** button next to the connected network.
  2. Scroll down to **Configure DNS** ➡️ switch to **Manual**.
  3. Remove the old servers, tap **Add Server**, and enter: **`192.168.0.8`**. Save.

- **Windows Computers (Laptop / Desktop):**
  1. Go to **Settings** ➡️ **Network & internet** ➡️ **Wi-Fi** (or *Ethernet*).
  2. Click **Network properties** ➡️ under *DNS server assignment*, click **Edit**.
  3. Switch to **Manual**, enable **IPv4**, and enter in Preferred DNS: **`192.168.0.8`**. Save.

- **Linux (Pop!_OS / Ubuntu):**
  *(Already integrated into the `25_limpeza_otimizacao.sh` script)*:
  In the network connection settings: IPv4 DNS = `192.168.0.8`, IPv6 = Disabled, and run `sudo resolvectl domain eno1 "~."`.

#### 1.3. First Login to Nginx Proxy Manager (NPM) and Opening Port 80
1. Access `http://umbrel.local:81` (or `http://192.168.0.8:81`).
2. Initial login:
   - Email: `admin@example.com`
   - Password: `changeme`
3. Immediately change the admin email and set your permanent password.
4. Register the friendly local domains by clicking **Hosts** ➡️ **Proxy Hosts** ➡️ **Add Proxy Host** (see the complete table of domains in **item 3** of this guide).
   - ⚠️ **Important:** For the `umbrel.pk.local` host, use **Forward Hostname**: `127.0.0.1`, Port: `80`, and be sure to check **Websockets Support** ✅ to load the dashboard in real time!

##### 🚀 Port 80 Redirection in iptables (To access without typing :8088):
Nginx Proxy Manager listens internally for HTTP traffic on port `8088` (so it does not collide with Umbrel). So that anyone in your home can simply type `http://dockge.pk.local` or `http://umbrel.pk.local` **without needing to type any port**, run this redirection command over SSH on Umbrel:

```bash
# Redirect port 80 requests on the physical network interface to NPM port 8088
sudo iptables -t nat -A PREROUTING -i enp1s0 -p tcp --dport 80 -j REDIRECT --to-port 8088
```

> 💡 **To make the rule permanent across reboots via Systemd:**
> ```bash
> sudo bash -c 'cat << "EOF" > /etc/systemd/system/homelab-port80-redirect.service
> [Unit]
> Description=Port 80 Redirection to NPM (8088)
> After=network.target docker.service
> 
> [Service]
> Type=oneshot
> RemainAfterExit=yes
> ExecStart=/sbin/iptables -t nat -A PREROUTING -i enp1s0 -p tcp --dport 80 -j REDIRECT --to-port 8088
> ExecStop=/sbin/iptables -t nat -D PREROUTING -i enp1s0 -p tcp --dport 80 -j REDIRECT --to-port 8088
> 
> [Install]
> WantedBy=multi-user.target
> EOF'
> 
> sudo systemctl daemon-reload
> sudo systemctl enable --now homelab-port80-redirect.service
> ```
> *(If you ever want to disable it in the future, simply run: `sudo systemctl disable --now homelab-port80-redirect.service`)*.

#### 1.4. Test Samba Shares and MergerFS Persistence
On your Pop!_OS, preferably use **Nautilus** (`sudo apt install nautilus gvfs-backends`), which offers full stability for SMB writes and permission management (Cosmic Files still has cache/write instabilities over SMB network connections):
Press `Ctrl + L` in Nautilus (or go to *Other Locations* ➡️ *Connect to Server*):
- `smb://192.168.0.8/Midia` (or `smb://umbrel.local/Midia` - Unrestricted read and write)
- `smb://192.168.0.8/Compartilhado` (Paulo and Kamila collaborative folder on disk2)
- `smb://192.168.0.8/Paulo` (Paulo's private folder on disk2 - exclusive authentication)
- `smb://192.168.0.8/Kamila` (Kamila's private folder on disk2 - exclusive authentication)
- `smb://192.168.0.8/Fotos` (Original Immich Photos and Videos on disk2 - Paulo and Kamila)
- Sign in with user `paulo` (or `kamila`) and the configured password. Both have full permissions to create, edit, and delete files.

> [!NOTE]
> **MergerFS, Jellyfin, and Stacks Persistence on Reboot (Official umbrelOS Hook):**
> - Since umbrelOS uses an immutable root filesystem (Rugix OS), the **MergerFS binary was stored on the persistent partition `/data/bin/mergerfs`**.
> - All boot orchestration is managed by the **Official umbrelOS Boot Hook (`/home/umbrel/umbrel/custom-hooks/pre-start`)**, which is called as root by the native system service `umbrel-custom-pre-start.service`.
> - This hook:
>   1. Restores the MergerFS symlink at `/usr/bin/mergerfs`.
>   2. Waits up to 30s for Umbrel's external USB HDDs to mount and activates the `/mnt/storage` pool.
>   3. Mirrors `/mnt/storage/media` to `/home/umbrel/umbrel/home/Downloads/media` for Jellyfin.
>   4. Restores users `paulo` and `kamila` and reactivates Samba reading the passwords saved in `/data/samba/passdb.tdb`.
>   5. Starts all Custom Stacks (Dockge, NPM, IT-Tools, Uptime Kuma, qBittorrent, Sonarr, Radarr, BeTor) as soon as Docker is ready.

---
