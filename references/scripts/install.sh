#!/usr/bin/env bash
# Instala a skill maquina-de-videos no OpenCode (macOS/Linux)
set -euo pipefail
REPO="$(cd "$(dirname "$0")/../.." && pwd)"
DEST="$HOME/.config/opencode/skills/maquina-de-videos"
mkdir -p "$DEST"
cp "$REPO/SKILL.md" "$DEST/"
cp -R "$REPO/references" "$DEST/"
cp "$REPO/README.md" "$DEST/"
echo "Instalado em: $DEST"
echo "Abra o OpenCode e diga: 'instale a máquina de vídeos no meu canal'."
