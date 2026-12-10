# E10: Geração de suíte

**Status:** Concluído · **Depende de:** E9

**Objetivo:** o equivalente ao `browser_generate_test`. O `steps` de hoje devolve linhas soltas que o agente precisa encaixar numa suíte. Aqui a CLI devolve um **arquivo `.robot` executável**, que o agente refatora para as convenções (`.resource` por tela) em vez de montar do zero.

---

### E10-H1: `steps --suite`
**Status:** Concluído
`m3270 steps --suite "Nome Do Caso"` imprime uma suíte completa: `*** Settings ***` com a Mainframe3270, `Suite Setup` com `Open Connection    ${HOST}    port=${PORTA}` e `Wait Field Detected`, `Suite Teardown`, `*** Variables ***` com o host e a porta da sessão, e o caso com os passos. Tag padrão `somente-leitura`; se algum passo usou `PF` numa tela com "EFETIV"/"CONFIRMA" no texto, a tag vira `altera-dados` e há um comentário avisando. A suíte gerada já traz `Test Teardown` que registra a tela na falha (E11-H1).

**Critérios de aceite:**
- `tests/cli.robot` › Steps Suite Gera Arquivo Que Passa Contra O Simulador
- `tests/cli.robot` › Steps Suite Gera Arquivo Que Falha Com Esperado Alterado *(prova de falha)*
- `tests/cli.robot` › Steps Suite Marca Altera Dados Quando Houve Efetivacao
- `tests/seguranca.robot` › Steps Suite Usa Referencia De Segredo E Nunca O Valor

### E10-H2: Trechos do diário
**Status:** Concluído
`steps -n` numera os passos; `steps --desde N` imprime a partir do passo N (também com `--suite`). Serve para separar o login, que vira `Suite Setup` ou keyword de `.resource`, do cenário em si.

**Critérios de aceite:**
- `tests/cli.robot` › Steps Numerado Mostra Indice De Cada Passo
- `tests/cli.robot` › Steps Desde N Omite Passos Anteriores
- `tests/cli.robot` › Steps Desde Fora Do Intervalo Falha Com Mensagem Clara

### E10-H3: Spike: gravar navegação feita pelo analista
**Status:** Concluído (spike; resultado: rejeitado, ver [ADR-0013](../adrs/E10-geracao/0013-sem-gravacao-de-navegacao-manual.md))
O analista navega no `wc3270` visível e a sessão transforma isso em passos, como o codegen do Playwright. Restrição dura: **sem trace do emulador** (registra teclas digitadas, inclusive senha). Hipótese a testar: comparar telas e campos modificados (`ReadBuffer`) em intervalos curtos e inferir `Write Bare In Position` + AID, com campos ocultos gravados como `%{VAR}` a ser escolhida pelo analista.

**Critérios de aceite:**
- [x] ADR registrando a decisão: [ADR-0013](../adrs/E10-geracao/0013-sem-gravacao-de-navegacao-manual.md), rejeitado (a tecla AID não é observável sem trace).
- [x] Se aprovado: histórias novas. *(Não se aplica.)*

---

## Notas de implementação

- A formatação saiu de `m3270.py` para `m3270_formato.py` (tela com régua, células `.robot`, suíte gerada), como previsto nos riscos do `specs/README.md`.
- A heurística de efetivação lê a tela **antes** de cada `Send PF`. É conservadora: um `PF3` numa tela de efetivação também marca `altera-dados`. Falso positivo só acrescenta uma tag e um aviso; falso negativo seria pior.
- `steps -n` numera com comentário (`# N`): a saída continua sendo `.robot` válido.

## Backlog futuro
- Exemplo com template de dados (várias contas), herdado do E2.
