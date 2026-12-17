---
name: maquina-de-videos
description: >
  Máquina de vídeos automática para canais de YouTube e TikTok. Instala e configura
  um estúdio de vídeo completo: entrevista do dono do canal (nome, @, tema, redes),
  verificação de login no Google/YouTube, agentes de IA (roteirista, documentarista,
  animador, analista), pipeline HyperFrames 3D com voz ElevenLabs, trilha sonora,
  publicação agendada no YouTube e TikTok por navegador e automações diárias (cron).
  Use quando o usuário quiser criar, automatizar ou comercializar um canal de vídeos
  automático, ou instalar essa skill para outra pessoa.
version: 1.0.0
license: MIT
---

# Máquina de Vídeos

Estúdio automático de vídeo: **1 documentário longo por dia + 2 shorts por dia**,
100% 3D, narração IA, trilha de fundo, publicação agendada no YouTube e TikTok.

Quem instala essa skill ganha uma máquina como a do canal de referência. A entrevista
do Passo 0 é obrigatória: cada pessoa tem canal, tema, voz e redes diferentes.

## Arquivos da skill

| Arquivo | Para quê |
|---|---|
| `references/00-entrevista.md` | Perguntas do onboarding (nome do canal, @, tema, redes...) |
| `references/01-setup.md` | Criar workspace, config, pastas e dependências |
| `references/02-pipeline.md` | O pipeline de produção (roteiro → TTS → 3D → render → áudio) |
| `references/03-visual-3d.md` | Regras visuais: 3D total, marca, sem capítulo falado, motion |
| `references/04-voz-audio.md` | Voz ElevenLabs, cortes de silêncio, trilha, LUFS |
| `references/05-publicacao.md` | Upload YouTube + TikTok pelo navegador, agendamento, CTA |
| `references/06-automacoes.md` | Agendar tudo (cron OpenCode) |
| `references/07-agentes.md` | Criar os subagentes (roteirista, documentarista, analista...) |
| `references/08-monetizacao.md` | Meta de monetização, métricas, originalidade |
| `references/templates/` | Scripts prontos: tts.cjs, timeline.cjs, audio-build.cjs, config e agentes |
| `references/scripts/install.ps1` / `install.sh` | Instalação da skill no OpenCode |

## Permissão antes de instalar (obrigatório)

O dono do canal precisa entender cada coisa que entra na máquina dele. Antes de
qualquer instalação ou configuração, diga **o quê**, **por quê** e **o que muda**,
e pergunte se pode:

> Vou instalar o HyperFrames e as skills oficiais dele. Isso baixa o motor que
> renderiza os vídeos em MP4 e valida o layout. Pode instalar agora? [s/N]

Vale para: programas (Node, ffmpeg, git), HyperFrames, dependências npm/pip,
copiar arquivos, criar agentes, gravar chaves de API e criar automações. Se a pessoa
recusar, pule o passo, explique a consequência e siga com o resto.

## Passo 0 (SEMPRE PRIMEIRO) — Entrevista

Antes de criar qualquer coisa, leia `references/00-entrevista.md` e faça as perguntas.
Não invente: se a pessoa não respondeu, pergunte.

Resumo das perguntas mínimas:
1. Nome do canal e @ (handle).
2. Tema/nicho dos vídeos.
3. Idioma e tipo de voz (grave e calma? energética?).
4. Vai postar em outra rede além do YouTube? (TikTok, Instagram, Kwai...)
5. Quantos vídeos por dia e em que horários.
6. Chance de monetizar: já tem conta Google/YouTube? Já posta?

Depois da entrevista, **verifique o ambiente** antes de prometer automação:
- Navegador conectado (`browse status`) e **login no Google/YouTube** (abrir
  `https://studio.youtube.com` e ver se abre o painel do canal).
- Se escolher TikTok: login em `https://www.tiktok.com/tiktokstudio/upload`.
- `node`, `ffmpeg`, `python`, git e HyperFrames CLI instalados.
- Chave da ElevenLabs do cliente (nunca reaproveite a de outra pessoa).

Se algo faltar, peça ao cliente (login, chave, instalação) e só siga quando resolver.

## Passo 1 — Configurar o workspace

Siga `references/01-setup.md`:

1. Crie a pasta de trabalho do cliente, ex.:
   `C:\Users\<user>\Documents\meu-canal\` com `episodios\`, `saida\`, `roteiros\`, `fila\`.
2. Copie `references/templates/config.example.json` para `config.json` e preencha
   com as respostas da entrevista (canal, handle, tema, voz, redes, horários).
3. Guarde segredos só em variável de ambiente (`ELEVENLABS_API_KEY`), nunca no repo.

## Passo 2 — Instalar dependências

- HyperFrames (o motor de vídeo):
  `npx hyperframes skills update` e `npx hyperframes docs examples`.
- ElevenLabs: chave em `ELEVENLABS_API_KEY` (ou MCP `elevenlabs` no `opencode.json`).
- Nada de Windsor para YouTube: o upload é pelo navegador (Chrome logado).

## Passo 3 — Criar os agentes

Siga `references/07-agentes.md`. Copie os agentes de `references/templates/agents/`
para `~/.config/opencode/agents/` e ajuste o frontmatter (`model` do plano que o
cliente paga). Fixe o modelo **pago** se a conta tiver: modelo grátis estoura a cota
e a automação falha com erro 429.

Agentes do estúdio:
- `video-humor` (realizador geral: roteiro, short, edição)
- `documentarista` (documentário longo + fotos reais + fontes)
- `analista-canal` (lê métricas, decide o que produzir)
- `analista-referencias` (estuda canais parecidos e mantém o guia de estilo que todos leem)
- `conferente-video` (audita frames antes de publicar)
- `animador-bonecos`, `criador-cenarios`, `designer-bonecos`, `sincronizador-video` (produção visual e áudio)

## Passo 4 — Criar as automações

Siga `references/06-automacoes.md`. Linha do dia (horários do cliente):

```
08:30  roteiro do documentário
09:05  produção do documentário (publica no mesmo dia)
09:30  short 1  -> YouTube 12:00 + TikTok 12:00
18:30  short 2  -> YouTube 21:00 + TikTok 21:00
dom 10:00  análise semanal
```

Cada automação é um `automation.create` com trigger `cron` e um prompt que manda
o subagente ler o runbook do cliente.

## Passo 5 — Primeiro vídeo (validação)

Rode a produção uma vez de forma assistida antes de deixar sozinho. O primeiro
vídeo é o teste: confira frames, áudio, marca na tela e publicação. Só depois
deixe o cron rodar sem supervisão.

## Passo 6 — Publicar

Siga `references/05-publicacao.md`: YouTube Studio pelo navegador (agendado),
TikTok Studio com legenda + CTA para o canal do YouTube.

## Passo 7 — Medir e monetizar

Siga `references/08-monetizacao.md`. O `analista-canal` revisa toda semana e
decide o que dobrar, cortar e testar.

## Regras de ouro (nunca quebre)

1. Marca na tela é a marca do cliente. Nunca outra.
2. Capítulo é cartela visual muda. A narração nunca diz "capítulo um".
3. Vídeo 100% 3D (cenário, objetos e personagens), com movimento e textura.
4. Voz dinâmica: nenhum silêncio acima de 0,5 s; pausas de 0,2 s entre falas.
5. Trilha de fundo bem baixa (−28 a −30 dB sob a voz); mix −16 LUFS.
6. Nada de segredo no repositório: só placeholders de ambiente.
7. Nunca publique antes de conferir os frames renderizados.
8. Não invente fato, foto, número ou fonte. Lenda é dita como lenda.
