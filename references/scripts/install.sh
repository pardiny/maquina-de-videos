#!/usr/bin/env bash
# Instala a Maquina de Videos e tudo que ela usa (macOS/Linux)
# Uso: bash references/scripts/install.sh        (pergunta antes de cada passo)
#      bash references/scripts/install.sh --yes  (aceita tudo)
set -uo pipefail
REPO="$(cd "$(dirname "$0")/../.." && pwd)"
DEST="$HOME/.config/opencode/skills/maquina-de-videos"
YES=0
[ "${1:-}" = "--yes" ] && YES=1

has() { command -v "$1" >/dev/null 2>&1; }

confirm() { # $1 = o que, $2 = por que
  echo ""
  echo "-> $1"
  echo "   Por que: $2"
  if [ "$YES" = 1 ]; then echo "   (aceito automaticamente por --yes)"; return 0; fi
  read -r -p "   Instalar agora? [s/N] " a || true
  case "${a:-}" in s|S|sim|y|yes) return 0;; *) return 1;; esac
}

echo "== Maquina de Videos: instalacao =="
echo "Cada passo e explicado e so roda com a sua permissao."

echo ""
echo "== 1/5 Programas base =="
if has brew; then
  has node || { confirm "Node.js" "motor do HyperFrames e dos scripts" && brew install node; }
  has ffmpeg || { confirm "ffmpeg" "converte, corta e mixa video e audio" && brew install ffmpeg; }
  has git || { confirm "git" "baixar e atualizar a skill" && brew install git; }
else
  echo "   sem brew: instale node, ffmpeg e git manualmente"
fi

echo ""
echo "== 2/5 HyperFrames =="
if has npx && confirm "HyperFrames + skills oficiais" "renderizar os videos e validar o layout"; then
  npx --yes hyperframes skills update
  npx --yes hyperframes --version
else
  echo "   pulado: HyperFrames"
fi

echo ""
echo "== 3/5 Copiar a skill =="
if confirm "Maquina de Videos em $DEST" "ficar disponivel no OpenCode"; then
  mkdir -p "$DEST"
  cp "$REPO/SKILL.md" "$REPO/README.md" "$DEST/"
  cp -R "$REPO/references" "$DEST/"
  echo "   instalada em $DEST"
else
  echo "   pulado: copiar skill"
fi

echo ""
echo "== 4/5 Agentes =="
if confirm "Criar os agentes (video-humor, documentarista, analista-canal, conferente-video)" "dividir o trabalho do canal"; then
  AGENTS="$HOME/.config/opencode/agents"
  mkdir -p "$AGENTS"
  read -r -p "   Modelo dos agentes (ex.: opencode-go/deepseek-v4.1-flash) - Enter deixa em branco: " MODELO || true
  for f in "$REPO"/references/templates/agents/*.md; do
    target="$AGENTS/$(basename "$f")"
    if [ -e "$target" ]; then echo "   ja existe: $(basename "$f")"; continue; fi
    if [ -n "${MODELO:-}" ]; then sed "s|^model:.*$|model: $MODELO|" "$f" > "$target"
    else sed "/^model:/d" "$f" > "$target"; fi
    echo "   criado: $(basename "$f")"
  done
else
  echo "   pulado: agentes"
fi

echo ""
echo "== 5/5 ElevenLabs =="
if [ -n "${ELEVENLABS_API_KEY:-}" ]; then
  echo "   chave ja definida no ambiente"
elif confirm "Configurar a chave ElevenLabs" "gerar a voz dos videos"; then
  read -r -p "   Cole a chave (sk_...) - Enter pula: " KEY || true
  if [ -n "${KEY:-}" ]; then
    RC="$HOME/.bashrc"; [ -n "${ZSH_VERSION:-}" ] && RC="$HOME/.zshrc"
    printf '\nexport ELEVENLABS_API_KEY=%s\n' "$KEY" >> "$RC"
    echo "   chave salva em $RC"
  else
    echo "   sem chave: a voz nao gera ate definir ELEVENLABS_API_KEY"
  fi
else
  echo "   pulado: chave ElevenLabs"
fi

echo ""
echo "== Pronto =="
echo "Abra o OpenCode e diga: 'instale a maquina de videos no meu canal'."
