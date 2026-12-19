🌐 **Language / Idioma:** **English** | [Português (PT-BR)](acesso_mobile_android_samsung.pt-BR.md)

# Practical Guide: Accessing the Homelab on Android Phones and Tablets (Samsung Galaxy)

This practical guide teaches you how to access all Homelab services (Nextcloud, Jellyfin, Karteman System, dashboards, and tools) on your Samsung mobile devices (smartphone and tablet), both when connected to home Wi-Fi and remotely over mobile data (4G/5G).

---

## ⚠️ Understanding the Android and Claro Router Limitation

1. **Claro Sagemcom Router (`192.168.0.1`):** The ISP Claro blocks access to the router's web administration interface (`http://192.168.0.1`). Because of this, it is not possible to change the household-wide DNS directly on it or create DHCP reservations on the Claro box.
2. **Android and the `.local` Domain:** Android (Samsung One UI), by default for security reasons, ignores local mDNS announcements (`umbrel.local`). Additionally, if the **"Private DNS"** feature is enabled on the device, it bypasses any local DNS and redirects queries to the cloud (Google/Cloudflare).

For these two reasons, we have prepared two extremely easy and reliable ways for you to access everything hassle-free.

---

## 🚀 Method 1: Direct IP Access and Home Screen Shortcuts (Fastest and Simplest)

On your home Wi-Fi network, the mini PC has the **static IP `192.168.0.8`**. You can open any service in the browser (Chrome or Samsung Internet) and add it as an app icon on your phone or tablet home screen.

### List of Ports and Direct Addresses:

| Service / Application | Mobile/Tablet Browser Address | Function |
| :--- | :--- | :--- |
| **Umbrel OS Dashboard** | `http://192.168.0.8` | Main server dashboard |
| **Karteman System** | `http://192.168.0.8:8091` | Karteman Management System |
| **Evolution API (WhatsApp)** | `http://192.168.0.8:8092` | WhatsApp automation API |
| **Verifica Diários Oficiais** | `http://192.168.0.8:8093` | Official gazette search app |
| **Personal Investments** | `http://192.168.0.8:8094` | Streamlit financial dashboard |
| **Jellyfin (Movies & TV Shows)** | `http://192.168.0.8:8096` | Media streaming (or Jellyfin app) |
| **Nextcloud (Cloud & Photos)** | `http://192.168.0.8:8081` | Personal and shared files |
| **Immich (Photo Gallery)** | `http://192.168.0.8:2283` | Smartphone photo backup |
| **Dockge** | `http://192.168.0.8:5001` | Docker Stack Manager |
| **Dozzle** | `http://192.168.0.8:8888` | Log viewer and CPU/RAM usage |
| **Uptime Kuma** | `http://192.168.0.8:3001` | Service status monitor |
| **AdGuard Home** | `http://192.168.0.8:8095` | Ad blocker and DNS dashboard |
| **Jellyseerr (Seerr)** | `http://192.168.0.8:5055` | Movie and TV show requests |
| **qBittorrent** | `http://192.168.0.8:8085` | Download manager |

### How to create an icon on the Android Home Screen:
1. Open **Google Chrome** or **Samsung Internet** on your phone/tablet.
2. Go to the desired address (e.g., `http://192.168.0.8:8091` for Karteman).
3. Tap the three-dot menu (**⋮**) in the upper right corner.
4. Select **"Add to Home screen"** (or *"Install app"* if available).
5. The icon will be accessible on your home screen just like an installed app.

---

## 🌐 Method 2: Enable Friendly Domains (`*.pk.local`) on Android over Wi-Fi

If you prefer typing friendly names like `karteman.pk.local`, `jellyfin.pk.local`, or `nuvem.pk.local` on your phone and tablet, simply configure the device's Wi-Fi connection to use **AdGuard Home (`192.168.0.8`)** as its DNS server:

### Step-by-Step on a Samsung Smartphone or Tablet:

1. Open Android **Settings**.
2. Go to **Connections** > **Wi-Fi**.
3. Tap the **Gear** icon next to your connected Wi-Fi network.
4. Tap **Advanced** (or *"View more"*).
5. Under **IP settings**, change from *DHCP* to **Static**:
   - **IP address:** keep the IP the device already has (e.g., `192.168.0.25`).
   - **Gateway:** `192.168.0.1`
   - **Network prefix length:** `24`
   - **DNS 1:** `192.168.0.8` *(Address of our AdGuard Home server)*
   - **DNS 2:** `1.1.1.1` *(Cloudflare fallback)*
6. **Important (Disable Android Private DNS):**
   - Go to **Settings** > **Connections** > **More connection settings**.
   - Tap **Private DNS** and select **Off** (if set to Automatic, Android bypasses AdGuard Home).
7. Done! Now any browser on your phone or tablet will directly open:
   - `http://karteman.pk.local:8088` (or `http://karteman.pk.local` if port 80 is redirected)
   - `http://jellyfin.pk.local:8088`
   - `http://nuvem.pk.local:8088`

---

## 🔒 Method 3: Remote Access Away from Home via Tailscale (4G / 5G / Anywhere)

Tailscale is already running 100% on the mini PC at **`100.88.159.41`**.

1. Download the **Tailscale** app from the Google Play Store on your phone and tablet.
2. Sign in with the same account you use on the Homelab.
3. Toggle the connection switch (Tailscale VPN).
4. You will have access to all services from anywhere in the world as if you were on your couch at home:
   - Umbrel Dashboard: `http://100.88.159.41` or `http://umbrel.tail9accc5.ts.net`
   - Karteman System: `http://100.88.159.41:8091`
   - Nextcloud: `http://100.88.159.41:8081`
   - Jellyfin: `http://100.88.159.41:8096`
   - Diários Oficiais: `http://100.88.159.41:8093`
   - Personal Investments: `http://100.88.159.41:8094`

---

## 📱 Recommended Official Apps to Install on Android

For the best experience on your phone and tablet, install the dedicated apps:

- **Jellyfin:** Install the official *Jellyfin* app from the Play Store. For the server address, enter `http://192.168.0.8:8096`. The player adjusts resolution and audio perfectly for your Samsung screen.
- **Nextcloud:** Install the official *Nextcloud* app. For the server, point to `http://192.168.0.8:8081` (or use your account via Tailscale `http://100.88.159.41:8081`).
- **Immich:** Install the official *Immich* app to automatically back up camera photos directly to the Homelab hard drive. For the server, enter `http://192.168.0.8:2283`.
