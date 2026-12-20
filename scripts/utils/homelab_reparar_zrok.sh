#!/usr/bin/env bash
# ==============================================================================
# Script: homelab_reparar_zrok.sh
# Descrição: Diagnostica e repara automaticamente os túneis públicos zrok v2
#            (shares órfãos/presos após quedas de energia e erros de rate limit
#            "the zrok service is busy"). Pode ser executado tanto no Pop!_OS
#            (via SSH) quanto diretamente no Mini PC.
# Uso:
#   ./homelab_reparar_zrok.sh [--check]
#   ./homelab_reparar_zrok.sh --repair [servico|all] [--force] [--delay <seg>]
# ==============================================================================

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
CONFIG_FILE="$REPO_ROOT/config.env"

if [[ -f "/data/config.env" ]]; then
    # shellcheck disable=SC1091
    source "/data/config.env"
elif [[ -f "$CONFIG_FILE" ]]; then
    # shellcheck disable=SC1090
    source "$CONFIG_FILE"
fi

MINI_PC_IP="${MINI_PC_IP:-192.168.0.8}"
MINI_PC_USER="${MINI_PC_USER:-umbrel}"
SSH_TARGET="${MINI_PC_USER}@${MINI_PC_IP}"

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
BOLD='\033[1m'
NC='\033[0m'

SERVICES=(
    "zrok-karteman"
    "zrok-diarios"
    "zrok-investimentos"
    "zrok-cloud"
    "zrok-jellyfin"
)

declare -A SERVICE_TO_NAME=(
    ["zrok-karteman"]="karteman-paulo"
    ["zrok-diarios"]="diarios-paulo"
    ["zrok-investimentos"]="investimentos-paulo"
    ["zrok-cloud"]="cloud-paulo"
    ["zrok-jellyfin"]="jellyfin-paulo"
)

MODE="check"
TARGET_SVC="all"
FORCE=false
DELAY_SECONDS=15

usage() {
    cat <<EOF
Uso: $(basename "$0") [OPÇÕES]

Opções:
  --check                     Apenas diagnostica containers, erros nos logs e shares órfãos (padrão).
  --repair [servico|all]      Libera shares órfãos no zrok2 e recria os túneis com escalonamento.
                              Serviços válidos: zrok-karteman, zrok-diarios, zrok-investimentos,
                              zrok-cloud, zrok-jellyfin (ou nomes curtos: karteman, diarios, etc.) ou all.
  --force                     Recria o túnel mesmo que o container já esteja em execução (Up).
  --delay <segundos>          Intervalo entre o disparo de cada túnel no reparo (padrão: ${DELAY_SECONDS}s).
  -h, --help                  Exibe esta ajuda.

Exemplos:
  $(basename "$0") --check
  $(basename "$0") --repair
  $(basename "$0") --repair karteman
  $(basename "$0") --repair all --force --delay 20
EOF
}

normalize_service() {
    local raw="$1"
    case "$raw" in
        all) echo "all" ;;
        karteman|zrok-karteman) echo "zrok-karteman" ;;
        diarios|zrok-diarios) echo "zrok-diarios" ;;
        investimentos|zrok-investimentos) echo "zrok-investimentos" ;;
        cloud|zrok-cloud) echo "zrok-cloud" ;;
        jellyfin|zrok-jellyfin) echo "zrok-jellyfin" ;;
        *)
            echo -e "${RED}[ERRO] Serviço desconhecido: '$raw'${NC}" >&2
            usage >&2
            exit 1
            ;;
    esac
}

while [[ $# -gt 0 ]]; do
    case "$1" in
        --check)
            MODE="check"
            shift
            ;;
        --repair)
            MODE="repair"
            if [[ $# -gt 1 && ! "$2" =~ ^- ]]; then
                TARGET_SVC="$(normalize_service "$2")"
                shift 2
            else
                TARGET_SVC="all"
                shift
            fi
            ;;
        --force)
            FORCE=true
            shift
            ;;
        --delay)
            if [[ $# -lt 2 || ! "$2" =~ ^[0-9]+$ ]]; then
                echo -e "${RED}[ERRO] --delay exige um número inteiro de segundos.${NC}" >&2
                exit 1
            fi
            DELAY_SECONDS="$2"
            shift 2
            ;;
        -h|--help)
            usage
            exit 0
            ;;
        *)
            echo -e "${RED}[ERRO] Opção desconhecida: '$1'${NC}" >&2
            usage >&2
            exit 1
            ;;
    esac
done

IS_LOCAL_SERVER=false
if [[ -d "/data/zrok/.zrok2" ]]; then
    IS_LOCAL_SERVER=true
fi

