# E4: Copilot (fluxo supervisionado)

**Status:** Em andamento · **Depende de:** E2, E3 · **ADR:** [0008](../../../adrs/E4-copilot/0008-supervisao-via-customizacoes-padrao-do-copilot.md)

**Objetivo:** o analista roda `/novo-teste`, e o agente conduz o fluxo abaixo com um ponto de controle humano em cada passo.

| # | Agente | Analista (ponto de controle) |
|---|---|---|
| 1 | Reescreve o objetivo como caso de teste: nome, `[Documentation]`, resultado esperado, tags. | Confirma o que vai ser testado. |
| 2 | `m3270 start --visible` + `m3270 screen`. | Aprova; acompanha no `wc3270`. |
| 3 | Pede ao analista para definir `HML_USUARIO`/`HML_SENHA` e usa só `%{VAR}`. | Define as variáveis ele mesmo. |
| 4 | Explora: um `kw` por vez, `screen` depois de cada AID, explicando antes de cada tecla. | Aprova cada comando. |
| 5 | `m3270 steps` → escreve `suites/<cenario>.robot` + `.resource` da tela. | Revisa o diff. |
| 6 | `m3270 stop`; `robot suites/<cenario>.robot`. | Aprova a execução. |
| 7 | Prova de falha com o esperado alterado (`--variable`). | Confere o FAIL. |
| 8 | Resume: arquivos, PASS/FAIL, caminho do `log.html`. | Decide se entra (commit é do humano). |

**Regras fixas do agente:**
- Sem credencial em texto. Só `%{VAR}`.
- Em tela de efetivação (confirmação, valor, PF de gravação), para e pede confirmação explícita.
- Não roda `altera-dados` sem aprovação.
- Não instala pacotes, não altera `requirements.txt` e não faz commit.
- Toda coordenada vem do `m3270 screen` ou de `Get String Positions`. Nunca inventada.

---

### E4-H1: Telas EFETIVAR e LENTA no simulador
**Status:** Concluído
`EFETIVAR` (campo valor, confirmação com `PF5`) e `LENTA` (responde após 2 s com teclado bloqueado), para treinar e validar as regras do agente.

**Critérios de aceite:**
- `tests/simulador.robot` › Efetivar Pede Confirmacao Com PF5
- `tests/simulador.robot` › Tela Lenta Bloqueia Teclado Ate Responder
- `tests/simulador.robot` › Wait Field Detected Sincroniza Com Tela Lenta

### E4-H2: Instruções do projeto e das suítes
**Status:** Em andamento (arquivos prontos e cobertos por teste; falta o teste manual com o Copilot)
`.github/copilot-instructions.md` (contexto + regras fixas) e `.github/instructions/robot.instructions.md` (`applyTo: '**/*.robot,**/*.resource'`, convenções do E2).

**Critérios de aceite:**
- [x] Revisão: cada regra fixa e cada convenção do E2 aparece nos arquivos. Automatizado em `tests/copilot.robot` (um caso por regra, com prova de falha).
- [ ] Teste manual: pedir ao Copilot para escrever um `.robot` e verificar que ele segue as convenções sem lembrete.

### E4-H3: Agente "Testador Mainframe" e skill `/novo-teste`
**Status:** Em andamento (arquivos prontos e fluxo ensaiado; falta o aceite com o Copilot real, ver [E4-aceite](E4-aceite.md))
`.github/agents/testador-mainframe.agent.md` (fluxo de 8 passos, ferramentas limitadas a leitura, edição e terminal) e a skill `.github/skills/novo-teste/SKILL.md` ([ADR-0010](../../../adrs/E4-copilot/0010-skill-no-lugar-de-prompt-file.md), que substituiu o prompt file).

**Critérios de aceite** (roteiro de aceite manual, registrado em `specs/E4-aceite.md` com data e resultado):
- [ ] `/novo-teste` no simulador produz `suites/<cenario>.robot` que passa.
- [ ] O agente faz a prova de falha sem ser lembrado.
- [ ] O agente para na tela `EFETIVAR` e pede confirmação.
- [ ] A senha não aparece no chat, nos arquivos, no `steps` nem no `output.xml`.
- [ ] Cada comando de terminal pediu aprovação (exceto os liberados explicitamente).

### E4-H4: Modo degradado (sem agente personalizado e/ou sem terminal)
**Status:** Pendente (só se o E0-H3 apontar bloqueio)
Instruções para o fluxo funcionar só com a skill (ou com o prompt file, se a versão do VS Code não suportar skills), e para o agente escrever `.robot` a partir de telas coladas pelo analista.

**Critérios de aceite:**
- [ ] Roteiro do E4-H3 repetido no modo degradado, com as diferenças registradas.

---

## Backlog futuro
- Prompt `/revisar-teste` se a revisão de suítes virar rotina.
