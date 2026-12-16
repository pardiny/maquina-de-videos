# Pipeline de produção

Um episódio = uma pasta dentro de `episodios\<slug>\` no workspace, com os scripts do
pipeline. O produto final é um MP4 1920×1080 com narração, 3D e trilha.

## Estrutura do episódio

```
episodios\<slug>\
  roteiro.json      # falas: voice, model, speed, gap, parts.p1[].text/trig
  tts.cjs           # gera áudio ElevenLabs + alignment por fala
  timeline.cjs      # mede durações, monta timeline.json
  art.js / scenes.js / main.js   # arte, cenas e animação (SVG/CSS 3D)
  build.cjs         # monta index.html + compositions/<slug>.html
  audio-build.cjs   # narração + trilha + mix (loudnorm -16 LUFS)
  audio\            # narracao\ (mp3 + align.json), narracao-fast\, tmp\
```

## Ordem de execução

1. **Roteiro** (`roteiros\AAAA-MM-DD-doc-<slug>.md`): história conhecida, 6 capítulos,
   fontes e fotos licenciadas listadas, fatos curiosos. Capítulo é cartela visual
   muda, nunca fala "capítulo um".
2. **roteiro.json**: quebre o texto em falas curtas com `trig` (palavra que dispara
   animação). Exemplo em `templates/roteiro.json.example`.
3. **TTS**: `node tts.cjs` (voz do config, speed 1.0, gap 0.2).
   - Corta silêncio do começo/fim de cada fala: ffmpeg `silenceremove` (−45 dB).
4. **Timeline**: `node timeline.cjs` → `timeline.json` com início/duração de cada cena,
   `pad` ≤ 0,25 s. Nenhum trecho > 0,5 s sem voz (fora cartelas mudas ≤ 2,5 s).
5. **Build**: `node build.cjs` → `index.html` + `compositions\<slug>.html`.
6. **Check**: `npx.cmd hyperframes check --json` (Windows) ou `npx hyperframes check --json`.
   Zero erros.
7. **Frames**: `npx.cmd hyperframes snapshot --at 1,5,10...` e **leia as imagens**.
   `check` passar não significa estar bonito.
8. **Render**: `npx.cmd hyperframes render -f 30 -q high -o out\<slug>.mp4`.
9. **Áudio**: `node audio-build.cjs` → `mix.wav`.
10. **Mux**: `ffmpeg -i out\<slug>.mp4 -i mix.wav -c:v copy -c:a aac -b:a 192k -shortest saida\<TÍTULO>.mp4`.

## Armadilhas do ambiente (Windows) que custam horas

- PowerShell bloqueia `.ps1`: use `npx.cmd` em vez de `npx`.
- Nunca edite texto UTF-8 com `Get-Content -Raw | Set-Content` (corrompe acentos).
  Use a ferramenta de edição de arquivo ou:
  `[System.IO.File]::ReadAllText($p)` / `[System.IO.File]::WriteAllText($p,$s,UTF8)`.
- `ffmpeg -v error` esconde `showinfo`; use `-v info` para detectar cortes.
- Disco cheio quebra render: se o `C:` estiver apertado, aponte `TEMP`/`TMP` para outra unidade antes de renderizar.
- `snapshot`/`render` podem retornar exit code 1 mesmo concluindo: confira se a saída existe.

## Regras do HyperFrames

- Cada elemento com tempo precisa de `data-start` e duração; use `class="clip"`.
- Uma timeline raiz pausada por composição:
  `window.__timelines["<id>"] = gsap.timeline({ paused: true });`
- Sub-composição via `data-composition-src="compositions/<slug>.html"`.
- Só lógica determinística: nada de `Date.now()`, `Math.random()` solto, `fetch`.
- Flags úteis para HUD/legenda fora da zona segura: `data-layout-allow-overflow`,
  `data-layout-allow-safe-zone`, `data-layout-allow-caption-zone`, `data-layout-bleed`.

## Log (uma linha por evento)

```
AAAA-MM-DD HH:MM | tipo (roteiro|doc|short N) | <título> | origem: <roteiro/trecho> | render: OK/ERRO | frames: OK/ERRO | upload: OK video_id=<id>/PENDENTE/NÃO SE APLICA | <obs>
```
