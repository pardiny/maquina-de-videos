# Instala a Maquina de Videos e TUDO que ela usa (Windows)
# Uso: powershell -ExecutionPolicy Bypass -File references\scripts\install.ps1
$ErrorActionPreference = "Stop"
$repo = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$dest = Join-Path $HOME ".config\opencode\skills\maquina-de-videos"

function Has($cmd) { return [bool](Get-Command $cmd -ErrorAction SilentlyContinue) }
function Try-Winget($id) {
  if (-not (Has "winget")) { Write-Host "  winget nao encontrado: instale manualmente ($id)"; return $false }
  Write-Host "  instalando $id via winget..."
  winget install --id $id --exact --accept-source-agreements --accept-package-agreements --silent 2>&1 | Out-Null
  return $true
}

Write-Host "== 1/6 Programas base =="
if (-not (Has "node")) { Try-Winget "OpenJS.NodeJS.LTS" } else { Write-Host "  node ok" }
if (-not (Has "ffmpeg")) { Try-Winget "Gyan.FFmpeg" } else { Write-Host "  ffmpeg ok" }
if (-not (Has "git")) { Try-Winget "Git.Git" } else { Write-Host "  git ok" }
$env:Path = [System.Environment]::GetEnvironmentVariable("Path","Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path","User")

Write-Host "== 2/6 HyperFrames (CLI + skills oficiais) =="
if (Has "npx") {
  npx.cmd --yes hyperframes skills update
  npx.cmd --yes hyperframes --version
} else {
  Write-Host "  npx nao disponivel: instale o Node e rode de novo."
}

Write-Host "== 3/6 Copiar a skill =="
New-Item -ItemType Directory -Force -Path $dest | Out-Null
Copy-Item "$repo\SKILL.md" $dest -Force
Copy-Item "$repo\references" (Join-Path $dest "references") -Recurse -Force
Copy-Item "$repo\README.md" $dest -Force
Write-Host "  instalada em $dest"

Write-Host "== 4/6 Agentes =="
$agents = Join-Path $HOME ".config\opencode\agents"
New-Item -ItemType Directory -Force -Path $agents | Out-Null
$modelo = Read-Host "Modelo dos agentes (ex.: opencode-go/deepseek-v4.1-flash) - Enter pula"
Get-ChildItem "$repo\references\templates\agents" -Filter *.md | ForEach-Object {
  $target = Join-Path $agents $_.Name
  if (Test-Path $target) { Write-Host "  ja existe: $($_.Name) (nao sobrescrevi)" ; return }
  $t = [System.IO.File]::ReadAllText($_.FullName)
  if ($modelo) { $t = $t -replace '(?m)^model:.*$', "model: $modelo" }
  else { $t = $t -replace '(?m)^model:.*\r?\n', "" }
  [System.IO.File]::WriteAllText($target, $t, (New-Object System.Text.UTF8Encoding($false)))
  Write-Host "  criado: $($_.Name)"
}

Write-Host "== 5/6 ElevenLabs =="
if ($env:ELEVENLABS_API_KEY) {
  Write-Host "  chave ja definida no ambiente"
} else {
  $key = Read-Host "Sua chave ElevenLabs (sk_...) - Enter pula"
  if ($key) {
    [Environment]::SetEnvironmentVariable("ELEVENLABS_API_KEY", $key, "User")
    $env:ELEVENLABS_API_KEY = $key
    Write-Host "  chave salva na variavel de ambiente do usuario"
  } else {
    Write-Host "  sem chave: a voz nao vai gerar ate definir ELEVENLABS_API_KEY"
  }
}

Write-Host "== 6/6 Pronto =="
Write-Host "  Abra o OpenCode e diga: 'instale a maquina de videos no meu canal'."
Write-Host "  Ele vai perguntar nome do canal, @, tema, voz e redes, e criar as automacoes."
