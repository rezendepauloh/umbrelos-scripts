🌐 **Idioma / Language:** [English](restauracao_tailscale_serve.md) | **Português (PT-BR)**

# Restauração do Tailscale Serve (`config/tailscale`)

Este guia descreve como restaurar as rotas HTTPS do `tailscale serve` no container `tailscale_web_1` caso o container ou o estado do Tailscale sejam recriados.

## Pré-requisitos
- Acesso SSH ao Mini PC (`umbrel@192.168.0.8`).
- Container `tailscale_web_1` em execução e autenticado na tailnet.

## Passo a Passo (no Mini PC via SSH)

1. Execute o script de restauração:
```bash
cd /home/umbrel/umbrelos-scripts
source /data/config.env
echo "$SYSTEM_PASSWORD" | sudo -S bash config/tailscale/restore-serve.sh
```

2. Verifique as rotas ativas:
```bash
echo "$SYSTEM_PASSWORD" | sudo -S docker exec tailscale_web_1 tailscale serve status
```

## Rotas Restauradas
- `https://umbrel.tail9accc5.ts.net/` → `http://192.168.0.8:80` (UmbrelOS)
- `https://umbrel.tail9accc5.ts.net:8091/` → `http://127.0.0.1:8091` (Karteman)
- `https://umbrel.tail9accc5.ts.net:8093/` → `http://127.0.0.1:8093` (Verifica Diários)
- `https://umbrel.tail9accc5.ts.net:8094/` → `http://127.0.0.1:8094` (Investimentos)
