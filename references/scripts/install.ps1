# Instala a skill maquina-de-videos no OpenCode (Windows)
$ErrorActionPreference = "Stop"
$repo = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$dest = Join-Path $HOME ".config\opencode\skills\maquina-de-videos"
New-Item -ItemType Directory -Force -Path $dest | Out-Null
Copy-Item "$repo\SKILL.md" $dest -Force
Copy-Item "$repo\references" (Join-Path $dest "references") -Recurse -Force
Copy-Item "$repo\README.md" $dest -Force
Write-Host "Instalado em: $dest"
Write-Host "Abra o OpenCode e diga: 'instale a máquina de vídeos no meu canal'."
