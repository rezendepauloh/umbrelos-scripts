🌐 **Idioma / Language:** [English](restauracao_nginx_proxy_manager.md) | **Português (PT-BR)**

# Restauração do Nginx Proxy Manager (`config/npm`)

Este guia descreve como restaurar os arquivos de configuração dos Proxy Hosts (`config/npm/proxy_host/*.conf`) no Nginx Proxy Manager.

## Pré-requisitos
- Acesso SSH ao Mini PC (`umbrel@192.168.0.8`).
- Stack `management` (container `nginx-proxy-manager`) em execução.

## Passo a Passo (no Mini PC via SSH)

1. Copie os arquivos `.conf` para o volume de dados do Nginx Proxy Manager (ajuste o caminho do volume caso tenha sido alterado no `compose/management/docker-compose.yml`):
```bash
cd /home/umbrel/umbrelos-scripts
source /data/config.env
echo "$SYSTEM_PASSWORD" | sudo -S cp config/npm/proxy_host/*.conf /home/umbrel/umbrelos-scripts/compose/management/npm/data/nginx/proxy_host/
```

2. Reinicie o container do Nginx Proxy Manager para recarregar as configurações:
```bash
echo "$SYSTEM_PASSWORD" | sudo -S docker restart nginx-proxy-manager
```

3. Valide o painel administrativo em `http://192.168.0.8:81` e teste o carregamento dos domínios `*.pk.local`.
