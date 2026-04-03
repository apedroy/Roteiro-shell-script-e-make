#!/bin/bash

set -euo pipefail

DRY_RUN=false
movidos=0

# =========================
# Verificar modo dry-run
# =========================
if [[ "${1:-}" == "--dry-run" ]]; then
    DRY_RUN=true
    echo "[INFO] Modo DRY-RUN ativado (nenhum arquivo será movido)"
fi

# =========================
# Função: criar diretório
# =========================
criar_dir() {
    if [[ ! -d "$1" ]]; then
        echo "[CRIANDO] $1"
        $DRY_RUN || mkdir -p "$1"
    else
        echo "[OK] Pasta já existe: $1"
    fi
}

# =========================
# Função: mover arquivos
# =========================
mover() {
    origem="$1"
    destino="$2"

    for file in $origem; do
        [[ -e "$file" ]] || continue

        # não mover o próprio script
        [[ "$file" == "organizador.sh" ]] && continue

        nome=$(basename "$file")

        if [[ -e "$destino/$nome" ]]; then
            base="${nome%.*}"
            ext="${nome##*.}"
            novo_nome="${base}2.${ext}"

            echo "[RENAME] $nome → $novo_nome"
            $DRY_RUN || mv "$file" "$destino/$novo_nome"
        else
            echo "[MOVE] $nome → $destino/"
            $DRY_RUN || { mv "$file" "$destino/" && ((movidos++)); }
        fi
    done
}

# =========================
# Criar diretórios
# =========================
criar_dir tb
criar_dir src
criar_dir include
criar_dir scripts
criar_dir docs

# =========================
# Regras de organização
# =========================

# Testbenches
mover "*_tb.v" tb
mover "*test*.v" tb

# Arquivos .v (exceto tb)
for file in *.v; do
    [[ "$file" == *_tb.v || "$file" == *test* ]] && continue
    [[ -e "$file" ]] && mover "$file" src
done

# Includes
mover "*.vh" include

# Scripts
mover "*.tcl" scripts
mover "*.do" scripts
mover "*.sh" scripts

# Documentação
mover "*.md" docs
mover "*.txt" docs

# =========================
# Final
# =========================
echo "[OK] Organização concluída: $movidos arquivos movidos"
