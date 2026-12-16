# Publicação no YouTube e TikTok (pelo navegador)

## Regra de ouro

O upload é pelo **navegador do dono do canal**, já logado. Nunca use outra conta.
Se não estiver logado: peça ao dono para entrar (handoff) e pare.

## 1. YouTube (YouTube Studio)

1. Abrir `https://www.youtube.com/upload` no Chrome conectado.
2. "Selecionar arquivos" → enviar o MP4.
   - A ferramenta de upload só aceita arquivos dentro das pastas permitidas do agente:
     copie o MP4 para `C:\Users\<user>\AppData\Local\Temp` antes (Windows).
3. Título: palavra-chave + número/tensão (ex.: "Titanic: a história para dormir (documentário relaxante)").
4. Descrição: resumo, créditos das fotos e fontes, link do canal.
5. Marcar **"Não é conteúdo para crianças"**.
6. "Avançar" 3× (Elementos do vídeo → Verificações → Visibilidade).
7. Em Visibilidade: **Programar** → data e hora no fuso do cliente → "Programar".
8. Conferir na aba Vídeos/Shorts que aparece como **Programado** na hora certa.

## 2. TikTok (TikTok Studio)

1. Abrir `https://www.tiktok.com/tiktokstudio/upload`.
2. Enviar o **mesmo** short 9:16.
3. Legenda com **CTA para o YouTube**:
   `O vídeo completo tá no YouTube: <Nome do canal> 🎬 <gancho>`
   + 3–5 hashtags (#historia #documentario #paradormir ...).
4. Agendar no mesmo horário do YouTube, se o TikTok Studio oferecer; senão publicar na hora.
5. Não marcar conteúdo pago (a menos que o cliente peça).

## 3. Metadados do short

- Título próprio (gancho), não o título do documentário.
- Descrição cita o documentário completo.
- 3–5 hashtags do nicho.
- Nunca repetir trecho: registrar em `shorts-usados.json`.

## 4. Fallback (navegador indisponível)

Grave `fila\AAAA-MM-DD-slot<N>.json`:

```json
{
  "titulo": "...",
  "descricao": "...",
  "tags": ["..."],
  "mp4": "C:\\...\\saida\\shorts\\...mp4",
  "publish_at": "2026-12-17T12:00:00-03:00",
  "redes": ["youtube", "tiktok"]
}
```

E anote `UPLOAD PENDENTE` no `producao.log`.

## 5. Depois de publicar

- Registrar `video_id` (YouTube) no log.
- Conferir 24 h depois: views, retenção, inscritos (o analista faz isso semanalmente).
