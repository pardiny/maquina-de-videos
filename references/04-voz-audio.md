# Voz e áudio

## 1. Voz (ElevenLabs)

Configuração no `roteiro.json` (e no `config.json`):

```json
{
  "voice": "<voice_id do cliente>",
  "model": "eleven_v4",
  "speed": 1.0,
  "stability": 0.6,
  "similarity_boost": 0.8,
  "style": 0.2,
  "gap": 0.2
}
```

- **Speed 1.0** para narração dinâmica (~145–155 palavras/min). Para vídeo de dormir,
  o descanso vem do tom e da trilha, não de arrastar a voz.
- Vozes graves/calmas de exemplo da biblioteca ElevenLabs (podem mudar de disponibilidade):
  - `cbaZLMqOjXT0XcuvXw4T` — Lucas Farias, Deep & Calm Narrator (pt-BR)
  - `oQtRiHTYSl1XeCm4tuUw` — Antônio, Deep, Warm, Calm Storyteller
  Sempre confirmar que o dono do canal aprovou a voz (ele pode clonar a própria).
- `language_code: "pt"` para português.

## 2. Cortar silêncio do TTS

Cada fala pode vir com silêncio nas pontas. Corte antes de montar a timeline:

```powershell
ffmpeg -y -i fala.mp3 -af "silenceremove=start_periods=1:start_threshold=-45dB:start_silence=0.05,areverse,silenceremove=start_periods=1:start_threshold=-45dB:start_silence=0.05,areverse" fala-clean.mp3
```

Regra: sobra ≤ 0,15 s nas pontas.

## 3. Ritmo

- `gap` entre falas: **0,2 s**.
- `pad` por cena: **≤ 0,25 s**.
- Nenhum trecho > **0,5 s** sem voz, exceto cartela muda (≤ 2,5 s).
- Conferir no `timeline.json`: `speech` vs `dur` de cada cena.

## 4. Trilha sonora de fundo

Trilha instrumental calma (piano/pad ambiente), **bem baixa**:

- Arquivo em `assets/trilha.mp3` (o cliente pode gerar com ElevenLabs `compose_music`
  ou usar uma faixa licenciada própria).
- Loop com crossfade de 2 s até o fim do vídeo:
  `ffmpeg -stream_loop -1 -i trilha.mp3 -t <duracao> -af "afade=t=in:d=3,afade=t=out:st=<dur-3>:d=3" trilha-loop.wav`
- Mix: **−28 a −30 dB** sob a voz (`volume=0.03` a `0.04` no ffmpeg).
- Sem SFX estridente em vídeo de dormir.

## 5. Mixagem final

`audio-build.cjs` (template incluído) faz:
1. concatena narração (com gap);
2. gera/loop da trilha;
3. `amix` narração + trilha;
4. `loudnorm=I=-16:TP=-1.5:LRA=11` em 2 passadas.

Meta: **−16 LUFS**, true peak ≤ −1,5 dBTP.

## 6. Verificação

```powershell
ffmpeg -i mix.wav -af loudnorm=print_format=summary -f null -
```

Conferir também o MP4 final (áudio no lugar, sem corte no meio da fala).
