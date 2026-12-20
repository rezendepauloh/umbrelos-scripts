#!/usr/bin/env bash
# ==============================================================================
# homelab_recuperar_containers.sh
# Diagnostica e recupera containers Docker em loop de restart, parados (exited)
# ou não saudáveis (unhealthy) no Mini PC (umbrelOS), tratando casos como PID
# órfão (ex.: twistd.pid no betor-scrapyd) via --force-recreate do Compose.
#
# Uso:
#   ./scripts/utils/homelab_recuperar_containers.sh [--status | --fix | --stack <nome> | --help]
# ==============================================================================

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"

# Carrega configurações locais ou do servidor (se disponíveis)
if [ -f "/data/config.env" ]; then
    # shellcheck source=/dev/null
    source /data/config.env
elif [ -f "$REPO_ROOT/config.env" ]; then
    # shellcheck source=/dev/null
    source "$REPO_ROOT/config.env"
fi

SERVER_USER="${SERVER_USER:-umbrel}"
SERVER_HOST="${SERVER_HOST:-192.168.0.8}"
REMOTE_REPO="${REMOTE_REPO:-/home/umbrel/umbrelos-scripts}"
ENV_FILE="${ENV_FILE:-/data/config.env}"

MODE="status"
TARGET_STACK=""

# Cores
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
BOLD='\033[1m'
NC='\033[0m'

show_help() {
    cat <<EOF
Uso: $(basename "$0") [OPÇÃO]

Diagnostica e recupera containers Docker com falha (restarting, exited, dead ou
unhealthy) no servidor umbrelOS (${SERVER_USER}@${SERVER_HOST}).

Opções:
  --status          Apenas lista containers com falha e a última linha de log (padrão).
  --fix             Recria (--force-recreate) containers Compose com falha ou reinicia
                    containers avulsos, limpando arquivos PID órfãos (ex.: twistd.pid).
  --stack <nome>    Força a recriação de uma stack específica em compose/<nome>/
                    (ex.: betor, arr-stack, management, tunnels).
  -h, --help        Exibe esta ajuda.

Exemplos:
  $(basename "$0") --status
  $(basename "$0") --fix
  $(basename "$0") --stack betor
EOF
}

while [[ $# -gt 0 ]]; do
    case "$1" in
        --status)
            MODE="status"
            shift
            ;;
        --fix)
            MODE="fix"
            shift
            ;;
        --stack)
            if [[ -z "${2:-}" ]]; then
                echo -e "${RED}[ERRO]${NC} Informe o nome da stack após --stack (ex.: --stack betor)." >&2
                exit 1
            fi
            MODE="stack"
            TARGET_STACK="$2"
            shift 2
            ;;
        -h|--help)
            show_help
            exit 0
            ;;
        *)
            echo -e "${RED}[ERRO]${NC} Opção desconhecida: $1" >&2
            show_help
            exit 1
            ;;
    esac
done

run_on_server() {
    local remote_cmd="$1"
    if [ -f "/data/config.env" ] && [ "$(whoami)" = "$SERVER_USER" ]; then
        bash -c "$remote_cmd"
    else
        ssh "${SERVER_USER}@${SERVER_HOST}" "$remote_cmd"
    fi
}

echo -e "${BLUE}${BOLD}=== RECUPERAÇÃO DE CONTAINERS DOCKER (${SERVER_HOST}) ===${NC}"

