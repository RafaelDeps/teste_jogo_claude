#!/usr/bin/env bash
# Copia do jogo para medir enquanto o projeto muda. Uso: copiar.sh PASTA   (a pasta fica igual ao projeto: o que so existir nela some)
set -euo pipefail
para="${1:?diga a pasta da copia}"; r="$(cd "$(dirname "$0")/../.." && pwd)"
[ ! -e "$para" ] || [ -f "$para/project.godot" ] || { echo "$para existe e nao e uma copia do jogo"; exit 1; }
[ "$(realpath -m "$para")" != "$r" ] || { echo "essa e a pasta do projeto"; exit 1; }
mkdir -p "$para"; rsync -a --delete --exclude .git --exclude build --exclude '*.blend' --exclude docs "$r/" "$para/"
