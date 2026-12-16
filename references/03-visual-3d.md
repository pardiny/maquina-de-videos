# Regras visuais (3D total)

## 1. Vídeo 100% 3D

Cenário, objetos **e personagens** com volume: luz direcional, sombra de contato,
textura, perspectiva. Todos os planos.

- Base aprovada: CSS 3D determinístico (`perspective`, `transform-style: preserve-3d`,
  planos de chão/teto/parede rotacionados, objetos em Z) animado por uma timeline
  GSAP pausada. É seek-safe no render.
- three.js/WebGL só se desenhar **um frame por update da timeline** (sem
  `requestAnimationFrame` solto) e validar com `snapshot`.
- Fotos reais entram como insert 3D: moldura com profundidade, leve paralaxe,
  Ken Burns lento. Nunca plano chapado.

## 2. Marca do cliente

- Watermark no canto + HUD no topo com o **nome do canal** do `config.json`.
- Nunca reaproveite marca de outro canal (ex.: nunca `@umpouucomais` num canal que não é ele).

## 3. Capítulos sem fala

- A narração **nunca** diz "capítulo um", "capítulo dois".
- A troca de capítulo é **cartela visual muda** (1,5–2,5 s): título na tela, sem TTS.
- No roteiro, capítulos entram como `silent: true` / `text: ""` no timeline.

## 4. Movimento e textura em todo plano

- Câmera: dolly lento, drift lateral, parallax entre camadas.
- Personagens: respiração (scale sutil), gestos, mudança de expressão no corte.
- Ambiente: luz pulsando de leve, partículas/poeira, grão animado por cima
  (`feTurbulence`/overlay com opacidade baixa).
- Nada de plano parado.

## 5. Layout

- 1920×1080 para documentário; 1080×1920 para short.
- Zona segura de texto; HUD/legenda fora dela com as flags `data-layout-allow-*`.
- Sem legenda da narração queimada.
- HUD discreto: marca + informação curta (local, ano, número da regra).

## 6. Paleta e estilo

- Uma paleta por episódio, coerente com o tema (guerra, mistério, dinheiro, espaço).
- Contraste alto para texto sobre cena; nunca texto sobre área detalhada sem scrim.
- Expressões faciais por plano, trocando no corte.

## 7. Checklist antes do render

- [ ] Marca do cliente em todo plano (HUD/watermark)
- [ ] Zero "capítulo" falado
- [ ] Todo plano tem movimento/textura
- [ ] Texto legível em frame de snapshot
- [ ] Nenhum elemento sobreposto ou cortado
- [ ] Créditos de foto no canto quando houver foto real