if [ "$MODE" = "stack" ]; then
    echo -e "${CYAN}→ Recriando stack '${TARGET_STACK}' com --force-recreate...${NC}"
    run_on_server "
        set -e
        source '$ENV_FILE'
        COMPOSE_FILE='${REMOTE_REPO}/compose/${TARGET_STACK}/docker-compose.yml'
        if [ ! -f \"\$COMPOSE_FILE\" ]; then
            echo '[ERRO] Arquivo não encontrado: '\"\$COMPOSE_FILE\" >&2
            exit 1
        fi
        echo \"\$SYSTEM_PASSWORD\" | sudo -S docker compose --env-file '$ENV_FILE' -f \"\$COMPOSE_FILE\" up -d --force-recreate
    "
    echo -e "${GREEN}[✔] Stack '${TARGET_STACK}' recriada com sucesso.${NC}"
    exit 0
fi

# Coleta containers com problemas (restarting, exited, dead ou unhealthy)
PROBLEMS="$(run_on_server "
    source '$ENV_FILE'
    echo \"\$SYSTEM_PASSWORD\" | sudo -S docker ps -a --format '{{.Names}}|{{.State}}|{{.Status}}|{{.Label \"com.docker.compose.project.config_files\"}}|{{.Label \"com.docker.compose.service\"}}' | while IFS='|' read -r name state status cfg svc; do
        if [[ \"\$state\" == 'restarting' || \"\$state\" == 'exited' || \"\$state\" == 'dead' || \"\$status\" == *'unhealthy'* ]]; then
            echo \"\${name}|\${state}|\${status}|\${cfg}|\${svc}\"
        fi
    done
")"

if [ -z "$PROBLEMS" ]; then
    echo -e "${GREEN}[✔] Todos os containers estão rodando normalmente (nenhum restarting/exited/unhealthy).${NC}"
    exit 0
fi

echo -e "${YELLOW}[!] Containers com problema detectados:${NC}"
while IFS='|' read -r name state status cfg svc; do
    [ -z "$name" ] && continue
    echo -e "  - ${BOLD}${name}${NC} (${RED}${state}${NC} — ${status})"
    if [ -n "$cfg" ] && [ -n "$svc" ]; then
        echo -e "    Compose: ${CYAN}${cfg}${NC} (serviço: ${svc})"
    fi
    LAST_LOG="$(run_on_server "source '$ENV_FILE' && echo \"\$SYSTEM_PASSWORD\" | sudo -S docker logs --tail 3 '$name' 2>&1 | tr '\n' ' ' | cut -c1-180" || true)"
    if [ -n "$LAST_LOG" ]; then
        echo -e "    Log: ${LAST_LOG}"
    fi
done <<< "$PROBLEMS"

if [ "$MODE" = "status" ]; then
    echo ""
    echo -e "${CYAN}Dica:${NC} Execute com ${BOLD}--fix${NC} para recriar/reiniciar automaticamente esses containers."
    exit 0
fi

echo ""
echo -e "${CYAN}→ Iniciando recuperação automática (--fix)...${NC}"
while IFS='|' read -r name state status cfg svc; do
    [ -z "$name" ] && continue
    if [ -n "$cfg" ] && [ -n "$svc" ]; then
        # Pega o primeiro arquivo caso com.docker.compose.project.config_files tenha lista separada por vírgula
        first_cfg="${cfg%%,*}"
        echo -e "  ${YELLOW}↻${NC} Recriando serviço Compose ${BOLD}${svc}${NC} (${first_cfg})..."
        run_on_server "
            set -e
            source '$ENV_FILE'
            echo \"\$SYSTEM_PASSWORD\" | sudo -S docker compose --env-file '$ENV_FILE' -f '$first_cfg' up -d --force-recreate '$svc'
        "
    else
        echo -e "  ${YELLOW}↻${NC} Reiniciando container avulso ${BOLD}${name}${NC}..."
        run_on_server "
            set -e
            source '$ENV_FILE'
            echo \"\$SYSTEM_PASSWORD\" | sudo -S docker restart '$name'
        "
    fi
done <<< "$PROBLEMS"

echo ""
echo -e "${GREEN}${BOLD}[✔] Recuperação concluída! Verificando status atual:${NC}"
run_on_server "
    source '$ENV_FILE'
    echo \"\$SYSTEM_PASSWORD\" | sudo -S docker ps --format 'table {{.Names}}\t{{.Status}}'
" | head -n 40
