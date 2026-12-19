🌐 **Language / Idioma:** **English** | [Português (PT-BR)](restauracao_samba.pt-BR.md)

# Samba Restoration (`config/samba`)

This guide describes how to restore the canonical Samba server configuration (`smb.conf`) on the Mini PC.

> [!IMPORTANT]
> The `/etc/samba/smb.conf` file on the server has the immutable attribute (`chattr +i`) set to prevent `umbreld` from overwriting it. You must remove this attribute before updating.

## Step by Step (on the Mini PC via SSH)

1. Remove the immutable attribute, copy the configuration, and reapply the lock:
```bash
cd /home/rezendepauloh/Documentos/DevProjects/Bash/umbrelos-scripts 2>/dev/null || cd /home/umbrel/umbrelos-scripts
source /data/config.env
echo "$SYSTEM_PASSWORD" | sudo -S chattr -i /etc/samba/smb.conf || true
echo "$SYSTEM_PASSWORD" | sudo -S cp config/samba/smb.conf /data/samba/smb.conf
echo "$SYSTEM_PASSWORD" | sudo -S cp /data/samba/smb.conf /etc/samba/smb.conf
echo "$SYSTEM_PASSWORD" | sudo -S chattr +i /etc/samba/smb.conf
```

2. Restart and validate the Samba service:
```bash
echo "$SYSTEM_PASSWORD" | sudo -S systemctl restart smbd nmbd
echo "$SYSTEM_PASSWORD" | sudo -S testparm -s
```
