# Specs: visão e backlog (incremento 2)

## Visão

O m3270-agents é, para o mainframe 3270, o que o **Playwright MCP** é para o navegador: um conjunto de ferramentas que deixa um agente de IA **ver a tela, agir sobre ela e transformar o que deu certo em teste**, com Robot Framework + Mainframe3270 por baixo e um humano aprovando cada passo.

Diferença deliberada: o ambiente do banco não permite MCP ([ADR-0002](../adrs/00-transversal/0002-sem-mcp-interface-via-terminal.md)). As ferramentas são **subcomandos da CLI `m3270`**, que o Copilot chama pelo terminal, e cada chamada passa pela aprovação do VS Code.

O **incremento 1** ([arquivo](arquivo/v1/README.md)) entregou o mínimo: sessão viva, `screen`, `kw`, `steps`, simulador, instruções do Copilot e documentação. O **incremento 2** completa o conjunto de ferramentas para o agente não depender de coordenadas lidas a olho nem de nomes de keyword decorados.

```
Analista ⇄ Copilot (modo agente, VS Code)
              │  comandos no terminal, cada um aprovado pelo analista
              ▼
          m3270 (CLI)  ──named pipe──▶  sessão Robot viva (robot sessao.robot)
   ver:   screen · fields · status · history · keywords        │  BuiltIn.Run Keyword
   agir:  kw · fill · press                                    ▼
   gerar: steps · steps --suite                            Mainframe3270 → wc3270/ws3270 → Simulador | Homologação
   diagnosticar: resultado
              │
              ▼
          suites/*.robot  ──▶  robot  ──▶  log.html / report.html / output.xml
```

### Paridade com o Playwright MCP

| Playwright MCP | m3270 (incremento 1) | m3270 (incremento 2) | Épico |
|---|---|---|---|
| `browser_navigate` / `browser_close` | `start` / `stop` | `status` | E8 |
| `browser_snapshot` (árvore com refs) | `screen` (texto + régua) | `fields`: campos com ref, posição, tamanho e atributos | E8 |
| `browser_type` / `browser_fill_form` | `kw 'Write Bare In Position' ...` | `fill <ref> <valor>` | E9 |
| `browser_press_key` | `kw 'Send Enter'` / `kw 'Send PF' 3` | `press <tecla>` (AID + sincronização) | E9 |
| `browser_wait_for` | `kw 'Wait Until String' ...` | (sem mudança: a keyword já resolve) | — |
| `browser_console_messages` | — | `history`: comandos, status e mensagens | E8 |
| lista de ferramentas | — | `keywords [filtro]`: keywords disponíveis na sessão | E8 |
| `browser_generate_test` / codegen | `steps` (linhas soltas) | `steps --suite`: arquivo `.robot` executável | E10 |
| gravação de navegação manual | — | rejeitada: a tecla AID não é observável sem trace ([ADR-0013](../adrs/E10-geracao/0013-sem-gravacao-de-navegacao-manual.md)) | E10 |
| relatório de falha | `log.html` | `resultado`: falhas + tela no momento da falha | E11 |
| abas | — | (sem mudança: `Open Connection` com `alias` + `Switch Connection` via `kw`) | — |

**Regra de desenho** ([ADR-0011](../adrs/E9-acoes/0011-comandos-de-alto-nivel-gravam-keywords-da-mainframe3270.md)): todo comando novo que age na tela grava no diário **keywords da Mainframe3270**, nunca um comando próprio. A suíte final continua sendo Robot puro, sem dependência do `m3270`.

## Épicos

| Épico | Objetivo | Depende de | Status |
|---|---|---|---|
| [E7: Simulador v2](E7-simulador-v2.md) | Telas para exercitar as novas ferramentas | — | Concluído |
| [E8: Leitura estruturada](E8-leitura.md) | `fields`, `status`, `history`, `keywords` | E7 | Concluído |
| [E9: Ações por campo e tecla](E9-acoes.md) | `fill`, `press`, keywords de negócio na sessão | E8 | Concluído |
| [E10: Geração de suíte](E10-geracao.md) | `steps --suite`, trechos do diário, gravação manual (spike: rejeitada) | E9 | Concluído |
| [E11: Diagnóstico](E11-diagnostico.md) | `resultado` e tela registrada na falha | E3 | Concluído |
| [E12: Copilot e docs v2](E12-copilot-docs.md) | Instruções, skills e site com as ferramentas novas | E8–E11 | Em andamento (falta validação manual) |
| [E13: Validação no banco](E13-validacao-banco.md) | Pendências dos dois incrementos no ambiente real, com o roteiro [HOMOLOGAR.md](../HOMOLOGAR.md) | — | Em andamento |

