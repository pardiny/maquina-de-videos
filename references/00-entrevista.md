# Passo 0 — Entrevista do dono do canal

Faça as perguntas em ordem, curto e direto. Uma pergunta por vez quando for no chat.
Se a pessoa já respondeu algo no pedido inicial, não repita.

## Perguntas

1. **Canal** — Qual o nome do canal e o @ (handle)?
   - Ex.: "V de Vendedor" · `@VdeVendedor`
2. **Tema** — Sobre o que são os vídeos? (história, curiosidades, finanças, terror, ciência...)
   - Peça 2–3 exemplos de vídeo que a pessoa gosta.
3. **Público e idioma** — Para quem fala? Português do Brasil ou outro idioma?
4. **Voz** — Prefere voz grave e calma (para dormir), energética (humor), feminina, masculina?
   - Se a pessoa tiver voz própria no ElevenLabs, peça o `voice_id`.
5. **Formato** — Documentário longo (15+ min)? Shorts? Os dois?
6. **Quantidade e horários** — Quantos vídeos por dia? Em que horários?
   - Sugestão: 1 documentário/dia + 2 shorts (12:00 e 21:00).
7. **Redes** — Vai postar em outra rede além do YouTube?
   - TikTok, Instagram (feed/stories), Kwai, Facebook...
8. **Contas** — Já tem canal no YouTube criado? Já postou? Quantos inscritos?
9. **Ferramentas** — Tem chave da ElevenLabs? Conta paga no OpenCode (ou modelo grátis)?
10. **Onde salvar** — Pasta de trabalho dos projetos no computador.

## Verificações no ambiente (depois das perguntas)

1. **Navegador conectado**: `browse status`.
2. **Login no Google/YouTube**: abrir `https://studio.youtube.com`. Se abrir o painel
   do canal, está logado. Se aparecer tela de login, pedir ao cliente para entrar
   (handoff) e esperar.
3. **TikTok (se escolhido)**: abrir `https://www.tiktok.com/tiktokstudio/upload`.
   Logado = aparece a área de upload.
4. **Programas**: `node --version`, `ffmpeg -version`, `git --version`,
   `npx hyperframes --version`.
5. **Chave ElevenLabs**: `ELEVENLABS_API_KEY` definida (teste com uma frase curta).

## O que NUNCA fazer

- Reaproveitar a marca, voz, chave ou conta de outro cliente.
- Prometer automação sem checar os logins.
- Guardar chave de API em arquivo do repositório.

## Resultado

Preencha o `config.json` (template em `templates/config.example.json`) com todas as
respostas e mostre o resumo ao cliente antes de continuar:

```
Canal: ______ (@______)
Tema: ______
Voz: ______
Redes: ______
Horários: ______
Onde roda: ______
```
