#!/bin/bash
# ==============================================================================
# Script: homelab_reparar_discos.sh
# Descrição: Diagnostica erros ext4/I/O/read-only nos discos externos do Mini PC
#            (disk1, disk2, disk3) e executa desmontagem segura, fsck.ext4 e
#            remontagem por UUID via SSH.
# Uso:
#   ./homelab_reparar_discos.sh [--check]
#   ./homelab_reparar_discos.sh --repair <disk1|disk2|disk3|all> [--yes]
# ==============================================================================

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
CONFIG_FILE="$REPO_ROOT/config.env"

if [[ -f "$CONFIG_FILE" ]]; then
    # shellcheck disable=SC1090
    source "$CONFIG_FILE"
fi

MINI_PC_IP="${MINI_PC_IP:-192.168.0.8}"
MINI_PC_USER="${MINI_PC_USER:-umbrel}"
SSH_TARGET="${MINI_PC_USER}@${MINI_PC_IP}"

declare -A DISK_UUIDS=(
    ["disk1"]="fc0b5d7b-1706-4461-9e1e-9d3f61e7bab0"
    ["disk2"]="490440f1-8f2e-41fd-bc27-00632adec790"
    ["disk3"]="e106affb-35da-4e93-a92d-e1ef5df32bb5"
)

MODE="check"
TARGET_DISK=""
AUTO_YES=false

usage() {
    cat <<EOF
Uso: $(basename "$0") [OPÇÕES]

Opções:
  --check                   Apenas diagnostica montagem, modo (rw/ro) e erros no dmesg (padrão).
  --repair <disco|all>      Desmonta com segurança, executa fsck.ext4 -y e remonta por UUID.
                            Valores válidos: disk1, disk2, disk3, all.
  --yes                     Não solicita confirmação interativa antes de desmontar/reparar.
  -h, --help                Exibe esta ajuda.
EOF
}

while [[ $# -gt 0 ]]; do
    case "$1" in
        --check)
            MODE="check"
            shift
            ;;
        --repair)
            MODE="repair"
            TARGET_DISK="${2:-}"
            if [[ -z "$TARGET_DISK" ]]; then
                echo "Erro: --repair exige um alvo (disk1, disk2, disk3 ou all)." >&2
                exit 1
            fi
            shift 2
            ;;
        --yes|-y)
            AUTO_YES=true
            shift
            ;;
        -h|--help)
            usage
            exit 0
            ;;
        *)
            echo "Opção desconhecida: $1" >&2
            usage
            exit 1
            ;;
    esac
done

run_ssh() {
    ssh -o BatchMode=yes -o ConnectTimeout=8 "$SSH_TARGET" "$@"
}

check_disks() {
    echo "=============================================================================="
    echo "  DIAGNÓSTICO DE DISCOS EXTERNOS (Mini PC: $SSH_TARGET)"
    echo "=============================================================================="

    for disk in disk1 disk2 disk3; do
        local uuid="${DISK_UUIDS[$disk]}"
        echo ""
        echo "▶ Verificando $disk (UUID: $uuid)..."
        run_ssh "
            dev=\$(blkid -U '$uuid' 2>/dev/null || true)
            if [[ -z \"\$dev\" ]]; then
                echo '  ✖ Dispositivo não encontrado pelo UUID!'
            else
                echo \"  • Dispositivo: \$dev\"
                mnt=\$(mount | grep \"/external/$disk \" | head -n 1 || true)
                if [[ -z \"\$mnt\" ]]; then
                    echo '  ✖ Não está montado em /external/$disk'
                else
                    echo \"  • Montagem: \$mnt\"
                    if echo \"\$mnt\" | grep -q '(ro,'; then
                        echo '  ⚠ ALERTA: Sistema de arquivos montado em READ-ONLY (ro)!'
                    else
                        echo '  ✔ Montado em leitura/escrita (rw).'
                    fi
                fi
                if ls /home/umbrel/umbrel/external/$disk >/dev/null 2>&1; then
                    echo '  ✔ Leitura do diretório raiz OK.'
                else
                    echo '  ✖ Erro de I/O ou leitura ao acessar /home/umbrel/umbrel/external/$disk!'
                fi
            fi
        "
    done

    echo ""
    echo "▶ Últimos erros de disco/ext4 no dmesg:"
    run_ssh "
        source /data/config.env 2>/dev/null || true
        if [[ -n \"\${SYSTEM_PASSWORD:-}\" ]]; then
            echo \"\$SYSTEM_PASSWORD\" | sudo -S dmesg -T 2>/dev/null | grep -iE 'ext4-fs.*error|remounting filesystem read-only|i/o error, dev sd' | tail -n 15 || echo '  (nenhum erro recente encontrado)'
        else
            echo '  (SYSTEM_PASSWORD não disponível em /data/config.env para ler dmesg)'
        fi
    "
}

repair_single_disk() {
    local disk="$1"
    local uuid="${DISK_UUIDS[$disk]:-}"

    if [[ -z "$uuid" ]]; then
        echo "Erro: disco inválido '$disk'. Use disk1, disk2 ou disk3." >&2
        exit 1
    fi

    if [[ "$AUTO_YES" != true ]]; then
        read -r -p "Confirma desmontar $disk (UUID $uuid), rodar fsck.ext4 -y e remontar? [s/N] " resp
        if [[ ! "$resp" =~ ^[sSyY]$ ]]; then
            echo "Operação cancelada para $disk."
            return 0
        fi
    fi

    echo ""
    echo "▶ Reparando $disk (UUID: $uuid)..."
    run_ssh "
        source /data/config.env 2>/dev/null || true
        if [[ -z \"\${SYSTEM_PASSWORD:-}\" ]]; then
            echo 'Erro: SYSTEM_PASSWORD não encontrada em /data/config.env.' >&2
            exit 1
        fi
        dev=\$(blkid -U '$uuid' 2>/dev/null || true)
        if [[ -z \"\$dev\" ]]; then
            echo 'Erro: dispositivo não encontrado para UUID $uuid.' >&2
            exit 1
        fi
        echo \"  • Dispositivo localizado: \$dev\"
        echo \"\$SYSTEM_PASSWORD\" | sudo -S bash -c \"
            umount -l /home/umbrel/umbrel/external/$disk /mnt/root/home/umbrel/umbrel/external/$disk /data/umbrel-os/home/umbrel/umbrel/external/$disk 2>/dev/null || true
            umount '\$dev' 2>/dev/null || true
            fsck.ext4 -y '\$dev'
            rc=\\\$?
            if [[ \\\$rc -gt 1 ]]; then
                echo 'Erro: fsck.ext4 retornou código '\\\$rc >&2
                exit \\\$rc
            fi
            mount '\$dev' /home/umbrel/umbrel/external/$disk
        \"
        echo '  ✔ $disk reparado e remontado com sucesso!'
    "
}

if [[ "$MODE" == "check" ]]; then
    check_disks
else
    if [[ "$TARGET_DISK" == "all" ]]; then
        for d in disk1 disk2 disk3; do
            repair_single_disk "$d"
        done
    else
        repair_single_disk "$TARGET_DISK"
    fi
fi
