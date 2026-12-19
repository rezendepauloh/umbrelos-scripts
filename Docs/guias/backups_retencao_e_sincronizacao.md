🌐 **Language / Idioma:** **English** | [Português (PT-BR)](backups_retencao_e_sincronizacao.pt-BR.md)

# 💾 Backups, Retention (7 Snapshots), and Pop!_OS Synchronization

Complete operational guide for the Homelab's consolidated backup routine (`disk3` on the Mini PC + incremental mirror on Pop!_OS), explaining frequency, retention policy, I/O failure protection, and lightweight desktop automation.

---

## 1. Architecture and Frequency: Weekly vs. Daily

The workflow operates on **two complementary ends** (3-2-1 Rule):

| End | Service / Timer | Frequency | What it does |
| :--- | :--- | :--- | :--- |
| **Mini PC (`192.168.0.8`)** | `homelab-backup.timer` → `/data/bin/homelab-backup-semanal.sh` | **Weekly** (`Sun *-*-* 04:00:00`) | Generates dumps of all databases (`immich`, `nextcloud`, `karteman`, `home-assistant`, `jellyfin`, etc.), copies configs and data from `disk2` to `disk3` with `--link-dest`, applies retention on `disk3`, and attempts to push to Pop!_OS if it is powered on. |
| **Pop!_OS (`192.168.0.16`)** | `homelab-backup-sync.timer` → `homelab_auditar_e_sincronizar_backups.sh --auto` | **Daily** (`daily`, `Persistent=true`) | Runs lightly when the PC is turned on, checks via SSH if there are new validated snapshots (`.backup_complete`) on `disk3`, pulls only the differences via `rsync` + `--link-dest` to `/mnt/storage_930/Backups_Homelab`, and enforces retention on both sides. |

> [!NOTE]
> **Why does the server sometimes trigger a backup after a reboot?**
> On `umbrelOS` (Rugix OS with an immutable root), `/var/lib/systemd/timers/` is volatile and is wiped on every reboot. Since `homelab-backup.timer` has `Persistent=true`, `systemd` interprets after boot that the Sunday cycle was missed and triggers the service. Because snapshots use `--link-dest`, incremental runs take only a few minutes.

### How to change the server frequency to Daily (optional)
If you prefer generating **daily** snapshots on `disk3` instead of weekly:
1. In [scripts/daemons/homelab-daemon.sh](../../scripts/daemons/homelab-daemon.sh), change `OnCalendar=Sun *-*-* 04:00:00` to `OnCalendar=*-*-* 04:00:00` (every day at 04:00).
2. Reapply the unit on the server (`/etc/systemd/system/homelab-backup.timer`) and run `sudo systemctl daemon-reload && sudo systemctl restart homelab-backup.timer`.

---

## 2. Retention Policy and Atomic Staging

The variable `BACKUP_RETENTION_DAYS=7` (in `config.env` / `/data/config.env`, also supporting `BACKUP_RETENTION_COUNT`) defines the **maximum number of `backup_*` snapshots retained** (7 on `disk3` and 7 on Pop!_OS — upon completing the 8th, the oldest is removed).

To prevent power outages or `rsync` failures from breaking the hardlink chain or accumulating orphaned folders:

- **Atomic staging (`.inprogress_backup_*`):** The backup is initially written to `/home/umbrel/umbrel/external/disk3/backups/.inprogress_backup_<TIMESTAMP>`. Only after all dumps and `rsync` runs complete without fatal errors is the `.backup_complete` marker file written and the folder renamed to `backup_<TIMESTAMP>`.
- **Safe resume:** If a large backup is interrupted halfway, the next run uses the last valid `backup_*` as the primary `--link-dest` base and the last `.inprogress_backup_*` as a secondary resume base, cleaning up the old staging folder upon completion.
- **Guaranteed retention:** Cleanup of excess snapshots uses deterministic chronological sorting by name (`find ... -name 'backup_*' | sort -r`) and runs **even if the current backup or remote synchronization fails**.
- **Tolerance for `rsync` exit code `24`:** Temporary files that vanish during copying (such as WAL/SHM files from active SQLite databases) only log a warning and no longer abort the routine.

---

## 3. Lightweight Automation on Pop!_OS (`systemd --user timer`)

To avoid CPU, disk, and network bottlenecks during normal workstation use, scanning and synchronization on Pop!_OS runs via `systemd --user` at lowest priority:

- **Installed units:**
  - `~/.config/systemd/user/homelab-backup-sync.service` (`Nice=19`, `IOSchedulingClass=idle`, `CPUQuota=35%`, `nice -n 19 ionice -c3`, `--bwlimit=20000` KB/s)
  - `~/.config/systemd/user/homelab-backup-sync.timer` (`OnCalendar=daily`, `Persistent=true`, `RandomizedDelaySec=10min`)
- **Away-from-home behavior:** In `--auto` mode, if the Mini PC (`192.168.0.8`) does not respond to SSH within 5 seconds, the service logs a warning and exits with code `0` (without marking a failure in systemd).
- **Local log:** `~/.local/state/homelab-backup-sync.log`.

---

## 4. Useful Operation and Diagnostic Commands

### On Pop!_OS (Desktop)
```bash
# Audit databases, photos, and pending snapshots without transferring data
./scripts/utils/homelab_auditar_e_sincronizar_backups.sh --check

# Force immediate manual synchronization (with progress)
./scripts/utils/homelab_auditar_e_sincronizar_backups.sh --sync

# Check schedule and last run of the lightweight timer
systemctl --user list-timers homelab-backup-sync.timer --all
systemctl --user status homelab-backup-sync.service
tail -n 50 ~/.local/state/homelab-backup-sync.log
```

### On the Mini PC (`ssh umbrel@192.168.0.8`)
```bash
# View the consolidated routine log on the server
source /data/config.env && echo "$SYSTEM_PASSWORD" | sudo -S tail -n 80 /data/homelab-backup.log

# Manually trigger a full snapshot in the background via systemd
source /data/config.env && echo "$SYSTEM_PASSWORD" | sudo -S systemctl start --no-block homelab-backup.service

# Monitor execution and timer status on the server
systemctl status homelab-backup.timer homelab-backup.service
```

---

## 5. Quick Troubleshooting: `disk3` I/O Errors (`ext4` read-only)

`disk3` (`Samsung S2 Portable`, `UUID=e106affb-35da-4e93-a92d-e1ef5df32bb5`) limits writes to `--bwlimit=15000` (15 MB/s) so as not to overload the USB 2.0 bridge. If a power outage or USB disconnect occurs and `disk3` enters `Input/output error` / `read-only` mode:

```bash
# On the Mini PC (ssh umbrel@192.168.0.8)
source /data/config.env
echo "$SYSTEM_PASSWORD" | sudo -S bash -c '
  umount /home/umbrel/umbrel/external/disk3
  e2fsck -p -f /dev/sdc1
  mount UUID=e106affb-35da-4e93-a92d-e1ef5df32bb5 /home/umbrel/umbrel/external/disk3
'
```

> [!TIP]
> If `disk3` continues to show `DID_ERROR` messages in `dmesg` under sustained writes, plug it directly into a rear USB 3.0 port on the Mini PC (avoiding unpowered USB 2.0 hubs).
