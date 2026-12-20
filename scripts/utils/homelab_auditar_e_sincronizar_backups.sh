#!/usr/bin/env bash
# ==============================================================================
# scripts/utils/homelab_auditar_e_sincronizar_backups.sh
# ------------------------------------------------------------------------------
# Auditor e Sincronizador Ativo de Backups:
#   1. Compara os backups existentes no disk3 (Mini PC) e no Pop!_OS local.
#   2. Exibe o status e integridade detalhada de:
#      - Bancos de dados: Immich (PostgreSQL), Nextcloud (PostgreSQL), Karteman.
#      - Dados brutos incrementais: Fotos/Vídeos Immich (immich_photos),
#        Documentos de Usuários Nextcloud (nextcloud_users) e Compartilhados (shared).
#   3. Identifica snapshots e dados faltantes no Pop!_OS.
#   4. Executa a sincronização segura via rsync com deduplicação (--link-dest).
#   5. Aplica estritamente a política de 7 backups: ao atingir o 8º, remove o mais antigo.
#
# Uso:
#   ./scripts/utils/homelab_auditar_e_sincronizar_backups.sh         # Auditoria + Sincronização automática
#   ./scripts/utils/homelab_auditar_e_sincronizar_backups.sh --check # Apenas audita bancos e dados sem sincronizar
#   ./scripts/utils/homelab_auditar_e_sincronizar_backups.sh --sync  # Força sincronização imediata
#   ./scripts/utils/homelab_auditar_e_sincronizar_backups.sh --auto  # Modo leve/silencioso para systemd timer no Pop!_OS
# ==============================================================================

set -euo pipefail

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
BOLD='\033[1m'
NC='\033[0m'

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
CONFIG_FILE="${SCRIPT_DIR}/config.env"
[[ -f "$CONFIG_FILE" ]] && source "$CONFIG_FILE"

SERVER_HOST="${SERVER_HOST:-192.168.0.8}"
SERVER_USER="${SERVER_USER:-umbrel}"
POPOS_HOST="${POPOS_HOST:-192.168.0.16}"
POPOS_USER="${POPOS_USER:-rezendepauloh}"
SSH_KEY="${HOME}/.ssh/id_ed25519"
RETENTION="${BACKUP_RETENTION_COUNT:-${BACKUP_RETENTION_DAYS:-7}}"
if ! [[ "$RETENTION" =~ ^[0-9]+$ ]] || [[ "$RETENTION" -lt 1 ]]; then
    RETENTION=7
fi
POPOS_BWLIMIT="${POPOS_RSYNC_BWLIMIT:-20000}"

REMOTE_DISK3_DIR="${SERVER_BACKUP_DIR:-${LOCAL_BACKUP_DIR:-/data/backups}}"
LOCAL_BACKUP_DIR="${POPOS_DEST_DIR:-/mnt/storage_930/Backups_Homelab}"

ACTION_MODE="all"
if [[ "${1:-}" == "--check" ]]; then
    ACTION_MODE="check"
elif [[ "${1:-}" == "--sync" ]]; then
    ACTION_MODE="sync"
elif [[ "${1:-}" == "--auto" ]]; then
    ACTION_MODE="auto"
fi

if [[ "$ACTION_MODE" == "auto" ]]; then
    GREEN=''
    YELLOW=''
    RED=''
    BLUE=''
    CYAN=''
    BOLD=''
    NC=''
    LOCK_FILE="${XDG_RUNTIME_DIR:-/tmp}/homelab-backup-sync.lock"
    exec 9>"$LOCK_FILE"
    if ! flock -n 9; then
        echo "[$(date)] Sincronização automática já em execução. Saindo."
        exit 0
    fi
    echo "--- Execução automática iniciada em $(date) ---"
fi

echo -e "${BLUE}${BOLD}==============================================================================${NC}"
echo -e "${BLUE}${BOLD}   AUDITORIA E SINCRONIZAÇÃO DE BACKUPS (Mini PC disk3 <-> Pop!_OS)           ${NC}"
echo -e "${BLUE}${BOLD}==============================================================================${NC}"

