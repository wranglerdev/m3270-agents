# E3: Sessão viva + CLI `m3270`

**Status:** Concluído · **Depende de:** E1 · **ADRs:** [0006](../../../adrs/E3-sessao-cli/0006-sessao-viva-dentro-do-robot.md), [0007](../../../adrs/E3-sessao-cli/0007-named-pipe-entre-cli-e-sessao.md), [0004](../../../adrs/00-transversal/0004-segredos-somente-por-variavel-de-ambiente.md)

**Objetivo:** o agente explora telas pelo terminal, um comando por vez, usando **as mesmas keywords** da suíte final. O que funcionou sai pronto como passos `.robot`.

**Componentes:**
- `m3270.py`: CLI, só stdlib (~190 linhas, com o help). Formata e repassa.
- `sessao/sessao.robot` + `sessao/SessaoViva.py`: sessão Robot viva (~75 linhas). Escuta o named pipe, executa com `BuiltIn().run_keyword` e mantém o diário.

| Comando | O que faz |
|---|---|
| `m3270 start [--host H] [--port P] [--visible] [--timeout S] [--ocioso S] [--emulador "ARGS"]` | Sobe a sessão Robot em segundo plano, que abre a conexão. |
| `m3270 screen` | Tela atual com régua de colunas, números de linha e cursor. Somente leitura. |
| `m3270 kw "<Keyword>" [args...]` | Executa uma keyword na sessão. Devolve `PASS`/`FAIL` + mensagem + tela. |
| `m3270 steps` | Passos bem-sucedidos como linhas `.robot`, com argumentos não resolvidos. |
| `m3270 stop` | Encerra a sessão. O Robot gera o `log.html` da exploração. |

---

### E3-H1: `start` e `stop`
**Status:** Concluído
`start` sobe `robot sessao/sessao.robot` em segundo plano e retorna quando a conexão está pronta. `stop` encerra a sessão e informa onde está o `log.html`.

**Critérios de aceite:**
- `tests/cli.robot` › Start Conecta Ao Simulador E Retorna
- `tests/cli.robot` › Start Com Sessao Ja Ativa Falha Com Mensagem Clara
- `tests/cli.robot` › Start Com Host Inacessivel Falha Dentro Do Timeout
- `tests/cli.robot` › Stop Encerra A Sessao E Gera Log
- `tests/cli.robot` › Comando Sem Sessao Ativa Orienta A Rodar Start

### E3-H2: `screen`
**Status:** Concluído
Mostra a tela com régua de colunas (1–80), números de linha (1–24) e a posição do cursor (1-based, como na Mainframe3270).

**Critérios de aceite:**
- `tests/cli.robot` › Screen Mostra A Tela De Login Com Regua
- `tests/cli.robot` › Screen Informa A Posicao Do Cursor

### E3-H3: `kw`
**Status:** Concluído
Executa qualquer keyword da Mainframe3270 (ou do BuiltIn) na sessão. Uma falha retorna `FAIL` + mensagem e não derruba a sessão.

**Critérios de aceite:**
- `tests/cli.robot` › Kw Executa Keyword E Retorna PASS Com A Tela
- `tests/cli.robot` › Kw Com Keyword Que Falha Retorna FAIL E Mantem Sessao
- `tests/cli.robot` › Kw Com Keyword Inexistente Retorna FAIL
- `tests/cli.robot` › Kw Converte Argumentos Numericos Como O Robot

### E3-H4: `steps`
**Status:** Concluído
Imprime só os passos com `PASS`, na ordem, como linhas `.robot` (separador de 4 espaços), com os argumentos exatamente como foram digitados.

**Critérios de aceite:**
- `tests/cli.robot` › Steps Lista Somente Passos Bem Sucedidos
- `tests/cli.robot` › Steps Gera Linhas Robot Validas *(colar num teste e rodar → PASS)*
- `tests/seguranca.robot` › Steps Nunca Contem O Valor De Um Segredo
- `tests/seguranca.robot` › Output Da Sessao Nunca Contem O Valor De Um Segredo

### E3-H5: Proteção da sessão
**Status:** Concluído
Named pipe por usuário com `authkey` aleatória em `.m3270/`. A sessão encerra após 15 min sem comandos.

**Critérios de aceite:**
- `tests/seguranca.robot` › Cliente Sem Authkey E Recusado
- `tests/seguranca.robot` › Sessao Ociosa Encerra Sozinha *(timeout configurável para o teste)*

### E3-H6: Argumentos do emulador
**Status:** Concluído
Hosts de banco pedem codepage, proxy e outras opções do wc3270/ws3270. `--emulador "-codepage cp275"` repassa os argumentos (separados por espaço) ao `extra_args` do `Open Connection`. Surgiu ao escrever o guia de conexão.

**Critérios de aceite:**
- `tests/cli.robot` › Start Repassa Argumentos Ao Emulador
- `tests/cli.robot` › Start Com Argumento De Emulador Invalido Falha

---

## Notas de implementação

- **Um pipe por usuário e pasta de trabalho** (`m3270-<usuário>-<hash da pasta>`). O estado (`authkey`, logs, `resultados/`) fica em `.m3270/` na pasta onde o comando roda. Isso isolou os testes da sessão do usuário sem nenhuma configuração.
- **Argumentos da keyword** são lidos com `argparse.REMAINDER`: valores começando com `-` não viram opções da CLI.
- **PowerShell:** use aspas simples em `'%{HML_SENHA}'` e `'${VAR}'`. Com aspas duplas, o PowerShell expande `${VAR}` antes de a CLI receber. Isso vai para as instruções do Copilot (E4).
- **Prova de falha da segurança:** reintroduzir o `replace_variables` antes do `run_keyword` faz `Steps Nunca Contem...` e `Output Da Sessao Nunca Contem...` falharem.
- **Modo visível** (`--visible`) validado à mão: o `wc3270` abre e acompanha os comandos.

## Backlog futuro
- `m3270 fields`: listar os campos de entrada da tela (via `ReadBuffer`).
- Gravar uma navegação feita pelo analista no wc3270 e transformar em `steps`.
