#!/bin/bash
# ==============================================================================
# Teste Unitário: test_reparar_discos.sh
# Descrição: Valida CLI, ajuda e tratamento de argumentos de homelab_reparar_discos.sh
# ==============================================================================

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
TARGET_SCRIPT="$REPO_ROOT/scripts/utils/homelab_reparar_discos.sh"

# 1. Valida --help
help_out=$("$TARGET_SCRIPT" --help)
if ! echo "$help_out" | grep -q -- "--repair"; then
    echo "FALHA: --help não documenta --repair" >&2
    exit 1
fi

# 2. Valida erro quando --repair não recebe argumento
if "$TARGET_SCRIPT" --repair >/dev/null 2>&1; then
    echo "FALHA: --repair sem argumento deveria falhar" >&2
    exit 1
fi

# 3. Valida erro para opção desconhecida
if "$TARGET_SCRIPT" --opcao-invalida >/dev/null 2>&1; then
    echo "FALHA: opção inválida deveria falhar" >&2
    exit 1
fi

echo "PASS: test_reparar_discos.sh"