Ordem sugerida: E7 → E8 → E9 → E10 → E11 → E12. O E13 anda em paralelo, quando houver acesso à estação corporativa.

Status possíveis: `Pendente` → `Em andamento` → `Concluído`. Cada história tem um ID (`E8-H1`), usado no rodapé dos commits (`Refs: E8-H1`). Os IDs continuam a numeração do incremento 1 (E0–E6), para os `Refs:` antigos seguirem válidos.

### Formato de uma história

```markdown
### E8-H1: Título curto
**Status:** Pendente
O que entrega e por quê, em 1–3 linhas.

**Critérios de aceite** (= casos de teste .robot, escritos antes do código):
- `tests/arquivo.robot` › Nome Do Caso De Teste
```

## Restrições do ambiente (banco)

Sem mudança desde o incremento 1 ([detalhes](arquivo/v1/README.md#restrições-do-ambiente-banco)). Em resumo:

- **MCP não permitido**: tudo via terminal e customizações padrão do Copilot.
- **Só `robotframework` + `robotframework-mainframe3270`** em runtime; nosso código só usa stdlib.
- **Sem admin, sem Node na estação, PowerShell restrito**: tudo via `python ...`.
- **Named pipe**, nunca porta TCP nossa. Simulador só em `127.0.0.1`.
- **O agente nunca vê nem digita senha.** Homologação somente leitura por padrão.

## Segurança: o que as ferramentas novas não podem quebrar

- `fields` e `history` **nunca** mostram o conteúdo de campo não exibível nem o valor de `%{VAR}`. Cada um tem caso em `tests/seguranca.robot` com prova de falha.
- `fill` e `press` passam os argumentos **sem resolver**, como o `kw` (ADR-0004, ADR-0006).
- `steps --suite` gera a suíte com `%{VAR}`, nunca com o valor.
- `resultado` lê o `output.xml`; se a suíte seguiu as convenções, não há segredo nele. Mesmo assim, o caso de segurança cobre a saída.
- Gravação de navegação manual (E10-H3) **não** pode usar trace do emulador: o trace registra as teclas digitadas, inclusive senha.

## Riscos

| Risco | Mitigação |
|---|---|
| `fields` depende de `ReadBuffer`, que a Mainframe3270 não expõe como keyword | ADR-0012: acesso à conexão `py3270` da instância da biblioteca, isolado em uma função e coberto por teste. Se a Mainframe3270 mudar, só ela quebra. |
| `m3270.py` passa de ~200 linhas | Esperado: cada comando novo vem de história. Se passar de ~350, separar a formatação em `m3270_formato.py` (refactor com suíte verde). |
| Comandos de alto nível viram uma DSL paralela | ADR-0011: só existem se acrescentam algo além do nome (resolução de ref, sincronização) e sempre gravam keywords da Mainframe3270. |
| Agente prefere `fill`/`press` e esquece de verificar a tela | `press` devolve a tela; as instruções (E12) mantêm a regra de descrever o que mudou. |

## Fora de escopo

MCP; Linux/s3270/x3270; lib 3270 própria; relatórios próprios/Allure; TN3270E e DBCS no simulador; execução sem supervisão; trace do emulador.

## Definições pendentes

Herdadas do incremento 1 e acompanhadas no [E13](E13-validacao-banco.md): política do Copilot, pacotes no repositório interno, liberação do wc3270, interface e codepage do primeiro alvo, credenciais de teste, transação do piloto.

## Referências

- [Playwright MCP: ferramentas](https://github.com/microsoft/playwright-mcp)
- [Robot Framework Mainframe3270](https://marketsquare.github.io/Robot-Framework-Mainframe-3270-Library/)
- [Scripting do wc3270/ws3270 (`ReadBuffer`)](https://x3270.bgp.nu/Windows/wc3270-script.html)
- [Robot Framework User Guide](https://robotframework.org/robotframework/latest/RobotFrameworkUserGuide.html)
