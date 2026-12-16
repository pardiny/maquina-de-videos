# Automações (cron no OpenCode)

O OpenCode expõe as ferramentas `automation.create`, `automation.list`,
`automation.pause`, `automation.resume` e `automation.delete` no Code Mode
(`tools.automation.*`). Cada automação dispara um prompt num horário (cron) e pode
mandar o trabalho para um subagente.

## Linha do dia (ajuste ao horário do cliente)

| Hora | Nome | Faz |
|---|---|---|
| 08:30 | Roteiro documentário | Escreve o roteiro do dia + lista de fotos/fontes |
| 09:05 | Produção documentário | Produz o MP4 e publica no mesmo dia |
| 09:30 | Short 12:00 | Corta o short 1 e agenda 12:00 (YouTube + TikTok) |
| 18:30 | Short 21:00 | Corta o short 2 e agenda 21:00 (YouTube + TikTok) |
| dom 10:00 | Análise semanal | Lê as métricas e escreve o relatório |

## Modelo de criação

```
tools.automation.create({
  name: "Produção documentário",
  trigger: { type: "cron", cron: "5 9 * * *", tz: "America/Sao_Paulo" },
  action: {
    type: "prompt",
    prompt: "<prompt completo do trabalho>",
    to: { subagent: "documentarista" }
  }
})
```

O prompt da automação precisa ser autossuficiente: a sessão dispara sem contexto do
chat. Inclua caminhos, regras do canal, e o que fazer em caso de falha.

## Regras que evitam falha silenciosa

1. **Trava de data** no começo do prompt quando a automação não deve rodar ainda:
   `TRAVA DE DATA: se hoje for antes de AAAA-MM-DD, encerre sem fazer nada.`
2. **Modelo fixo**: os agentes usados devem ter `model:` pago no frontmatter
   (`~/.config/opencode/agents/<nome>.md`). Modelo grátis estoura a cota e a
   automação morre com erro 429 (`provider.free-limit`).
3. **Idempotência**: antes de produzir, checar o log para não repetir o mesmo roteiro.
4. **Fallback**: se o navegador não estiver disponível, salvar em `fila\` e marcar
   `UPLOAD PENDENTE`.
5. **Log**: toda execução grava uma linha no `producao.log`.

## Diagnóstico

- `tools.automation.list()` mostra `lastOutcome` (`fired`, `late`, `failed`, `skipped`)
  e o próximo disparo.
- Se `lastOutcome = failed`, veja o `lastOutput`: 429 de cota, caminho errado,
  subagente sem permissão.
- Pause para manutenção: `tools.automation.pause({ id })` / `resume`.
- Para mudar o prompt de uma automação: não existe update; delete e crie de novo
  (guarde o prompt antigo antes).
