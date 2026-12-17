# Máquina de Vídeos

Skill de estúdio de vídeo automático: **1 documentário por dia + 2 shorts por dia**,
100% 3D, voz IA (ElevenLabs), trilha de fundo, publicação agendada no **YouTube** e **TikTok**
pelo navegador, tudo rodando em automações (cron).

Feita para o OpenCode. Instalada, ela entrevista o dono do canal, verifica os logins,
cria os agentes e agenda o pipeline diário.

## O que ela faz

- Entrevista: nome do canal, @, tema, voz, redes, horários.
- Checa Google/YouTube (e TikTok) logados no navegador.
- Cria os subagentes: realizador, documentarista, analista do canal, conferente.
- Pipeline HyperFrames: roteiro → TTS → timeline → cenas 3D → check → frames → render → mix de áudio.
- Publica: YouTube Studio agendado + TikTok Studio com CTA para o YouTube.
- Agenda tudo: roteiro 08:30, produção 09:05, shorts 09:30/18:30, análise domingo 10:00.
- Meta de monetização (YouTube Partner Program) embutida nas decisões.

## Requisitos

O instalador cuida de quase tudo, mas **pede permissão antes de cada instalação**,
explicando o que é e por quê: ele checa e instala Node.js, ffmpeg e git (winget no
Windows, brew no macOS/Linux), instala o HyperFrames com as skills oficiais, copia os
agentes e pergunta a chave ElevenLabs. Quem não quiser responder aceite com
`-Yes` (Windows) ou `--yes` (mac/Linux). Você só precisa ter:

- OpenCode com as ferramentas de automação
- Chrome conectado ao navegador do OpenCode (para publicar)
- Conta no YouTube (e TikTok, se for postar lá)
- Chave ElevenLabs (o instalador pergunta e salva na variável de ambiente)

## Instalar

Três formas, todas sem clonar nada:

```bash
# 1) instalar a skill (rápido, global)
npx skills add https://github.com/pardiny/maquina-de-videos -g

# 2) só gerar o prompt da skill para o agente seguir agora (sem instalar)
npx skills use https://github.com/pardiny/maquina-de-videos

# 3) instalador completo: HyperFrames, agentes, chave ElevenLabs...
npx github:pardiny/maquina-de-videos
# aceitar tudo de uma vez:
npx github:pardiny/maquina-de-videos --yes
```

Ou clonando o repositório:

```powershell
# Windows (PowerShell)
git clone https://github.com/pardiny/maquina-de-videos.git
cd maquina-de-videos
powershell -ExecutionPolicy Bypass -File references\scripts\install.ps1
```

```bash
# macOS / Linux
git clone https://github.com/pardiny/maquina-de-videos.git
cd maquina-de-videos
bash references/scripts/install.sh
```

Depois, no OpenCode: peça "instale a máquina de vídeos no meu canal" (ou
`/maquina-de-videos`) e responda a entrevista.

## Uso

1. A skill pergunta: canal, @, tema, voz, redes, horários.
2. Ela verifica login no YouTube/TikTok e ferramentas.
3. Ela cria `config.json`, agentes e automações.
4. Rode o primeiro vídeo assistido; depois deixe o cron rodar.

## Estrutura

```
SKILL.md
references/
  00-entrevista.md ... 08-monetizacao.md
  templates/
    config.example.json  roteiro.json.example
    tts.cjs  timeline.cjs  audio-build.cjs
    agents/ (video-humor, documentarista, analista-canal, conferente-video)
  scripts/install.ps1  install.sh
```

## Licença

MIT. Use, modifique e comercialize à vontade, mantendo o aviso de licença.
