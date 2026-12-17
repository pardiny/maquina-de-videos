# Agentes e subagentes

O OpenCode descobre agentes em `~/.config/opencode/agents/<nome>.md` (global) ou
`.opencode/agents/` no projeto. Frontmatter:

```markdown
---
name: documentarista
description: O que faz e quando usar.
mode: subagent
model: opencode-go/deepseek-v4.1-flash
color: "#F2C230"
---
```

- `mode: subagent` = só chamado por outro agente; `mode: all` = também aparece no chat.
- `model:` fixa o modelo. Use o plano pago do cliente; modelo grátis derruba as
  automações quando a cota acaba.
- O corpo do arquivo é a persona e as regras.

## Equipe mínima do estúdio

| Agente | Papel |
|---|---|
| `video-humor` | Realizador geral: short, edição, publicação, coordenação |
| `documentarista` | Documentário longo: roteiro, fontes, fotos, produção |
| `analista-canal` | Lê métricas e decide o que produzir (só leitura) |
| `analista-referencias` | Analisa canais parecidos e mantém o guia de estilo vivo (`estilos\estilo-atual.md`) |
| `conferente-video` | Audita frames antes de publicar (só reporta) |
| `animador-bonecos` | Animação dos personagens em `scenes.js` (andar, correr, respirar, expressões) |
| `criador-cenarios` | Cenários em 3 camadas |
| `designer-bonecos` | Personagens/rig |
| `sincronizador-video` | TTS, timeline e mix de áudio |

Todos os 9 vêm em `templates/agents/`. O instalador copia todos (e não sobrescreve os que já existem).

## Regras da equipe

- Cada agente lê o runbook do canal antes de trabalhar.
- Ninguém publica antes de conferir os frames renderizados.
- O analista só lê; nunca posta nem altera configuração.
- O conferente só reporta; não conserta.
- Falhou 3 vezes no mesmo passo: registra no log e encerra.
