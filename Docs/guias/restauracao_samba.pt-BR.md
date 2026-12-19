🌐 **Idioma / Language:** [English](restauracao_samba.md) | **Português (PT-BR)**

# Restauração do Samba (`config/samba`)

Este guia descreve como restaurar a configuração canônica do servidor Samba (`smb.conf`) no Mini PC.

> [!IMPORTANT]
> O arquivo `/etc/samba/smb.conf` no servidor possui atributo imutável (`chattr +i`) para evitar sobrescrita pelo `umbreld`. É necessário remover o atributo antes de atualizar.

## Passo a Passo (no Mini PC via SSH)

1. Remova o atributo imutável, copie a configuração e reaplique a trava:
```bash
cd /home/rezendepauloh/Documentos/DevProjects/Bash/umbrelos-scripts 2>/dev/null || cd /home/umbrel/umbrelos-scripts
source /data/config.env
echo "$SYSTEM_PASSWORD" | sudo -S chattr -i /etc/samba/smb.conf || true
echo "$SYSTEM_PASSWORD" | sudo -S cp config/samba/smb.conf /data/samba/smb.conf
echo "$SYSTEM_PASSWORD" | sudo -S cp /data/samba/smb.conf /etc/samba/smb.conf
echo "$SYSTEM_PASSWORD" | sudo -S chattr +i /etc/samba/smb.conf
```

2. Reinicie e valide o serviço Samba:
```bash
echo "$SYSTEM_PASSWORD" | sudo -S systemctl restart smbd nmbd
echo "$SYSTEM_PASSWORD" | sudo -S testparm -s
```
