🌐 **Language / Idioma:** **English** | [Português (PT-BR)](restauracao_nginx_proxy_manager.pt-BR.md)

# Nginx Proxy Manager Restoration (`config/npm`)

This guide describes how to restore the Proxy Hosts configuration files (`config/npm/proxy_host/*.conf`) in Nginx Proxy Manager.

## Prerequisites
- SSH access to the Mini PC (`umbrel@192.168.0.8`).
- `management` stack (`nginx-proxy-manager` container) running.

## Step by Step (on the Mini PC via SSH)

1. Copy the `.conf` files to the Nginx Proxy Manager data volume (adjust the volume path if it was changed in `compose/management/docker-compose.yml`):
```bash
cd /home/umbrel/umbrelos-scripts
source /data/config.env
echo "$SYSTEM_PASSWORD" | sudo -S cp config/npm/proxy_host/*.conf /home/umbrel/umbrelos-scripts/compose/management/npm/data/nginx/proxy_host/
```

2. Restart the Nginx Proxy Manager container to reload the configurations:
```bash
echo "$SYSTEM_PASSWORD" | sudo -S docker restart nginx-proxy-manager
```

3. Validate the admin dashboard at `http://192.168.0.8:81` and test loading the `*.pk.local` domains.
