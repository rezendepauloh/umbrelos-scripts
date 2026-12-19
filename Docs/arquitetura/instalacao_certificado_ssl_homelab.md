🌐 **Language / Idioma:** **English** | [Português (PT-BR)](instalacao_certificado_ssl_homelab.pt-BR.md)

# 🔒 Local SSL Certificate Installation Guide (Homelab Root CA)

This guide shows how to install the **Homelab Root CA** root certificate on all your devices (Android, iOS, iPadOS, Windows, and Pop!_OS) to eliminate the *"Not Secure"* warning and enable the **secure green padlock 🔒** when accessing:
- `https://*.pk.local` (`jellyfin.pk.local`, `nuvem.pk.local`, `dockge.pk.local`, etc.)
- `https://192.168.0.8` (umbrelOS Dashboard)
- `https://umbrel.local`

---

## 📥 Where Is the Certificate File?

The root file that needs to be installed on devices is called **`homelab-ca.crt`**.
It is located at:
- **On Pop!_OS:** `/home/rezendepauloh/Documentos/DevProjects/Bash/umbrelos-scripts/config/ssl/homelab-ca.crt`
- **Via Samba Share:** You can copy this file to the `[Compartilhado]` or `[Paulo]` folder to download it on any device!

---

## 📱 1. Samsung Phones and Tablets (Android)

1. Send or download the `homelab-ca.crt` file to your device (you can send it via WhatsApp, Telegram, or download it from the network share).
2. Open **Settings** on your Samsung phone/tablet.
3. Go to: **Security and privacy** (or *Biometrics and security*).
4. Scroll to the bottom and tap **More security settings** (or *Other security settings*).
5. Tap **Install from device storage** (or *Install from storage*).
6. Choose **CA certificate**.
   - *The system will display a security warning saying "Your privacy may be at risk...". Tap **Install anyway**.*
7. Select the `homelab-ca.crt` file you downloaded.
8. Enter your device PIN/Biometrics to confirm.

> ✅ **Done!** When opening Chrome or Samsung Internet and browsing to `https://nuvem.pk.local` or `https://jellyfin.pk.local`, the green padlock will appear with no danger warning.

---

## 🍏 2. iPhone and iPad (iOS / iPadOS)

1. Send the `homelab-ca.crt` file to the device via **AirDrop**, or download it through Safari.
2. iOS will display a message: *"Profile Downloaded"*.
3. Go to **Settings** ➡️ tap **Profile Downloaded** at the top and tap **Install** (enter your iPad/iPhone passcode).
4. **Essential Step on iOS (Full Trust):**
   - In the **Settings** app, go to: **General** ➡️ **About** ➡️ scroll to the bottom and tap **Certificate Trust Settings**.
   - Under *"Enable full trust for root certificates"*, locate **Homelab Root CA** and **toggle the switch on**.
   - Confirm in the pop-up.

> ✅ **Done!** Safari will now recognize all local domains with HTTPS and a secure padlock.

---

## 💻 3. Windows Computer (Kamila's PC)

1. Copy the `homelab-ca.crt` file to Windows (you can open the network share `\\192.168.0.8\Compartilhado`).
2. **Double-click** the `homelab-ca.crt` file.
3. In the window that opens, click **Install Certificate...**.
4. Choose:
   - Store Location: **Local Machine** (or *Current User*) ➡️ Next.
   - Select: **Place all certificates in the following store** and click **Browse...**.
   - Select the folder: **Trusted Root Certification Authorities**.
   - Click **OK** ➡️ **Next** ➡️ **Finish**.
5. If a security warning asks whether you want to trust the CA, click **Yes**.

> ✅ **Done!** Chrome, Edge, and Firefox on Windows will show the green padlock immediately.

---

## 🐧 4. Pop!_OS (Workstation Desktop)

*(Already installed and configured automatically!)*
If you want to reinstall it manually in the future:
```bash
sudo cp config/ssl/homelab-ca.crt /usr/local/share/ca-certificates/
sudo update-ca-certificates
certutil -d sql:$HOME/.pki/nssdb -A -t "C,," -n "Homelab Root CA" -i config/ssl/homelab-ca.crt
```

---

## 🔍 How to Test

Open the browser on your configured computer or device and visit:
- 🎬 `https://jellyfin.pk.local`
- ☁️ `https://nuvem.pk.local`
- 🐳 `https://dockge.pk.local`
- 🖥️ `https://192.168.0.8`

The padlock will be closed and green, and the connection 100% secure and encrypted!