run_on_server() {
    local cmd="$1"
    if [[ "$IS_LOCAL_SERVER" == true ]]; then
        bash -c "source /data/config.env 2>/dev/null || true; $cmd"
    else
        ssh -o ConnectTimeout=5 "$SSH_TARGET" "source /data/config.env 2>/dev/null || true; $cmd"
    fi
}

run_docker() {
    local docker_args="$1"
    run_on_server "echo \"\$SYSTEM_PASSWORD\" | sudo -S docker $docker_args" 2>/dev/null
}

get_zrok_overview_json() {
    run_docker "run --rm -v /data/zrok/.zrok2:/home/ziggy/.zrok2 --user 1000:1000 openziti/zrok2:latest overview --json"
}

find_share_token_for_name() {
    local overview_json="$1"
    local share_name="$2"
    python3 -c '
import json, sys

target = sys.argv[1]
raw = sys.stdin.read().strip()
if not raw:
    sys.exit(0)

start = raw.find("{")
if start == -1:
    sys.exit(0)
try:
    data = json.loads(raw[start:])
except Exception:
    sys.exit(0)

tokens = set()

for item in data.get("names", []) or []:
    name = item.get("name") or ""
    url = item.get("url") or ""
    token = item.get("shareToken") or ""
    if token and (name == target or url.startswith(target + ".")):
        tokens.add(token)

for env in data.get("environments", []) or []:
    for share in env.get("shares", []) or []:
        token = share.get("shareToken") or share.get("token") or ""
        endpoints = share.get("frontendEndpoints") or []
        if token and any(target in ep for ep in endpoints):
            tokens.add(token)

for t in sorted(tokens):
    print(t)
' "$share_name" <<< "$overview_json"
}

delete_share_with_retry() {
    local token="$1"
    local max_attempts=4
    local attempt=1
    local wait_sec=5

    while (( attempt <= max_attempts )); do
        local out
        if out=$(run_on_server "echo \"\$SYSTEM_PASSWORD\" | sudo -S docker run --rm -v /data/zrok/.zrok2:/home/ziggy/.zrok2 --user 1000:1000 openziti/zrok2:latest delete share '$token' 2>&1"); then
            echo -e "    ${GREEN}✔ Share órfão '${token}' liberado com sucesso.${NC}"
            return 0
        fi

        if echo "$out" | grep -qiE "not found|shareNotFound|404"; then
            echo -e "    ${YELLOW}⚠ Share '${token}' já foi liberado na API.${NC}"
            return 0
        fi

        echo -e "    ${YELLOW}⚠ Tentativa ${attempt}/${max_attempts} falhou ao deletar '${token}' (aguardando ${wait_sec}s)...${NC}"
        sleep "$wait_sec"
        wait_sec=$((wait_sec * 2))
        attempt=$((attempt + 1))
    done

    echo -e "    ${RED}✖ Não foi possível liberar o share '${token}' após ${max_attempts} tentativas.${NC}" >&2
    return 1
}

echo -e "${BLUE}${BOLD}======================================================================${NC}"
echo -e "${BLUE}${BOLD}===        DIAGNÓSTICO E REPARO DE TÚNEIS PÚBLICOS (zrok v2)       ===${NC}"
echo -e "${BLUE}${BOLD}======================================================================${NC}"
if [[ "$IS_LOCAL_SERVER" == true ]]; then
    echo -e "Ambiente: ${CYAN}Mini PC (execução local)${NC}"
else
    echo -e "Ambiente: ${CYAN}Pop!_OS → SSH (${SSH_TARGET})${NC}"
fi
echo ""

echo -e "${CYAN}${BOLD}[1/3] Status atual dos containers zrok:${NC}"
run_docker "ps -a --filter 'name=zrok' --format '  {{.Names}}\t{{.Status}}'" || true
echo ""

echo -e "${CYAN}${BOLD}[2/3] Consultando shares registrados na conta zrok2...${NC}"
OVERVIEW_JSON="$(get_zrok_overview_json || true)"
if [[ -z "$OVERVIEW_JSON" ]]; then
    echo -e "  ${RED}✖ Não foi possível consultar 'zrok2 overview --json' no servidor.${NC}"
    exit 1
fi

for svc in "${SERVICES[@]}"; do
    name="${SERVICE_TO_NAME[$svc]}"
    status=$(run_docker "inspect -f '{{.State.Status}}' '$svc'" 2>/dev/null || echo "missing")
    token=$(find_share_token_for_name "$OVERVIEW_JSON" "$name" | head -n 1 || true)

    if [[ "$status" == "running" ]]; then
        printf "  %-22s [ \033[1;32mUP\033[0m ]     share=%-14s (%s.shares.zrok.io)\n" "$svc" "${token:--}" "$name"
    else
        printf "  %-22s [ \033[1;31m%-7s\033[0m ] share=%-14s (%s.shares.zrok.io)\n" "$svc" "${status^^}" "${token:--}" "$name"
    fi
