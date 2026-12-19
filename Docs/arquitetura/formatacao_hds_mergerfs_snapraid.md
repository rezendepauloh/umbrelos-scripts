🌐 **Language / Idioma:** **English** | [Português (PT-BR)](formatacao_hds_mergerfs_snapraid.pt-BR.md)

# 💾 Step-by-Step Guide: Preparing and Formatting External Hard Drives

This guide documents the tested and validated procedure for preparing, partitioning, and formatting external hard drives in **ext4** with a clean GPT table and standardized labels for **MergerFS + SnapRAID**.

---

## 🎯 Disk Architecture
- **HDD 1 (Data)**: Label `disk1` (ext4) -> Mounted at `/mnt/disks/disk1`
- **HDD 2 (Data)**: Label `disk2` (ext4) -> Mounted at `/mnt/disks/disk2`
- **HDD 3 (Parity)**: Label `parity1` (ext4) -> Mounted at `/mnt/disks/parity1` (Dedicated to SnapRAID)
- **Virtual Pool**: `/mnt/storage` (MergerFS uniting `disk1` and `disk2` = **2TB** of usable fault-tolerant storage).

---

## ⚠️ Crucial Precautions Before Starting
1. **Identify the correct drive letter (`/dev/sdX`)**:
   Never run partitioning or formatting commands on `nvme...` or on the drive where your operating system is installed!
2. Always run commands with the drives **unmounted**.
3. Run **one command per line** (avoid pasting blocks with comments so the kernel registers device nodes properly).

---

## 📋 Step-by-Step per Hard Drive

### 1. Identify the Drive
Connect the hard drive and run in the terminal:
```bash
lsblk -o NAME,SIZE,FSTYPE,LABEL,MODEL
```
Locate the corresponding drive letter (for example: `sdc`, `sdb`, `sda`).

---

### 2. Format HDD 1 (disk1)
Assuming the drive is `/dev/sdc`:

```bash
# A. Unmount any mounted partitions
sudo umount /dev/sdc* 2>/dev/null || true

# B. Wipe old partition table signatures
sudo wipefs --all --force /dev/sdc

# C. Create a new GPT partition table on the entire drive
sudo parted -s /dev/sdc mklabel gpt

# D. Create a single primary partition occupying 100% of the drive
sudo parted -s -a optimal /dev/sdc mkpart primary ext4 0% 100%

# E. Notify the kernel to re-read the new partition
sudo partprobe /dev/sdc

# F. Format the created partition (sdc1) as ext4 with label disk1
sudo mkfs.ext4 -F -L disk1 /dev/sdc1
```

---

### 3. Format HDD 2 (disk2)
Assuming the drive is `/dev/sdX`:

```bash
# A. Unmount any mounted partitions
sudo umount /dev/sdX* 2>/dev/null || true

# B. Wipe old signatures
sudo wipefs --all --force /dev/sdX

# C. Create a new GPT partition table
sudo parted -s /dev/sdX mklabel gpt

# D. Create a single primary partition (100%)
sudo parted -s -a optimal /dev/sdX mkpart primary ext4 0% 100%

# E. Notify the kernel
sudo partprobe /dev/sdX

# F. Format as ext4 with label disk2
sudo mkfs.ext4 -F -L disk2 /dev/sdX1
```

---

### 4. Format HDD 3 (parity1 - SnapRAID Parity)
Assuming the drive is `/dev/sdY`:

```bash
# A. Unmount any mounted partitions
sudo umount /dev/sdY* 2>/dev/null || true

# B. Wipe old signatures
sudo wipefs --all --force /dev/sdY

# C. Create a new GPT partition table
sudo parted -s /dev/sdY mklabel gpt

# D. Create a single primary partition (100%)
sudo parted -s -a optimal /dev/sdY mkpart primary ext4 0% 100%

# E. Notify the kernel
sudo partprobe /dev/sdY

# F. Format as ext4 with label parity1
sudo mkfs.ext4 -F -L parity1 /dev/sdY1
```

---

## 🔑 Collecting UUIDs for `config.env`

After formatting all 3 drives, run:
```bash
lsblk -f
```

You will see the partitions with their respective labels and UUIDs:
```text
NAME        FSTYPE LABEL   UUID
sdc
└─sdc1      ext4   disk1   fc0b5d7b-1706-4461-9e1e-9d3f61e7bab0
...
```

Copy these values and fill them into `config.env` on the Mini PC:
```env
DISK1_UUID="fc0b5d7b-1706-4461-9e1e-9d3f61e7bab0"
DISK2_UUID="<uuid-of-disk2>"
PARITY_UUID="<uuid-of-parity1>"
```

With this, the `setup_umbrelos.sh` script will fully automate mounting in `/etc/fstab`, creating the MergerFS pool, and daily SnapRAID parity protection!
