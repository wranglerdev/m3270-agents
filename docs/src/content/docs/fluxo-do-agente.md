---
title: Fluxo do agente
description: Os 8 passos do Testador Mainframe e os pontos de controle do analista.
---

| # | Agente | Analista |
|---|---|---|
| 1 | Reescreve o pedido como caso de teste: nome, documentação, resultado esperado, tags. | Confirma o que vai ser testado. |
| 2 | `m3270 start --visible` + `m3270 screen`. | Aprova e acompanha no `wc3270`. |
| 3 | Pede para você definir `HML_USUARIO`/`HML_SENHA`; usa só `%{VAR}`. | Define as variáveis no próprio terminal. |
| 4 | Explora: um `kw` por vez, `screen` depois de cada tecla. | Aprova cada comando. |
| 5 | `m3270 steps` → escreve a suíte e os `.resource` das telas. | Revisa o diff. |
| 6 | `m3270 stop` e roda a suíte. | Aprova a execução. |
| 7 | Prova de falha: roda com o esperado alterado e mostra o FAIL. | Confere. |
| 8 | Resume os arquivos, o resultado e onde estão os logs. | Decide se o teste entra (commit é seu). |

**O agente para e pede confirmação** antes de apertar a tecla que efetiva uma operação (confirmação, valor, PF de gravação), mesmo em homologação.

**Aprovação de comandos:** o VS Code pede confirmação a cada comando no terminal. Se quiser, libere automaticamente **só** `m3270 screen` e `m3270 steps` (somente leitura) em `chat.tools.terminal.autoApprove`. Nunca libere `m3270 kw` nem `robot`.

Arquivos: [`.github/agents/testador-mainframe.agent.md`](https://github.com/wranglerdev/m3270-agents/blob/main/.github/agents/testador-mainframe.agent.md), [`.github/prompts/novo-teste.prompt.md`](https://github.com/wranglerdev/m3270-agents/blob/main/.github/prompts/novo-teste.prompt.md), [`.github/copilot-instructions.md`](https://github.com/wranglerdev/m3270-agents/blob/main/.github/copilot-instructions.md).
