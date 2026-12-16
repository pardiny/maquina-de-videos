#!/usr/bin/env bash
# Instala a Maquina de Videos e TUDO que ela usa (macOS/Linux)
set -euo pipefail
REPO="$(cd "$(dirname "$0")/../.." && pwd)"
DEST="$HOME/.config/opencode/skills/maquina-de-videos"

has() { command -v "$1" >/dev/null 2>&1; }

echo "== 1/6 Programas base =="
if has brew; then
  has node || brew install node
  has ffmpeg || brew install ffmpeg
  has git || brew install git
else
  echo "  sem brew: instale node, ffmpeg e git manualmente"
fi
has node && echo "  node $(node -v)"
has ffmpeg && echo "  ffmpeg ok"

echo "== 2/6 HyperFrames (CLI + skills oficiais) =="
if has npx; then
  npx --yes hyperframes skills update
  npx --yes hyperframes --version
fi

echo "== 3/6 Copiar a skill =="
mkdir -p "$DEST"
cp "$REPO/SKILL.md" "$REPO/README.md" "$DEST/"
cp -R "$REPO/references" "$DEST/"
echo "  instalada em $DEST"

echo "== 4/6 Agentes =="
AGENTS="$HOME/.config/opencode/agents"
mkdir -p "$AGENTS"
read -r -p "Modelo dos agentes (ex.: opencode-go/deepseek-v4.1-flash) - Enter pula: " MODELO || true
for f in "$REPO"/references/templates/agents/*.md; do
  target="$AGENTS/$(basename "$f")"
  if [ -e "$target" ]; then echo "  ja existe: $(basename "$f")"; continue; fi
  if [ -n "${MODELO:-}" ]; then
    sed "s|^model:.*$|model: $MODELO|" "$f" > "$target"
  else
    sed "/^model:/d" "$f" > "$target"
  fi
  echo "  criado: $(basename "$f")"
done

echo "== 5/6 ElevenLabs =="
if [ -n "${ELEVENLABS_API_KEY:-}" ]; then
  echo "  chave ja definida no ambiente"
else
  read -r -p "Sua chave ElevenLabs (sk_...) - Enter pula: " KEY || true
  if [ -n "${KEY:-}" ]; then
    RC="$HOME/.bashrc"; [ -n "${ZSH_VERSION:-}" ] && RC="$HOME/.zshrc"
    printf '\nexport ELEVENLABS_API_KEY=%s\n' "$KEY" >> "$RC"
    echo "  chave salva em $RC"
  else
    echo "  sem chave: a voz nao vai gerar ate definir ELEVENLABS_API_KEY"
  fi
fi

echo "== 6/6 Pronto =="
echo "  Abra o OpenCode e diga: 'instale a maquina de videos no meu canal'."
