# E10: Geração de suíte

**Status:** Pendente · **Depende de:** E9

**Objetivo:** o equivalente ao `browser_generate_test`. O `steps` de hoje devolve linhas soltas que o agente precisa encaixar numa suíte. Aqui a CLI devolve um **arquivo `.robot` executável**, que o agente refatora para as convenções (`.resource` por tela) em vez de montar do zero.

---

### E10-H1: `steps --suite`
**Status:** Pendente
`m3270 steps --suite "Nome Do Caso"` imprime uma suíte completa: `*** Settings ***` com a Mainframe3270, `Suite Setup` com `Open Connection    ${HOST}    port=${PORTA}` e `Wait Field Detected`, `Suite Teardown`, `*** Variables ***` com o host e a porta da sessão, e o caso com os passos. Tag padrão `somente-leitura`; se algum passo usou `PF` numa tela com "EFETIVAR"/"CONFIRMA" no texto, a tag vira `altera-dados` e há um comentário avisando.

**Critérios de aceite:**
- `tests/cli.robot` › Steps Suite Gera Arquivo Que Passa Contra O Simulador
- `tests/cli.robot` › Steps Suite Gera Arquivo Que Falha Com Esperado Alterado *(prova de falha)*
- `tests/cli.robot` › Steps Suite Marca Altera Dados Quando Houve Efetivacao
- `tests/seguranca.robot` › Steps Suite Usa Referencia De Segredo E Nunca O Valor

### E10-H2: Trechos do diário
**Status:** Pendente
`steps -n` numera os passos; `steps --desde N` imprime a partir do passo N (também com `--suite`). Serve para separar o login, que vira `Suite Setup` ou keyword de `.resource`, do cenário em si.

**Critérios de aceite:**
- `tests/cli.robot` › Steps Numerado Mostra Indice De Cada Passo
- `tests/cli.robot` › Steps Desde N Omite Passos Anteriores
- `tests/cli.robot` › Steps Desde Fora Do Intervalo Falha Com Mensagem Clara

### E10-H3: Spike: gravar navegação feita pelo analista
**Status:** Pendente (spike, timebox 1 dia)
O analista navega no `wc3270` visível e a sessão transforma isso em passos, como o codegen do Playwright. Restrição dura: **sem trace do emulador** (registra teclas digitadas, inclusive senha). Hipótese a testar: comparar telas e campos modificados (`ReadBuffer`) em intervalos curtos e inferir `Write Bare In Position` + AID, com campos ocultos gravados como `%{VAR}` a ser escolhida pelo analista.

**Critérios de aceite:**
- [ ] ADR registrando a decisão (implementar como história nova do E10, ou rejeitar com o motivo).
- [ ] Se aprovado: histórias com critérios de aceite adicionadas a este épico.

---

## Backlog futuro
- Exemplo com template de dados (várias contas), herdado do E2.