# Detectar se está rodando localmente no Mini PC ou no Pop!_OS
IS_LOCAL=false
if [[ "$(hostname 2>/dev/null)" == "umbrel" ]] || [[ -f "/data/umbrel-os" ]]; then
    IS_LOCAL=true
fi

# 1. Testar conectividade conforme ambiente
if [ "$IS_LOCAL" = false ]; then
    echo -e "${CYAN}ℹ Testando conexão SSH com o Mini PC (${SERVER_USER}@${SERVER_HOST})...${NC}"
    if ! ssh -i "${SSH_KEY}" -o ConnectTimeout=5 -o BatchMode=yes "${SERVER_USER}@${SERVER_HOST}" "exit 0" 2>/dev/null; then
        if [[ "$ACTION_MODE" == "auto" ]]; then
            echo -e "${YELLOW}⚠ Mini PC ${SERVER_HOST} inacessível no momento. Sincronização adiada para o próximo ciclo.${NC}"
            exit 0
        fi
        echo -e "${RED}[!] ERRO: Mini PC ${SERVER_HOST} inacessível via SSH.${NC}"
        exit 1
    fi
    echo -e "${GREEN}[✔] Conectado ao Mini PC com sucesso!${NC}\n"
else
    echo -e "${CYAN}ℹ Testando conexão SSH com o Pop!_OS (${POPOS_USER}@${POPOS_HOST})...${NC}"
    if ! ssh -i "${SSH_KEY}" -o ConnectTimeout=4 -o BatchMode=yes "${POPOS_USER}@${POPOS_HOST}" "exit 0" 2>/dev/null; then
        echo -e "${YELLOW}⚠ Atenção: Pop!_OS (${POPOS_HOST}) não respondeu via SSH (pode estar desligado ou dormindo).${NC}"
        echo -e "  A auditoria local no disk3 será executada normalmente, mas a sincronização para o Pop!_OS será ignorada se estiver inacessível.\n"
    else
        echo -e "${GREEN}[✔] Conectado ao Pop!_OS com sucesso!${NC}\n"
    fi
fi

# 2. Obter lista de backups no disk3 (ordem cronológica determinística por nome)
echo -e "${BLUE}${BOLD}[1/4] Levantando snapshots disponíveis no disk3 (Mini PC):${NC}"
if [ "$IS_LOCAL" = true ]; then
    DISK3_BACKUPS_RAW=$(find "${REMOTE_DISK3_DIR}" -maxdepth 1 -mindepth 1 -type d -name 'backup_*' -printf '%f\n' 2>/dev/null | sort -r || true)
