# E8: Leitura estruturada da tela

**Status:** Concluído · **Depende de:** E7 · **ADR:** [0012](../adrs/E8-leitura/0012-campos-via-readbuffer-da-conexao-da-mainframe3270.md)

**Objetivo:** o equivalente ao `browser_snapshot` e ao console do Playwright MCP. O agente deixa de deduzir campos e coordenadas lendo a régua e passa a receber a lista de campos com uma **ref** estável, além do estado da sessão e do histórico de comandos.

| Comando | O que faz |
|---|---|
| `m3270 fields` | Campos de entrada da tela: ref, linha, coluna, tamanho, atributos e rótulo. Somente leitura. |
| `m3270 status` | Host, porta, conectado ou não, tempo até encerrar por ociosidade, passos no diário. Somente leitura. |
| `m3270 history [-n N]` | Últimos comandos da sessão, inclusive os que falharam, com status e mensagem. Somente leitura. |
| `m3270 keywords [filtro]` | Keywords disponíveis na sessão, com argumentos. Somente leitura. |

---

### E8-H1: `fields`
**Status:** Concluído
Lê o buffer com `ReadBuffer` (ADR-0012) e lista só os campos **não protegidos**, em ordem de tela. Ref = `c1`, `c2`... por ordem de tela; é recalculada a cada leitura, então vale enquanto a tela não muda. Atributos: `oculto`, `numerico`, `intenso`, `modificado`. Rótulo: texto protegido imediatamente à esquerda, na mesma linha. **Conteúdo de campo oculto nunca aparece** (mostra `(oculto)`).

```
ref  linha  col  tam  atributos         rótulo     conteúdo
c1   10     20   8                      USUARIO:   TESTE01
c2   11     20   8    oculto            SENHA..:   (oculto)
```

**Critérios de aceite:**
- `tests/cli.robot` › Fields Lista Os Campos Do Login Com Posicao E Rotulo
- `tests/cli.robot` › Fields Mostra Atributo Numerico *(tela CONSULTA, E7-H1)*
- `tests/cli.robot` › Fields Sem Sessao Orienta A Rodar Start
- `tests/seguranca.robot` › Fields Nunca Mostra Conteudo De Campo Oculto *(prova de falha: desligar o filtro faz o caso falhar)*

### E8-H2: `status`
**Status:** Concluído
Para o agente saber se a sessão ainda existe antes de agir, e quanto tempo falta para ela encerrar sozinha.

**Critérios de aceite:**
- `tests/cli.robot` › Status Mostra Host Porta E Passos
- `tests/cli.robot` › Status Mostra Tempo Ate Encerrar Por Ociosidade
- `tests/cli.robot` › Status Sem Sessao Informa E Retorna Codigo De Erro

### E8-H3: `history`
**Status:** Concluído
O `steps` só guarda o que deu PASS. O `history` mostra tudo, na ordem, com a mensagem de falha: é o que o agente consulta para entender por que um passo não funcionou. Argumentos como foram digitados (`%{VAR}`, nunca o valor).

**Critérios de aceite:**
- `tests/cli.robot` › History Inclui Passos Que Falharam Com Mensagem
- `tests/cli.robot` › History Limita Aos Ultimos N
- `tests/seguranca.robot` › History Nunca Contem O Valor De Um Segredo

### E8-H4: `keywords`
**Status:** Concluído
Lista as keywords das bibliotecas e resources importados **na sessão** (Mainframe3270, BuiltIn e o que vier de `Import Resource`, ver E9-H3), com a assinatura. Com `filtro`, só as que contêm o texto. Evita o agente inventar nome ou argumento de keyword.

**Critérios de aceite:**
- `tests/cli.robot` › Keywords Lista As Da Mainframe3270 Com Argumentos
- `tests/cli.robot` › Keywords Filtra Por Texto
- `tests/cli.robot` › Keywords Inclui Resource Importado Na Sessao

---

## Backlog futuro
- `screen --diff`: destacar o que mudou desde a tela anterior.

## Notas de implementação

- O `ReadBuffer` devolve o conteúdo digitado em campo oculto (ver ADR-0012). O filtro fica em `ler_campos()`, na `SessaoViva.py`. Prova de falha feita: sem o filtro, `Fields Nunca Mostra Conteudo De Campo Oculto` falha.
- As mensagens de falha (do `kw` e do `history`) passam por um mascaramento: o valor de cada `%{VAR}` usado nos argumentos volta a ser a referência. Prova de falha feita com `History Nunca Contem O Valor De Um Segredo`. Isso **não** protege o `output.xml` da exploração: asserção sobre segredo continua proibida.
- O `status` reinicia a contagem de ociosidade, como qualquer comando. Por isso mostra também há quanto tempo a sessão estava ociosa antes dele.
- O `Run Process` do Robot trava quando a saída enche o pipe. Testes com saída grande (`keywords` sem filtro) mandam o stdout para arquivo.
