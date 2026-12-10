# E9: Ações por campo e tecla

**Status:** Concluído · **Depende de:** E8 · **ADR:** [0011](../adrs/E9-acoes/0011-comandos-de-alto-nivel-gravam-keywords-da-mainframe3270.md)

**Objetivo:** o equivalente ao `browser_type`, `browser_fill_form` e `browser_press_key`. O agente age pela ref do `fields` e por nome de tecla, e a CLI cuida da coordenada e da sincronização. O diário continua só com keywords da Mainframe3270.

| Comando | O que executa e grava no diário |
|---|---|
| `m3270 fill c2 '%{HML_SENHA}'` | `Write Bare In Position    %{HML_SENHA}    11    20` |
| `m3270 fill 9,20 1234567` | `Write Bare In Position    1234567    9    20` |
| `m3270 press enter` | `Send Enter` + `Wait Field Detected` |
| `m3270 press pf8` | `Send PF    8` + `Wait Field Detected` |
| `m3270 press clear` / `pa1` | `Execute Command    Clear` / `Execute Command    PA(1)` + `Wait Field Detected` |

---

### E9-H1: `fill`
**Status:** Concluído
Aceita ref (`c2`, resolvida na tela atual, com a mesma numeração do `fields`) ou `linha,coluna` (qualquer posição dentro de um campo de entrada). Recusa ref inexistente, posição fora de campo de entrada e valor maior que o campo, com mensagem clara e **sem** executar nada. Argumentos repassados sem resolver.

**Critérios de aceite:**
- `tests/cli.robot` › Fill Por Ref Escreve No Campo E Grava Write Bare In Position
- `tests/cli.robot` › Fill Por Linha E Coluna Escreve No Campo
- `tests/cli.robot` › Fill Em Ref Inexistente Falha Sem Executar
- `tests/cli.robot` › Fill Em Posicao Protegida Falha Sem Executar
- `tests/cli.robot` › Fill Com Valor Maior Que O Campo Falha Sem Executar
- `tests/cli.robot` › Fill Com Variavel Nao Definida Falha E Mantem Sessao *(bug achado na revisão: derrubava a sessão)*
- `tests/seguranca.robot` › Fill Com Segredo Nao Vaza Valor *(steps, history e output.xml)*

### E9-H2: `press`
**Status:** Concluído
Teclas: `enter`, `pf1`–`pf24`, `pa1`–`pa3`, `clear`. Depois da AID, `Wait Field Detected` (regra 5 das instruções, agora automática). Grava as duas keywords no diário. Devolve PASS/FAIL e a tela, como o `kw`.

**Critérios de aceite:**
- `tests/cli.robot` › Press Enter Envia E Sincroniza Com Tela Lenta *(tela LENTA, E4-H1)*
- `tests/cli.robot` › Press PF8 Grava Send PF E Wait Field Detected *(tela EXTRATO, E7-H2)*
- `tests/cli.robot` › Press Com Tecla Desconhecida Falha Listando As Validas
- `tests/cli.robot` › Steps De Fill E Press Rodam Como Suite *(colar num teste e rodar → PASS)*

### E9-H3: Keywords de negócio na sessão
**Status:** Concluído
O agente reaproveita os `.resource` das telas durante a exploração: `m3270 kw 'Import Resource' '${CURDIR}/...'` ou `m3270 start --resource <arquivo>` (repetível). Depois, `kw 'Fazer Login' ...` funciona e entra no diário. Se `Import Resource` via `kw` bastar, a opção `--resource` não é implementada (YAGNI) e a história fecha só com teste e documentação.

**Critérios de aceite:**
- `tests/cli.robot` › Kw Executa Keyword De Resource Importado
- `tests/cli.robot` › Steps Inclui Keyword De Negocio Como Foi Chamada

---

## Notas de implementação

- `Import Resource` via `kw` bastou para o E9-H3: os dois casos passaram antes de qualquer código novo. A opção `start --resource` **não** foi criada (YAGNI).
- O `fill` resolve o valor só para medir o tamanho (`replace_variables`, sem log) e passa à keyword o valor **sem resolver**. Prova de falha feita: passar o valor resolvido faz `Fill Com Segredo Nao Vaza Valor` falhar.
- Recusas do `fill` e do `press` (ref inexistente, posição protegida, valor grande, tecla desconhecida) entram no `history` como FAIL e não executam nada.

## Backlog futuro
- `fill` com vários campos de uma vez (`fill c1=... c2=...`), se o uso mostrar que vale.
