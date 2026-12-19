🌐 **Language / Idioma:** **English** | [Português (PT-BR)](restauracao_tailscale_serve.pt-BR.md)

# Tailscale Serve Restoration (`config/tailscale`)

This guide describes how to restore the `tailscale serve` HTTPS routes in the `tailscale_web_1` container if the container or Tailscale state is recreated.

## Prerequisites
- SSH access to the Mini PC (`umbrel@192.168.0.8`).
- `tailscale_web_1` container running and authenticated on the tailnet.

## Step by Step (on the Mini PC via SSH)

1. Run the restoration script:
```bash
cd /home/umbrel/umbrelos-scripts
source /data/config.env
echo "$SYSTEM_PASSWORD" | sudo -S bash config/tailscale/restore-serve.sh
```

2. Verify the active routes:
```bash
echo "$SYSTEM_PASSWORD" | sudo -S docker exec tailscale_web_1 tailscale serve status
```

## Restored Routes
- `https://umbrel.tail9accc5.ts.net/` → `http://192.168.0.8:80` (UmbrelOS)
- `https://umbrel.tail9accc5.ts.net:8091/` → `http://127.0.0.1:8091` (Karteman)
- `https://umbrel.tail9accc5.ts.net:8093/` → `http://127.0.0.1:8093` (Verifica Diários)
- `https://umbrel.tail9accc5.ts.net:8094/` → `http://127.0.0.1:8094` (Investimentos)
