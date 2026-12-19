🌐 **Language / Idioma:** **English** | [Português (PT-BR)](recuperacao_hds_e_samba.pt-BR.md)

# 🛠️ Hard Drive and Samba Shares Recovery Manual

> **Objective:** This guide explains how to quickly diagnose and resolve accidental USB cable disconnections or power fluctuations on the Mini PC's external hard drives (`umbrelOS`), running the recovery directly from your **Pop!_OS (Desktop)** with a single command.

---

## 1. What happens when a USB cable fluctuates or is disconnected?

When a USB hard drive loses contact or is disconnected while the server is running:
1. **Read Error (I/O Error):** The Linux kernel locks down the filesystem as a safety measure to prevent corruption (`EXT4 error -5 reading directory block`).
2. **Device Letter Change:** When reconnecting the cable, Linux assigns new device letters to the disk (e.g., what used to be `/dev/sda1` becomes `/dev/sdd1`).
3. **Ghost Mount Point:** The previous mount directory (`/home/umbrel/umbrel/external/disk1`) remains stuck with stale mounts.
4. **Practical Symptom:** The network folder in Nautilus (`smb://umbrel.local/midia`) appears empty or fails to open.

---

## 2. How to Recover in 1 Click from Pop!_OS

We created the automated utility [`recuperar_hds_remoto.sh`](../../scripts/utils/recuperar_hds_remoto.sh).

### Step by Step:

1. **Reconnect the USB cable** to the Mini PC or USB Hub (if it was disconnected).
2. On your **Pop!_OS**, open a terminal in the project folder and run:

```bash
cd /home/rezendepauloh/Documentos/DevProjects/Bash/umbrelos-scripts
./scripts/utils/recuperar_hds_remoto.sh
```

---

## 3. What the Script Automatically Does Behind the Scenes:

1. **Tests SSH Connectivity:** Ensures the Mini PC (`192.168.0.8`) is responding.
2. **Clears Stale Mounts (`umount -l`):** Unmounts the points in an I/O error state (`disk1`, `disk2`, `disk3`, and the bind mounts).
3. **Remounts by Canonical UUID:**
   - **`disk1` (Seagate):** `fc0b5d7b-1706-4461-9e1e-9d3f61e7bab0` ➔ Media (Jellyfin/Arr)
   - **`disk2` (A-DATA):** `490440f1-8f2e-41fd-bc27-00632adec790` ➔ Nextcloud and Immich Photos
   - **`disk3` (Samsung):** `e106affb-35da-4e93-a92d-e1ef5df32bb5` ➔ Local Backups
4. **Restores Native Bind Mounts:**
   - Jellyfin: `/home/umbrel/umbrel/home/Downloads/media` ➔ `disk1/media`
   - Immich: `/home/umbrel/umbrel/app-data/immich/data/upload` ➔ `disk2/immich/upload`
5. **Restarts Services:** Restarts Samba (`smbd`/`nmbd`) and the `jellyfin_server_1` container.
6. **Validates Status:** Runs a real connection test on the `[Midia]` share and displays the disk space table.

---

## 4. How to Validate After Execution

On your Pop!_OS:
- Open the file manager (Nautilus).
- Click **Other Locations** ➡️ **midia on umbrel.local** (or press `Ctrl + L` and type `smb://umbrel.local/midia`).
- The `movies`, `music`, `series`, and `torrents` folders will open immediately with all files available.
