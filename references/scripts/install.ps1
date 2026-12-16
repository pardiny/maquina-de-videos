# Instala a Maquina de Videos e tudo que ela usa (Windows)
# Uso: powershell -ExecutionPolicy Bypass -File references\scripts\install.ps1
#      ... -Yes  (aceita tudo sem perguntar)
param([switch]$Yes)
$ErrorActionPreference = "Continue"
$repo = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$dest = Join-Path $HOME ".config\opencode\skills\maquina-de-videos"

function Has($cmd) { return [bool](Get-Command $cmd -ErrorAction SilentlyContinue) }

# Mostra o que vai instalar, por que, e pede permissão.
function Confirm($what, $why) {
  Write-Host ""
  Write-Host "-> $what"
  Write-Host "   Por que: $why"
  if ($Yes) { Write-Host "   (aceito automaticamente por -Yes)"; return $true }
  $a = Read-Host "   Instalar agora? [s/N]"
  return ($a -match '^(s|sim|y|yes)$')
}

function Try-Winget($id, $what, $why) {
  if (-not (Has "winget")) {
    Write-Host "   winget nao encontrado: instale '$what' manualmente."
    return
  }
  if (-not (Confirm $what $why)) { Write-Host "   pulado: $what"; return }
  Write-Host "   instalando $id via winget..."
  winget install --id $id --exact --accept-source-agreements --accept-package-agreements --silent 2>&1 | Out-Null
  $env:Path = [System.Environment]::GetEnvironmentVariable("Path","Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path","User")
}

Write-Host "== Maquina de Videos: instalacao =="
Write-Host "Cada passo é explicado e só roda com a sua permissão."

Write-Host ""
Write-Host "== 1/5 Programas base =="
if (-not (Has "node")) {
  Try-Winget "OpenJS.NodeJS.LTS" "Node.js" "motor que roda o HyperFrames e os scripts de video/audio"
} else { Write-Host "   node ja instalado" }
if (-not (Has "ffmpeg")) {
  Try-Winget "Gyan.FFmpeg" "ffmpeg" "converte, corta e mixa video e audio (render, shorts, trilha)"
} else { Write-Host "   ffmpeg ja instalado" }
if (-not (Has "git")) {
  Try-Winget "Git.Git" "git" "baixar e atualizar a skill pelo GitHub"
} else { Write-Host "   git ja instalado" }

Write-Host ""
Write-Host "== 2/5 HyperFrames =="
Write-Host "-> HyperFrames + skills oficiais (hyperframes, hyperframes-cli, hyperframes-registry, media-use)"
Write-Host "   Por que: é o motor que transforma HTML/CSS/GSAP em MP4 1080p e valida o layout."
if ((Has "npx") -and (Confirm "HyperFrames e suas skills oficiais" "renderizar os videos e usar o pipeline validado")) {
  npx.cmd --yes hyperframes skills update
  npx.cmd --yes hyperframes --version
} elseif (-not (Has "npx")) {
  Write-Host "   npx nao disponivel: instale o Node primeiro."
} else { Write-Host "   pulado: HyperFrames" }

Write-Host ""
Write-Host "== 3/5 Copiar a skill =="
Write-Host "-> Maquina de Videos em $dest"
Write-Host "   Por que: é o manual que o OpenCode lê para montar seu canal (entrevista, agentes, automações)."
if (Confirm "Copiar a skill para o OpenCode" "ficar disponível como /maquina-de-videos") {
  New-Item -ItemType Directory -Force -Path $dest | Out-Null
  Copy-Item "$repo\SKILL.md" $dest -Force
  Copy-Item "$repo\references" (Join-Path $dest "references") -Recurse -Force
  Copy-Item "$repo\README.md" $dest -Force
  Write-Host "   instalada em $dest"
} else { Write-Host "   pulado: copiar skill" }

Write-Host ""
Write-Host "== 4/5 Agentes =="
Write-Host "-> Agentes: video-humor, documentarista, analista-canal, conferente-video"
Write-Host "   Por que: cada um cuida de uma parte (roteiro, doc, análise, revisão)."
if (Confirm "Criar os agentes no OpenCode" "dividir o trabalho do canal entre subagentes") {
  $agents = Join-Path $HOME ".config\opencode\agents"
  New-Item -ItemType Directory -Force -Path $agents | Out-Null
  $modelo = Read-Host "   Modelo dos agentes (ex.: opencode-go/deepseek-v4.1-flash) - Enter deixa em branco"
  Get-ChildItem "$repo\references\templates\agents" -Filter *.md | ForEach-Object {
    $target = Join-Path $agents $_.Name
    if (Test-Path $target) { Write-Host "   ja existe: $($_.Name) (nao sobrescrevi)"; return }
    $t = [System.IO.File]::ReadAllText($_.FullName)
    if ($modelo) { $t = $t -replace '(?m)^model:.*$', "model: $modelo" }
    else { $t = $t -replace '(?m)^model:.*\r?\n', "" }
    [System.IO.File]::WriteAllText($target, $t, (New-Object System.Text.UTF8Encoding($false)))
    Write-Host "   criado: $($_.Name)"
  }
} else { Write-Host "   pulado: agentes" }

Write-Host ""
Write-Host "== 5/5 ElevenLabs =="
Write-Host "-> Chave da ElevenLabs"
Write-Host "   Por que: gera a narração (voz) dos vídeos. Fica só na sua variável de ambiente, nunca no repo."
if ($env:ELEVENLABS_API_KEY) {
  Write-Host "   chave ja definida no ambiente"
} elseif (Confirm "Configurar a chave ElevenLabs" "gerar a voz dos vídeos") {
  $key = Read-Host "   Cole a chave (sk_...) - Enter pula"
  if ($key) {
    [Environment]::SetEnvironmentVariable("ELEVENLABS_API_KEY", $key, "User")
    $env:ELEVENLABS_API_KEY = $key
    Write-Host "   chave salva na variável de ambiente do usuário"
  } else { Write-Host "   sem chave: a voz não gera até definir ELEVENLABS_API_KEY" }
} else { Write-Host "   pulado: chave ElevenLabs" }

Write-Host ""
Write-Host "== Pronto =="
Write-Host "Abra o OpenCode e diga: 'instale a maquina de videos no meu canal'."
Write-Host "Ele vai perguntar nome do canal, @, tema, voz e redes, e criar as automacoes."
