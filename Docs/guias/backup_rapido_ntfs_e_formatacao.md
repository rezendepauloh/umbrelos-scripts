🌐 **Language / Idioma:** **English** | [Português (PT-BR)](backup_rapido_ntfs_e_formatacao.pt-BR.md)

# 🚀 Practical Guide: Fast NTFS Disk Backup and Post-Backup Formatting

This guide teaches you how to solve permission issues when backing up old external hard drives (formatted as **NTFS/FAT32**), speed up transfers using `rsync` with the native kernel driver (without freezing the graphical file manager), and safely unmount to format as **ext4**.

---

## 🛑 The Common Problem with NTFS Drives on Linux
When trying to cut or move files from external NTFS drives using Cosmic Files or Nautilus:
- "Permission denied" errors happen because NTFS partitions do not accept classic `chmod 777`; NTFS permissions on Linux are defined **at mount time**.
- Graphical transfers are usually slow and unstable (~20 to 30 MB/s) due to the user-space driver (FUSE) and visual thumbnail generation.

---

## 🛠️ Complete Step-by-Step

### 1. Mount with Full Permissions (777) and Native Kernel Driver
Identify your hard drive's partition (example: `/dev/sdc1`):
```bash
lsblk
```

Unmount and remount it at a temporary mount point with full permissions for your user (UID/GID 1000):

```bash
# A. Unmount the partition if it was auto-mounted
sudo umount /dev/sdc1 2>/dev/null || true

# B. Create the temporary mount folder
sudo mkdir -p /mnt/hd_temp

# C. Recommended Option (Native kernel 'ntfs3' driver - ultra-fast):
sudo mount -t ntfs3 -o uid=1000,gid=1000,iocharset=utf8,noatime,prealloc /dev/sdc1 /mnt/hd_temp

# (Alternative if your distro only uses the traditional ntfs-3g driver):
# sudo mount -t ntfs-3g -o rw,uid=1000,gid=1000,dmask=000,fmask=000 /dev/sdc1 /mnt/hd_temp
```

---

### 2. Fast and Smart Copy via `rsync` (Without Overwriting Already Copied Files)
`rsync` is 3x to 5x faster than copying via the graphical interface. It checks the destination and **only copies what is missing**, skipping files that were already copied previously:

```bash
# Syntax with quotes on the destination if the folder name contains spaces:
rsync -avhW --no-compress --info=progress2 /mnt/hd_temp/ "/mnt/storage_930/backup hd movies/"
```

- **`-W` (`--whole-file`)**: Direct continuous writing, reaching the physical read/write limit of the USB drive (~80 to 110 MB/s).
- **`--no-compress`**: Disables compression (unnecessary for local transfers, saves CPU).
- **`--info=progress2`**: Displays a single progress bar with overall percentage, real speed, and remaining time.
- **Automatic resume**: If you cancel with `Ctrl + C` and run it again, it resumes right where it left off!

---

### 3. Safely Unmount the Temporary Folder
Once the transfer reaches 100%:

```bash
# Unmount the temporary folder
sudo umount /mnt/hd_temp

# (Optional) Remove the temporary mount point
sudo rmdir /mnt/hd_temp
```

---

### 4. Permanent Disk Formatting for the Homelab (`ext4` with Label)
Now that the file backup is safe, format the corresponding physical disk (example: `/dev/sdc`):

> ⚠️ **Warning**: Apply the partitioning steps to the **whole disk** (`/dev/sdc`) and formatting to the **created partition** (`/dev/sdc1`).

```bash
# 1. Wipe all old partition table signatures from the disk
sudo wipefs --all --force /dev/sdc

# 2. Create a clean new GPT partition table
sudo parted -s /dev/sdc mklabel gpt

# 3. Create a single primary partition occupying 100% of the disk
sudo parted -s -a optimal /dev/sdc mkpart primary ext4 0% 100%

# 4. Force the kernel to re-read the new partition immediately
sudo partprobe /dev/sdc

# 5. Format the new partition (sdc1) as ext4 with the corresponding label:
# For HD 1:
sudo mkfs.ext4 -F -L disk1 /dev/sdc1

# (Or use disk2 for HD 2, or parity1 for HD 3 SnapRAID parity)
```

---

### 5. Check the New UUID
Verify the formatted disk and copy the UUID to fill into `config.env`:

```bash
lsblk -f /dev/sdc
```
Done! The disk is 100% clean, with strict journaling, safe, and ready to join the Homelab pool!
