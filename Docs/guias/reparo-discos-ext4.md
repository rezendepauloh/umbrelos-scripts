🌐 **Language / Idioma:** **English** | [Português (PT-BR)](reparo-discos-ext4.pt-BR.md)

# External Disk Diagnostics and Repair (`ext4` / I/O)

This guide documents how to diagnose and repair filesystem errors (`EXT4-fs error`, `Input/output error`, remounting as `read-only`) on the Mini PC's external disks (`disk1`, `disk2`, `disk3`) using the script `scripts/utils/homelab_reparar_discos.sh`.

<!-- doc-ref: scripts/utils/homelab_reparar_discos.sh::check_disks -->
<!-- doc-ref: scripts/utils/homelab_reparar_discos.sh::repair_single_disk -->

## When to use

- umbrelOS **Files** displays *"No such file or directory"* when opening a mounted disk.
- `rsync` or backup fails with `Input/output error (5)`.
- `dmesg` on the Mini PC logs `EXT4-fs error`, `Remounting filesystem read-only`, or `Buffer I/O error`.

## Execution (from Pop!_OS)

### 1. Diagnostics (read-only)

```bash
bash scripts/utils/homelab_reparar_discos.sh --check
```

Checks for `disk1`, `disk2`, and `disk3`:
- Device resolution by canonical UUID (`blkid -U`).
- Mount state (`rw` vs `ro`) and root directory listing test.
- Latest `EXT4-fs` / `I/O error` entries in the Mini PC's `dmesg`.

### 2. Safe Repair (`fsck.ext4`)

```bash
bash scripts/utils/homelab_reparar_discos.sh --repair disk3
```

For non-interactive execution (without confirmation):

```bash
bash scripts/utils/homelab_reparar_discos.sh --repair disk3 --yes
```

The script resolves the device by UUID, unmounts all active mount points (`umount -l` on the Umbrel paths), runs `fsck.ext4 -y`, and remounts the disk at `/home/umbrel/umbrel/external/<disk>`.