else
    if [[ "$ACTION_MODE" == "auto" ]]; then
        # Em modo automático, considera apenas snapshots validados (.backup_complete) para não puxar parciais antigos
        DISK3_BACKUPS_RAW=$(ssh -i "${SSH_KEY}" -o BatchMode=yes "${SERVER_USER}@${SERVER_HOST}" "
            if [ -d '${REMOTE_DISK3_DIR}' ]; then
                for d in \$(find '${REMOTE_DISK3_DIR}' -maxdepth 1 -mindepth 1 -type d -name 'backup_*' -printf '%f\n' 2>/dev/null | sort -r); do
                    if [ -f '${REMOTE_DISK3_DIR}/'\"\$d\"'/.backup_complete' ]; then
                        echo \"\$d\"
                    fi
                done
            fi
        ")
    else
        DISK3_BACKUPS_RAW=$(ssh -i "${SSH_KEY}" -o BatchMode=yes "${SERVER_USER}@${SERVER_HOST}" "
            if [ -d '${REMOTE_DISK3_DIR}' ]; then
                find '${REMOTE_DISK3_DIR}' -maxdepth 1 -mindepth 1 -type d -name 'backup_*' -printf '%f\n' 2>/dev/null | sort -r || true
            fi
        ")
    fi
fi

mapfile -t REMOTE_LIST < <(echo "$DISK3_BACKUPS_RAW" | grep '^backup_' || true)
TOTAL_REMOTE=${#REMOTE_LIST[@]}

if [ "$TOTAL_REMOTE" -eq 0 ]; then
    if [[ "$ACTION_MODE" == "auto" ]]; then
        echo -e "  ${YELLOW}⚠ Nenhum snapshot validado (.backup_complete) localizado no disk3 ainda.${NC}"
    else
        echo -e "  ${YELLOW}⚠ Nenhum diretório 'backup_*' localizado no disk3!${NC}"
    fi
else
    echo -e "  Encontrados ${BOLD}${TOTAL_REMOTE}${NC} snapshot(s) no disk3:"
    for b in "${REMOTE_LIST[@]}"; do
        echo -e "    📁 ${CYAN}${b}${NC}"
    done
fi

# 3. Obter lista de backups no Pop!_OS (ordem cronológica determinística por nome)
echo -e "\n${BLUE}${BOLD}[2/4] Levantando snapshots armazenados localmente no Pop!_OS:${NC}"
if [ "$IS_LOCAL" = false ]; then
    mkdir -p "${LOCAL_BACKUP_DIR}"
    mapfile -t LOCAL_LIST < <(find "${LOCAL_BACKUP_DIR}" -maxdepth 1 -mindepth 1 -type d -name 'backup_*' -printf '%f\n' 2>/dev/null | sort -r || true)
else
    LOCAL_RAW=$(ssh -i "${SSH_KEY}" -o ConnectTimeout=3 -o BatchMode=yes "${POPOS_USER}@${POPOS_HOST}" "find '${LOCAL_BACKUP_DIR}' -maxdepth 1 -mindepth 1 -type d -name 'backup_*' -printf '%f\n' 2>/dev/null | sort -r" 2>/dev/null || true)
    mapfile -t LOCAL_LIST < <(echo "$LOCAL_RAW" | grep '^backup_' || true)
fi
TOTAL_LOCAL=${#LOCAL_LIST[@]}

if [ "$TOTAL_LOCAL" -eq 0 ]; then
    echo -e "  ${YELLOW}⚠ Nenhum snapshot local localizado em ${LOCAL_BACKUP_DIR}!${NC}"
else
    echo -e "  Encontrados ${BOLD}${TOTAL_LOCAL}${NC} snapshot(s) no Pop!_OS:"
    for b in "${LOCAL_LIST[@]}"; do
        echo -e "    💾 ${GREEN}${b}${NC}"
    done
fi

# 4. Auditoria de Integridade: Bancos de Dados E Dados Brutos (Immich & Nextcloud)
LATEST_DISK3="${REMOTE_LIST[0]:-}"
if [ -n "$LATEST_DISK3" ] && [[ "$ACTION_MODE" != "auto" ]]; then
    echo -e "\n${BLUE}${BOLD}[3/4] Auditoria Detalhada do Snapshot Mais Recente (${LATEST_DISK3}):${NC}"
    
    AUDIT_SCRIPT='
        source /data/config.env 2>/dev/null || true
        SNAP_DIR="'"${REMOTE_DISK3_DIR}/${LATEST_DISK3}"'"
        echo "---BANCOS---"
        if [ -d "$SNAP_DIR/databases" ]; then
            for f in "$SNAP_DIR/databases"/*; do
                if [ -f "$f" ]; then
                    echo "$(basename "$f")|$(du -h "$f" | cut -f1)"
                fi
            done
        fi
        echo "---DADOS---"
        for item in immich_photos nextcloud_users shared custom_stacks configs; do
            if [ -d "$SNAP_DIR/$item" ]; then
                sz=$(du -sh "$SNAP_DIR/$item" 2>/dev/null | cut -f1)
                echo "$item|$sz|PRESENTE"
            else
                echo "$item|0|AUSENTE"
            fi
        done
        echo "---ORIGEM_DISK2---"
        echo "disk2_immich|$(df -h /home/umbrel/umbrel/external/disk2 2>/dev/null | awk "NR==2 {print \$3}")"
        echo "disk2_nextcloud|$(du -sh /home/umbrel/umbrel/external/disk2/users 2>/dev/null | cut -f1)"
        echo "disk2_shared|$(du -sh /home/umbrel/umbrel/external/disk2/shared 2>/dev/null | cut -f1)"
    '

    if [ "$IS_LOCAL" = true ]; then
        AUDIT_OUTPUT=$(echo "${SYSTEM_PASSWORD:-}" | sudo -S bash -c "$AUDIT_SCRIPT" 2>/dev/null)
    else
        AUDIT_OUTPUT=$(ssh -i "${SSH_KEY}" "${SERVER_USER}@${SERVER_HOST}" "
            source /data/config.env 2>/dev/null || true
            echo \"\$SYSTEM_PASSWORD\" | sudo -S bash -c '$AUDIT_SCRIPT' 2>/dev/null
        ")
    fi

    CURRENT_SECTION=""
    echo -e "  ${BOLD}A. Dumps SQL de Bancos de Dados:${NC}"
    while IFS='|' read -r col1 col2 col3; do
        if [[ "$col1" == "---BANCOS---" ]]; then
            CURRENT_SECTION="bancos"
            continue
        elif [[ "$col1" == "---DADOS---" ]]; then
            CURRENT_SECTION="dados"
            echo -e "\n  ${BOLD}B. Dados de Usuário e Mídia (Backups Incrementais):${NC}"
            continue
        elif [[ "$col1" == "---ORIGEM_DISK2---" ]]; then
            CURRENT_SECTION="origem"
            echo -e "\n  ${BOLD}C. Comparativo com Dados Ativos no disk2 (Produção):${NC}"
            continue
        fi

        if [[ "$CURRENT_SECTION" == "bancos" && -n "$col1" ]]; then
            if [[ "$col1" == *"immich"* ]]; then
                echo -e "    ✔ Immich DB (${BOLD}${col1}${NC}): ${GREEN}${col2}${NC}"
            elif [[ "$col1" == *"nextcloud"* ]]; then
                echo -e "    ✔ Nextcloud DB (${BOLD}${col1}${NC}): ${GREEN}${col2}${NC}"
            elif [[ "$col1" == *"homeassistant"* ]]; then
                echo -e "    ✔ Home Assistant DB (${BOLD}${col1}${NC}): ${GREEN}${col2}${NC}"
            elif [[ "$col1" == *"karteman"* ]]; then
                echo -e "    ✔ Karteman DB (${BOLD}${col1}${NC}): ${GREEN}${col2}${NC}"
            elif [[ "$col1" == *"investimentos"* ]]; then
                echo -e "    ✔ Paulo Investimentos DB (${BOLD}${col1}${NC}): ${GREEN}${col2}${NC}"
            elif [[ "$col1" == *"diarios"* ]]; then
                echo -e "    ✔ Verifica Diários DB (${BOLD}${col1}${NC}): ${GREEN}${col2}${NC}"
            else
                echo -e "    ✔ Banco (${BOLD}${col1}${NC}): ${GREEN}${col2}${NC}"
            fi
        elif [[ "$CURRENT_SECTION" == "dados" && -n "$col1" ]]; then
            item_name="$col1"
            item_size="$col2"
            item_status="${col3:-}"
            if [[ "$item_status" == "PRESENTE" ]]; then
                case "$item_name" in
                    immich_photos)
                        echo -e "    ✔ [OK] Fotos & Vídeos Immich (${BOLD}immich_photos/${NC}): ${GREEN}${item_size}${NC}"
                        ;;
                    nextcloud_users)
                        echo -e "    ✔ [OK] Arquivos Nextcloud (${BOLD}nextcloud_users/${NC}): ${GREEN}${item_size}${NC}"
                        ;;
                    shared)
                        echo -e "    ✔ [OK] Compartilhamentos Samba (${BOLD}shared/${NC}): ${GREEN}${item_size}${NC}"
                        ;;
                    custom_stacks)
                        echo -e "    ✔ [OK] Stacks Docker Customizadas (${BOLD}custom_stacks/${NC}): ${GREEN}${item_size}${NC}"
                        ;;
                    configs)
                        echo -e "    ✔ [OK] Configurações de Apps (${BOLD}configs/${NC}): ${GREEN}${item_size}${NC}"
                        ;;
                esac
            else
                echo -e "    ${RED}✖ [FALTA] ${item_name} NÃO encontrado no snapshot!${NC}"
            fi
        elif [[ "$CURRENT_SECTION" == "origem" && -n "$col1" ]]; then
            case "$col1" in
                disk2_immich)
                    echo -e "    • Tamanho ativo Immich no disk2: ${CYAN}${col2}${NC}"
                    ;;
                disk2_nextcloud)
                    echo -e "    • Tamanho ativo Nextcloud no disk2: ${CYAN}${col2}${NC}"
                    ;;
                disk2_shared)
                    echo -e "    • Tamanho ativo Shared no disk2: ${CYAN}${col2}${NC}"
                    ;;
            esac
        fi
    done <<< "$AUDIT_OUTPUT"
fi

# 5. Identificar Snapshots Faltantes no Pop!_OS
declare -a MISSING_LOCAL=()
for rb in "${REMOTE_LIST[@]}"; do
    found=false
    for lb in "${LOCAL_LIST[@]}"; do
        if [[ "$rb" == "$lb" ]]; then
            found=true
            break
        fi
    done
    if [ "$found" = false ]; then
        MISSING_LOCAL+=("$rb")
    fi
done

TOTAL_MISSING=${#MISSING_LOCAL[@]}

echo -e "\n${BLUE}${BOLD}[4/4] Diagnóstico de Sincronização:${NC}"
if [ "$TOTAL_MISSING" -eq 0 ]; then
    echo -e "  ${GREEN}✔ Todos os snapshots do disk3 já estão sincronizados no seu Pop!_OS!${NC}"
else
    echo -e "  ${YELLOW}⚠ Existem ${BOLD}${TOTAL_MISSING}${NC} snapshot(s) no disk3 que AINDA NÃO estão no Pop!_OS:${NC}"
    for mb in "${MISSING_LOCAL[@]}"; do
        echo -e "    ➡ ${BOLD}${mb}${NC}"
    done
fi

if [[ "$ACTION_MODE" == "check" ]]; then
    echo -e "\n${CYAN}Modo verificação concluído. Nenhuma transferência foi executada.${NC}"
    exit 0
fi

# 6. Sincronização Puxando do Mini PC para o Pop!_OS (ou empurrando do Mini PC para o Pop!_OS)
if [ "$TOTAL_MISSING" -gt 0 ]; then
    echo -e "\n${BOLD}${YELLOW}Iniciando sincronização leve (nice/ionice + bwlimit=${POPOS_BWLIMIT} KB/s) para o Pop!_OS via rsync...${NC}"

    RSYNC_UI_ARGS=(-a --delete "--bwlimit=${POPOS_BWLIMIT}")
    if [[ "$ACTION_MODE" != "auto" ]]; then
        RSYNC_UI_ARGS+=(--progress)
    fi

    # Processar do mais antigo para o mais recente para preservar cadeias de hardlink
    for (( idx=${#MISSING_LOCAL[@]}-1 ; idx>=0 ; idx-- )) ; do
        target_snap="${MISSING_LOCAL[idx]}"
        echo -e "\n${CYAN}==> Sincronizando: ${BOLD}${target_snap}${NC}..."
        
        if [ "$IS_LOCAL" = false ]; then
            # Rodando no Pop!_OS: Puxa do Mini PC com staging atômico
            PREV_LOCAL=$(find "${LOCAL_BACKUP_DIR}" -maxdepth 1 -mindepth 1 -type d -name 'backup_*' -printf '%f\n' 2>/dev/null | grep -v "^${target_snap}$" | sort -r | head -n 1 || true)
            LINK_DEST_ARGS=()
            if [ -n "$PREV_LOCAL" ] && [ -d "${LOCAL_BACKUP_DIR}/${PREV_LOCAL}" ]; then
                echo -e "    Deduplicação ativada via hardlinks com: ${BOLD}${PREV_LOCAL}${NC}"
                LINK_DEST_ARGS=("--link-dest=${LOCAL_BACKUP_DIR}/${PREV_LOCAL}")
            fi

            STAGE_LOCAL="${LOCAL_BACKUP_DIR}/.inprogress_${target_snap}"
            FINAL_LOCAL="${LOCAL_BACKUP_DIR}/${target_snap}"
            mkdir -p "${STAGE_LOCAL}"

            rc=0
            nice -n 19 ionice -c3 rsync "${RSYNC_UI_ARGS[@]}" \
                --exclude="*.mongodb*" --exclude="diagnostic.data*" --exclude="journal*" \
                "${LINK_DEST_ARGS[@]}" \
                --rsync-path="sudo /usr/bin/rsync" \
                -e "ssh -i ${SSH_KEY} -o BatchMode=yes" \
                "${SERVER_USER}@${SERVER_HOST}:${REMOTE_DISK3_DIR}/${target_snap}/" \
                "${STAGE_LOCAL}/" || rc=$?

            if [[ "$rc" -ne 0 && "$rc" -ne 24 ]]; then
                echo -e "    ${RED}✖ Falha na sincronização do snapshot ${target_snap} (código ${rc})!${NC}"
                exit 1
            fi
            touch "${STAGE_LOCAL}/.backup_complete"
            mv "${STAGE_LOCAL}" "${FINAL_LOCAL}"
        else
            # Rodando no Mini PC: Empurra para o Pop!_OS com staging atômico
            STAGE_REMOTE="${LOCAL_BACKUP_DIR}/.inprogress_${target_snap}"
            FINAL_REMOTE="${LOCAL_BACKUP_DIR}/${target_snap}"
            ssh -i "${SSH_KEY}" -o BatchMode=yes "${POPOS_USER}@${POPOS_HOST}" "mkdir -p '${STAGE_REMOTE}'"
            
            PREV_REMOTE=$(ssh -i "${SSH_KEY}" -o BatchMode=yes "${POPOS_USER}@${POPOS_HOST}" \
                "find '${LOCAL_BACKUP_DIR}' -maxdepth 1 -mindepth 1 -type d -name 'backup_*' -printf '%f\n' 2>/dev/null | grep -v '^${target_snap}$' | sort -r | head -n 1" || true)
            LINK_DEST_ARGS=()
            if [ -n "$PREV_REMOTE" ]; then
                echo -e "    Deduplicação remota ativada via hardlinks com: ${BOLD}${PREV_REMOTE}${NC}"
                LINK_DEST_ARGS=("--link-dest=${LOCAL_BACKUP_DIR}/${PREV_REMOTE}")
            fi

            rc=0
            echo "${SYSTEM_PASSWORD:-}" | sudo -S nice -n 19 ionice -c3 rsync "${RSYNC_UI_ARGS[@]}" \
                --exclude="*.mongodb*" --exclude="diagnostic.data*" --exclude="journal*" \
                "${LINK_DEST_ARGS[@]}" \
                -e "ssh -i ${SSH_KEY} -o BatchMode=yes" \
                "${REMOTE_DISK3_DIR}/${target_snap}/" \
                "${POPOS_USER}@${POPOS_HOST}:${STAGE_REMOTE}/" || rc=$?

            if [[ "$rc" -ne 0 && "$rc" -ne 24 ]]; then
                echo -e "    ${RED}✖ Falha na sincronização do snapshot ${target_snap} (código ${rc})!${NC}"
                exit 1
            fi
            ssh -i "${SSH_KEY}" -o BatchMode=yes "${POPOS_USER}@${POPOS_HOST}" \
                "touch '${STAGE_REMOTE}/.backup_complete' && mv '${STAGE_REMOTE}' '${FINAL_REMOTE}'"
        fi

        echo -e "    ${GREEN}✔ Snapshot ${target_snap} sincronizado com sucesso no Pop!_OS!${NC}"
    done
fi

# 7. Política Estrita de Retenção (Mantém os N mais recentes; o N+1 é eliminado)
echo -e "\n${BLUE}${BOLD}Aplicando política de retenção estrita (${RETENTION} backups mantidos):${NC}"

# No Pop!_OS:
if [ "$IS_LOCAL" = false ]; then
    mapfile -t UPDATED_LOCAL < <(find "${LOCAL_BACKUP_DIR}" -maxdepth 1 -mindepth 1 -type d -name 'backup_*' -printf '%f\n' 2>/dev/null | sort -r || true)
    LOCAL_COUNT=${#UPDATED_LOCAL[@]}

    if [ "$LOCAL_COUNT" -gt "$RETENTION" ]; then
        EXCESS=$((LOCAL_COUNT - RETENTION))
        echo -e "  ${YELLOW}➡ Pop!_OS possui ${LOCAL_COUNT} backups (limite: ${RETENTION}). Excluindo ${EXCESS} mais antigo(s)...${NC}"
        for (( i=RETENTION; i<LOCAL_COUNT; i++ )); do
            old_dir="${UPDATED_LOCAL[i]}"
            if [ -n "$old_dir" ] && [ -d "${LOCAL_BACKUP_DIR}/${old_dir}" ]; then
                echo -e "     🗑 Removendo localmente: ${BOLD}${old_dir}${NC}"
                nice -n 19 ionice -c3 rm -rf "${LOCAL_BACKUP_DIR}/${old_dir}"
            fi
        done
    else
        echo -e "  ✔ Pop!_OS dentro da cota de retenção (${LOCAL_COUNT}/${RETENTION})."
    fi
else
    ssh -i "${SSH_KEY}" -o ConnectTimeout=3 -o BatchMode=yes "${POPOS_USER}@${POPOS_HOST}" "
        [ -d '${LOCAL_BACKUP_DIR}' ] || exit 0
        UPDATED=\$(find '${LOCAL_BACKUP_DIR}' -maxdepth 1 -mindepth 1 -type d -name 'backup_*' -printf '%f\n' 2>/dev/null | sort -r || true)
        LCOUNT=\$(echo \"\$UPDATED\" | grep -c '^backup_' || true)
        RET='${RETENTION}'
        if [ \"\$LCOUNT\" -gt \"\$RET\" ]; then
            echo \"  ➡ Pop!_OS possui \$LCOUNT backups. Removendo excedentes antigos...\"
            echo \"\$UPDATED\" | tail -n +\"\$((RET + 1))\" | while read -r ob; do
                [ -n \"\$ob\" ] && nice -n 19 ionice -c3 rm -rf \"${LOCAL_BACKUP_DIR}/\$ob\"
            done
        fi
    " 2>/dev/null || true
fi

# No Mini PC (disk3):
CLEANUP_DISK3_SCRIPT='
    source /data/config.env 2>/dev/null || true
    [ -d "'"${REMOTE_DISK3_DIR}"'" ] || exit 0
    BACKUPS=$(find "'"${REMOTE_DISK3_DIR}"'" -maxdepth 1 -mindepth 1 -type d -name "backup_*" -printf "%f\n" 2>/dev/null | sort -r || true)
    COUNT=$(echo "$BACKUPS" | grep -c "^backup_" || true)
    RET="'"${RETENTION}"'"
    if [ "$COUNT" -gt "$RET" ]; then
        echo "  ➡ disk3 possui $COUNT backups. Removendo excedentes antigos..."
        echo "$BACKUPS" | tail -n +"$((RET + 1))" | while read -r ob; do
            if [ -n "$ob" ] && [ -d "'"${REMOTE_DISK3_DIR}"'/$ob" ]; then
                echo "     🗑 Removendo disk3: $ob"
                nice -n 19 ionice -c3 rm -rf "'"${REMOTE_DISK3_DIR}"'/$ob"
            fi
        done
    else
        echo "  ✔ disk3 dentro da cota de retenção ($COUNT/$RET)."
    fi
'

if [ "$IS_LOCAL" = true ]; then
    echo "${SYSTEM_PASSWORD:-}" | sudo -S bash -c "$CLEANUP_DISK3_SCRIPT"
else
    ssh -i "${SSH_KEY}" "${SERVER_USER}@${SERVER_HOST}" "
        source /data/config.env 2>/dev/null || true
        echo \"\$SYSTEM_PASSWORD\" | sudo -S bash -c '$CLEANUP_DISK3_SCRIPT'
    "
fi

echo -e "\n${GREEN}${BOLD}==============================================================================${NC}"
echo -e "${GREEN}${BOLD}✔ PROCESSO DE AUDITORIA E SINCRONIZAÇÃO CONCLUÍDO COM SUCESSO!                 ${NC}"
echo -e "${GREEN}${BOLD}==============================================================================${NC}\n"
