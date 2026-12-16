# Passo 1 — Setup do workspace

## 1. Pastas

```
<workspace>\
  config.json          # respostas da entrevista
  roteiros\            # roteiros do dia (AAAA-MM-DD-doc-<slug>.md)
  episodios\           # um projeto HyperFrames por vídeo
  saida\               # MP4 finais (e saida\shorts\)
  fila\                # metadados quando o upload não puder rodar
  assets\              # trilha sonora, fontes, imagens base
  producao.log         # uma linha por evento
```

PowerShell (Windows):

```powershell
$w = "C:\Users\$env:USERNAME\Documents\meu-canal"
"config.json","roteiros","episodios","saida","fila","assets" | ForEach-Object { New-Item -ItemType Directory -Force -Path (Join-Path $w $_) } | Out-Null
```

## 2. config.json

Copie `templates/config.example.json` e preencha com a entrevista. Ele é a fonte
única de verdade: nome do canal, @, tema, voz, redes, horários e caminhos.

## 3. Dependências

O instalador (`references/scripts/install.ps1` ou `install.sh`) faz tudo automaticamente,
mas **pergunta antes de cada passo**, explicando o que instala e por quê:
checa e instala Node.js, ffmpeg e git, roda `npx hyperframes skills update` (HyperFrames +
skills oficiais `hyperframes`, `hyperframes-cli`, `hyperframes-registry`, `media-use`),
copia os agentes e pergunta a chave ElevenLabs. Use `-Yes` (Windows) ou `--yes` (mac/Linux)
só quando o cliente pedir "pode instalar tudo".

Se preferir manual:

| Ferramenta | Checagem | Instalação |
|---|---|---|
| Node.js 20+ | `node --version` | https://nodejs.org |
| ffmpeg/ffprobe | `ffmpeg -version` | `winget install Gyan.FFmpeg` |
| Git | `git --version` | https://git-scm.com |
| HyperFrames | `npx hyperframes --version` | `npx hyperframes skills update` |
| ElevenLabs | `$env:ELEVENLABS_API_KEY` | https://elevenlabs.io (chave do cliente) |
| OpenCode | `opencode --version` | https://opencode.ai |

O HyperFrames instala as skills oficiais do motor (`hyperframes`, `hyperframes-cli`,
`hyperframes-registry`, `media-use`). Não copie essas skills para o repo: rode
`npx hyperframes skills update` na máquina do cliente.

## 4. Chave ElevenLabs (nunca no repo)

Windows:

```powershell
[Environment]::SetEnvironmentVariable("ELEVENLABS_API_KEY","sk_...","User")
```

macOS/Linux: `export ELEVENLABS_API_KEY=sk_...` no `~/.bashrc`/`~/.zshrc`.

Os scripts `templates/tts.cjs` leem a chave do ambiente.

## 5. Chromium/Chrome para publicar

O upload é feito pelo navegador real do cliente (Chrome), com a extensão de navegador
do OpenCode conectada. Sem navegador conectado, a publicação cai no fallback:
MP4 + metadados em `fila\` e `UPLOAD PENDENTE` no log.

## 6. Git (opcional, mas recomendado)

```powershell
cd $w
git init
git add .
git commit -m "inicio do canal"
```

Nunca commite `config.json` com dados pessoais nem chaves: use `.gitignore`.
