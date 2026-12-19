🌐 **Language / Idioma:** **English** | [Português (PT-BR)](blindagem_falhas_energia.pt-BR.md)

# 🛡️ Power Outage Hardening and Data Protection (Without a UPS)

This document details the configurations implemented in **umbrelos-scripts** to protect the Blackview MP100 Pro Mini PC, its external hard drives, and the Immich and Nextcloud databases against corruption in the event of a sudden power outage (*dirty shutdown*).

---

## 🛑 The Challenge of Running Without a UPS

When power fails suddenly:
1. **Data in RAM (Write Buffer)**: Linux typically keeps newly written files in RAM for up to 30 seconds before physically flushing them to disk. If power drops during this window, that data is lost.
2. **Metadata Inconsistency**: If the drive head is in the middle of a write when power cuts out, the partition may be flagged as *dirty*, risking new data overwriting valid sectors.
3. **Databases**: PostgreSQL (Immich) and MariaDB (Nextcloud) can suffer table corruption if disk transactions are interrupted without a consistent *Write-Ahead Log*.

---

## 🛠️ Protection Layers Implemented in the Suite

### 1. Filesystem with Strict Journaling (`/etc/fstab`)
In the mount options for each external hard drive in `config.env` and in the `02_storage_setup.sh` script:
- **`commit=5`**: Forces the kernel to sync the memory cache to the physical disk every **5 seconds** (reducing the risk window by 85%).
- **`errors=remount-ro`**: If a severe I/O error occurs during a power outage, Linux immediately locks the disk as **read-only**, preventing any destructive overwrites on healthy data blocks.
- **`noatime`**: Avoids continuous access-timestamp writes on every file read, reducing mechanical wear on the hard drives.

---

### 2. Kernel Parameters for Fast Buffer Flushing (`sysctl`)
In the `01_system_prep.sh` script, we tuned Linux *dirty memory* behavior:
- `vm.dirty_background_ratio = 5`
- `vm.dirty_ratio = 10`
- `vm.dirty_writeback_centisecs = 500` (flushes buffers every 5 seconds)
- `vm.dirty_expire_centisecs = 1500` (no data stays in RAM for more than 15 seconds)

This ensures that large photo transfers or downloads are persisted almost in real time to the NVMe and external hard drives.

---

### 3. Systemd Journald Protection on the NVMe
In `/etc/systemd/journald.conf.d/99-homelab-crash-resilience.conf`:
- `Storage=persistent`
- `SyncIntervalSec=1m`: The system log is synced every minute so you never lose the boot history after an outage.

---

### 4. Automated Daily Database Backup Routine (`scripts/06_backup_databases.sh`)
The ultimate safeguard against any catastrophic outage is having a lightweight database dump saved:
- Every day at **04:00 AM**, the script runs automatically via cron:
  - Locates the **Immich** Postgres container and executes `pg_dumpall | gzip`;
  - Locates the **Nextcloud** database container and executes `mariadb-dump / mysqldump | gzip`;
  - Saves dumps to `/mnt/storage/backups/databases/`;
  - Maintains a **7-day** rotating history by deleting older dumps;
  - Executes `sync` to force flushing to disk.

If a database ever breaks after a storm or power outage, simply restore the `.sql.gz` file from the previous night in under 2 minutes!

---

## 🔌 Optional, Low-Cost Tip for the Future: Mini DC UPS
If you later want to protect your home network connection at a very low cost (around R\$ 150 to R\$ 250):
- A **12V Mini DC UPS** (e.g., Intelbras or similar) powers just your ISP modem/Wi-Fi router for 2 to 4 hours.
- It prevents your local network from dropping during brief power flickers and keeps internet access up for phones and laptops.
