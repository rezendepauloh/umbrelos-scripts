#!/usr/bin/env bash
# ==============================================================================
# check-docs-i18n.sh — Verificação de Paridade Bilíngue da Documentação (EN <-> PT-BR)
# ==============================================================================
# Garante que todo arquivo .md em inglês (README.md, Docs/**/*.md, tests/README.md,
# config/ssl/README.md) possua seu respectivo par .pt-BR.md (e vice-versa), além de
# validar a presença do seletor de idioma no topo de cada par.
# ==============================================================================

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ERRORS=0
CHECKED=0

check_pair() {
    local en_file="$1"
    local pt_file="$2"
    local rel_en="${en_file#"$ROOT_DIR/"}"
    local rel_pt="${pt_file#"$ROOT_DIR/"}"

    if [[ ! -f "$en_file" ]]; then
        echo "✖ FAIL: Falta versão em inglês para: $rel_pt (esperado: $rel_en)" >&2
        ERRORS=$((ERRORS + 1))
        return
    fi

    if [[ ! -f "$pt_file" ]]; then
        echo "✖ FAIL: Falta versão em português (.pt-BR.md) para: $rel_en (esperado: $rel_pt)" >&2
        ERRORS=$((ERRORS + 1))
        return
    fi

    local base_en
    local base_pt
    base_en="$(basename "$en_file")"
    base_pt="$(basename "$pt_file")"

    if ! head -n 5 "$en_file" | grep -qF "($base_pt)"; then
        echo "✖ FAIL: Seletor de idioma ausente no topo de $rel_en (esperado link para $base_pt)" >&2
        ERRORS=$((ERRORS + 1))
    fi

    if ! head -n 5 "$pt_file" | grep -qF "($base_en)"; then
        echo "✖ FAIL: Seletor de idioma ausente no topo de $rel_pt (esperado link para $base_en)" >&2
        ERRORS=$((ERRORS + 1))
    fi

    CHECKED=$((CHECKED + 1))
}

# 1. READMEs principais e auxiliares
check_pair "$ROOT_DIR/README.md" "$ROOT_DIR/README.pt-BR.md"
check_pair "$ROOT_DIR/tests/README.md" "$ROOT_DIR/tests/README.pt-BR.md"
check_pair "$ROOT_DIR/config/ssl/README.md" "$ROOT_DIR/config/ssl/README.pt-BR.md"

# 2. Todos os arquivos .md em inglês dentro de Docs/ devem ter .pt-BR.md
while IFS= read -r -d '' en_file; do
    pt_file="${en_file%.md}.pt-BR.md"
    check_pair "$en_file" "$pt_file"
done < <(find "$ROOT_DIR/Docs" -type f -name '*.md' ! -name '*.pt-BR.md' -print0 | sort -z)

# 3. Todos os arquivos .pt-BR.md dentro de Docs/ devem ter .md em inglês
while IFS= read -r -d '' pt_file; do
    en_file="${pt_file%.pt-BR.md}.md"
    if [[ ! -f "$en_file" ]]; then
        rel_pt="${pt_file#"$ROOT_DIR/"}"
        rel_en="${en_file#"$ROOT_DIR/"}"
        echo "✖ FAIL: Arquivo .pt-BR.md órfão sem versão em inglês: $rel_pt (esperado: $rel_en)" >&2
        ERRORS=$((ERRORS + 1))
    fi
done < <(find "$ROOT_DIR/Docs" -type f -name '*.pt-BR.md' -print0 | sort -z)

if [[ "$ERRORS" -gt 0 ]]; then
    echo "✖ Verificação bilíngue falhou com $ERRORS erro(s) ($CHECKED pares verificados)." >&2
    exit 1
fi

echo "✔ Verificação bilíngue (EN <-> PT-BR) aprovada: $CHECKED pares sincronizados."
exit 0
