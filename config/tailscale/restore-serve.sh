#!/usr/bin/env bash
set -euo pipefail

# Restaura as rotas HTTPS do Tailscale Serve no container tailscale_web_1.
# Nao contem segredos nem tokens; apenas mapeia portas locais (127.0.0.1).

CONTAINER="${TAILSCALE_CONTAINER:-tailscale_web_1}"

docker exec "$CONTAINER" tailscale serve --bg --https=443 http://192.168.0.8:80
docker exec "$CONTAINER" tailscale serve --bg --https=8091 http://127.0.0.1:8091
docker exec "$CONTAINER" tailscale serve --bg --https=8093 http://127.0.0.1:8093
docker exec "$CONTAINER" tailscale serve --bg --https=8094 http://127.0.0.1:8094

docker exec "$CONTAINER" tailscale serve status