done

if [[ "$MODE" == "check" ]]; then
    echo -e "\n${CYAN}${BOLD}[3/3] Últimos erros nos containers parados:${NC}"
    has_errors=false
    for svc in "${SERVICES[@]}"; do
        status=$(run_docker "inspect -f '{{.State.Status}}' '$svc'" 2>/dev/null || echo "missing")
        if [[ "$status" != "running" ]]; then
            has_errors=true
            echo -e "  ${YELLOW}▸ $svc ($status):${NC}"
            run_on_server "echo \"\$SYSTEM_PASSWORD\" | sudo -S docker logs --tail 3 '$svc' 2>&1" | sed 's/^/      /' || true
        fi
    done
    if [[ "$has_errors" == false ]]; then
        echo -e "  ${GREEN}✔ Todos os 5 containers zrok estão em execução.${NC}"
    else
        echo -e "\n${YELLOW}💡 Para corrigir automaticamente (liberar shares órfãos e subir os túneis), execute:${NC}"
        echo -e "   ${BOLD}./scripts/utils/homelab_reparar_zrok.sh --repair${NC}"
    fi
    exit 0
fi

echo -e "\n${CYAN}${BOLD}[3/3] Executando reparo dos túneis (alvo: ${TARGET_SVC}, delay: ${DELAY_SECONDS}s, force: ${FORCE}):${NC}"

TARGETS=()
if [[ "$TARGET_SVC" == "all" ]]; then
    TARGETS=("${SERVICES[@]}")
else
    TARGETS=("$TARGET_SVC")
fi

REPAIRED_COUNT=0
for svc in "${TARGETS[@]}"; do
    name="${SERVICE_TO_NAME[$svc]}"
    status=$(run_docker "inspect -f '{{.State.Status}}' '$svc'" 2>/dev/null || echo "missing")

    if [[ "$status" == "running" && "$FORCE" == false ]]; then
        echo -e "  ${GREEN}▸ $svc já está rodando (use --force para recriar). Pulando.${NC}"
        continue
    fi

    echo -e "\n  ${BOLD}▸ Reparando ${svc} (${name}.shares.zrok.io)...${NC}"

    # 1. Para o container atual para evitar corrida com a API
    run_on_server "cd /home/umbrel/umbrelos-scripts/compose/tunnels && echo \"\$SYSTEM_PASSWORD\" | sudo -S docker compose --env-file /data/config.env stop '$svc' >/dev/null 2>&1 || true"

    # Se o container estava rodando, o SIGTERM normalmente já libera o share.
    # Reconsulta o overview para evitar tentar deletar um share já liberado.
    current_overview="$OVERVIEW_JSON"
    if [[ "$status" == "running" ]]; then
        sleep 2
        current_overview="$(get_zrok_overview_json || echo "$OVERVIEW_JSON")"
    fi

    # 2. Libera eventuais shares órfãos presos ao nome reservado
    tokens=$(find_share_token_for_name "$current_overview" "$name" || true)
    if [[ -n "$tokens" ]]; then
        while IFS= read -r token; do
            [[ -z "$token" ]] && continue
            echo -e "    Liberando share órfão '${token}'..."
            delete_share_with_retry "$token" || true
            sleep 3
        done <<< "$tokens"
    else
        echo -e "    Nenhum share órfão encontrado para '${name}'."
    fi

    # 3. Sobe o container novamente com --env-file canônico
    echo -e "    Subindo container '${svc}'..."
    run_on_server "cd /home/umbrel/umbrelos-scripts/compose/tunnels && echo \"\$SYSTEM_PASSWORD\" | sudo -S docker compose --env-file /data/config.env up -d --force-recreate '$svc' >/dev/null 2>&1"
    REPAIRED_COUNT=$((REPAIRED_COUNT + 1))

    if (( REPAIRED_COUNT < ${#TARGETS[@]} )); then
        echo -e "    Aguardando ${DELAY_SECONDS}s de resfriamento anti-rate-limit..."
        sleep "$DELAY_SECONDS"
    fi
done

echo -e "\n${BLUE}${BOLD}======================================================================${NC}"
echo -e "${GREEN}${BOLD} Reparo concluído (${REPAIRED_COUNT} serviço(s) recriado(s))!${NC}"
echo -e "${YELLOW} Nota:${NC} Os túneis possuem escalonamento interno no boot (20s a 80s)."
echo -e "       Aguarde ~90s e valide com: ${BOLD}./scripts/utils/homelab_auditar_zrok.sh${NC}"
echo -e "${BLUE}${BOLD}======================================================================${NC}\n"
