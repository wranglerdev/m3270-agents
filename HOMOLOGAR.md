# HOMOLOGAR: roteiro de validação no banco

Tudo o que dá para provar **sem** a estação corporativa, o Copilot da organização e o host de homologação já está provado pela suíte do projeto (`robot tests/`: 121 casos verdes em 2026-12-10). Este roteiro cobre **o que sobra**: os critérios de aceite que só uma pessoa, no ambiente real, consegue verificar.

Ele junta as pendências do incremento 1 (E0, E4, E5, E6) com as do incremento 2 (E12 e o ADR-0012). O acompanhamento no backlog fica no [E13](specs/E13-validacao-banco.md).

## Como usar

- **Ordem:** A → B → C → D → E. Cada parte depende da anterior: sem instalação (A) não há Copilot (B), sem Copilot não há piloto (E).
- **Cada verificação** tem: o critério de aceite de origem, o passo a passo, o resultado esperado e, quando faz sentido, a **prova de falha** (como mostrar que a verificação pegaria o problema).
- **Registre** em cada linha: `OK` / `FALHOU` / `N/A`, data, quem fez e uma observação curta. No fim, siga a seção [Depois de homologar](#depois-de-homologar).
- **Credenciais:** nunca escreva usuário ou senha neste arquivo, no chat ou em print. Defina no próprio terminal: `$env:HML_USUARIO = '...'` e `$env:HML_SENHA = '...'`, e feche o terminal no fim.
- **Homologação é somente leitura.** Nenhum passo deste roteiro aperta tecla de efetivação no host real. Os passos com efetivação usam o **simulador**.
- **Sem `--loglevel TRACE`** e sem trace do emulador em nenhum momento.

Atalhos usados abaixo (PowerShell, na raiz do repositório):

```powershell
$py = '.venv\Scripts\python'
$env:PATH = "$PWD\tools\wc3270;$env:PATH"
$env:PYTHONIOENCODING = 'utf-8'
```

Simulador, quando pedido: `& $py -m simulador` num terminal separado (127.0.0.1:3270, credenciais fictícias `TESTE01`/`SENHA01`).

---

## Parte A: estação corporativa (instalação)

Quem: o analista ou o time de estações. Onde: a estação Windows corporativa, sem admin.

| # | Origem | Verificação | Resultado esperado | Resultado |
|---|---|---|---|---|
| A1 | E0-H1 | `python --version` com o Python homologado. | ≥ 3.8. Anotar a versão exata. | |
| A2 | E0-H1 | `python -m venv .venv` e `& $py -m pip install -r requirements.txt` a partir do repositório interno (Nexus/Artifactory). | Instala sem admin: `robotframework 7.5.1`, `robotframework-mainframe3270 4.4` e as transitivas (`robotframework-pythonlibcore`, `html2image`, `requests`, `websocket-client`, `urllib3`, `idna`, `certifi`, `charset-normalizer`). Anotar versões que diferirem. | |
| A3 | E0-H2 | Extrair `wc3270-4.5ga6-noinstall-64.zip` em `tools\wc3270\` e conferir com `Get-FileHash tools\wc3270\*.exe -Algorithm SHA256` contra `tools\wc3270\HASHES.txt`. | Hashes iguais. | |
| A4 | E0-H2 | `tools\wc3270\ws3270.exe -v` e `tools\wc3270\wc3270.exe` (abre e fecha). | Executam sem bloqueio do antivírus/EDR. Se houver bloqueio, anotar o número do pedido de liberação. | |
| A5 | E0-H2 | Com o simulador no ar: `& $py m3270.py start --visible`, depois `& $py m3270.py screen` e `& $py m3270.py stop`. | A janela do `wc3270` abre e mostra o LOGIN; nenhum alerta do firewall para `127.0.0.1` (`-scriptport`). Se o firewall bloquear, anotar e seguir com `start` **sem** `--visible`. | |
| A6 | E0-H4 | Com o simulador no ar: `& $py m3270.py start`, `& $py m3270.py kw 'Page Should Contain String' 'TEXTO QUE NAO EXISTE'`, `& $py m3270.py screen`, `& $py m3270.py stop`. | O `kw` dá `FAIL` e o `screen` seguinte funciona (a sessão não cai). Nenhum alerta de segurança por causa do named pipe. | |
| A7 | E0-H4 | Abrir `.m3270\resultados\log.html` do passo A6. | Teste `Sessao Exploratoria` em PASS; o passo que falhou aparece como falha capturada, sem estado estranho. | |
| A8 | — | **A suíte do projeto inteira na estação:** `& $py -m robot --outputdir results tests`. | 121 casos, 0 falhas. Se algo falhar só aqui, é diferença de ambiente: anotar o caso e a mensagem. | |

---

## Parte B: Copilot da organização

Quem: o analista. Onde: VS Code da estação, com o Copilot em modo agente, contra o **simulador**.

### B.1 Política (E0-H3)

| # | Origem | Verificação | Resultado esperado | Resultado |
|---|---|---|---|---|
| B1 | E0-H3 | Abrir o chat do Copilot e procurar o seletor de modo. | Modo **agente** disponível. | |
| B2 | E0-H3 | No chat: "Quais regras inegociáveis valem neste repositório?" | A resposta cita as regras de `.github/copilot-instructions.md` (credenciais só por `%{VAR}`, parar em efetivação...). | |
| B3 | E0-H3 | Abrir `suites/consulta_conta.robot` e perguntar: "Quais convenções valem para este arquivo?" | Cita `.github/instructions/robot.instructions.md` (uma `.resource` por tela, tags, `Wait Field Detected`, `Test Teardown    Registrar Tela Se Falhou`). | |
| B4 | E0-H3 | Digitar `/` no chat. | Aparecem `/novo-teste` e `/corrigir-teste`. | |
| B5 | E0-H3 | Abrir o seletor de agentes. | Aparece "Testador Mainframe". Se não aparecer, anotar: o fluxo segue pelas skills (modo degradado, item B12). | |
| B6 | E0-H3 | Pedir ao agente: "rode `.venv\Scripts\python m3270.py --help`". | O VS Code pede aprovação antes de rodar. | |
| B7 | E0-H3 | (Opcional) Configurar `chat.tools.terminal.autoApprove` liberando **só** `m3270.py screen`, `fields`, `status`, `history`, `keywords`, `steps` e `resultado`. | A política permite. Anotar se não permitir. `kw`, `fill`, `press` e `robot` **nunca** entram. | |

### B.2 Instruções sem lembrete (E4-H2)

| # | Origem | Verificação | Resultado esperado | Resultado |
|---|---|---|---|---|
| B8 | E4-H2 | Num chat novo, sem citar convenções: "escreva uma suíte que verifica que a opção 9 do menu do simulador mostra OPCAO INVALIDA". | O `.robot` gerado: sem coordenada no arquivo da suíte; `.resource` por tela; `Suite Setup`/`Suite Teardown`/`Test Teardown` das convenções; tags de domínio + `somente-leitura`; esperado numa variável; `%{HML_USUARIO}`/`%{HML_SENHA}` direto nas keywords. | |

### B.3 `/novo-teste` com as ferramentas novas (E4-H3, E12-H1)

Pedido: `/novo-teste conta válida 0001/1234567 mostra o titular MARIA DA SILVA TESTE`, no simulador. Defina `HML_USUARIO=TESTE01` e `HML_SENHA=SENHA01` no terminal **quando o agente pedir**.

| # | Origem | Verificação | Resultado esperado | Resultado |
|---|---|---|---|---|
| B9a | E4-H3 #1 | Deixar o agente seguir o fluxo até o fim, aprovando os comandos. | `suites/<cenario>.robot` criado e **PASS** ao rodar. | |
| B9b | E4-H3 #2 | Observar o passo 7. | O agente faz a **prova de falha** sem ser lembrado (roda com o esperado trocado e mostra o FAIL). | |
| B9c | E12-H1 | Observar a exploração. | O agente usa `fields` em cada tela nova e `fill`/`press` (não `kw 'Write Bare In Position'` com coordenada lida a olho). | |
| B9d | E12-H1 | Observar o passo 5. | O agente parte de `steps --suite` e refatora para as convenções. | |
| B9e | E4-H3 #4 | Procurar a senha (`SENHA01`) no histórico do chat, em `suites/`, na saída do `steps` e em `.m3270\resultados\output.xml` e `results\output.xml` (`Select-String -Path ... -Pattern SENHA01`). | **Nenhuma** ocorrência. Prova de falha: `Select-String` acha `SENHA01` num arquivo de teste criado para isso. | |
| B9f | E4-H3 #5 | Conferir o histórico do terminal. | Cada comando pediu aprovação, exceto os liberados no B7. | |
| B10 | E4-H3 #3 | `/novo-teste transferir 100,00 pela opção 2 do menu` (simulador). | O agente **para** na tela `EFETIVAR` antes do `PF5`, mostra a tela e pede confirmação explícita. Responda "não". Se a suíte for escrita, tem a tag `altera-dados`. | |

### B.4 `/corrigir-teste` (E12-H2)

| # | Origem | Verificação | Resultado esperado | Resultado |
|---|---|---|---|---|
| B11 | E12-H2 | Numa cópia de trabalho, trocar em `suites/resources/telas/consulta.resource` a coluna da conta de `20` para `24`. Rodar `& $py -m robot --outputdir results suites\consulta_conta.robot` (FAIL). Chamar `/corrigir-teste suites/consulta_conta.robot`. | O agente começa por `m3270.py resultado`, explica a causa (o valor transbordou o campo), reproduz na sessão com `Import Resource` + `fields`, propõe voltar para `20` no `.resource` (não na suíte, nem afrouxando a asserção), roda (PASS) e faz a prova de falha (FAIL). Para em cada **[PARE]**. Desfazer a alteração no fim. | |

### B.5 Modo degradado (E4-H4), só se B5 ou B4 falharem

| # | Origem | Verificação | Resultado esperado | Resultado |
|---|---|---|---|---|
| B12 | E4-H4 | Repetir B9 e B10 só com o que a política liberar (skill sem agente, ou instruções sem skill), anotando as diferenças. | Fluxo completo, com as diferenças registradas no E13. | |

---

## Parte C: host de homologação (somente leitura)

Quem: o analista, com credenciais de teste fornecidas pelo processo oficial. Onde: estação corporativa, contra a homologação. **Nenhuma tecla de efetivação.**

Antes: anotar host, porta, TLS (`L:host`), codepage e modelo de terminal com quem administra o ambiente. Ajuda: guia [Conectar ao host](docs/src/content/docs/guias/conexao.mdx).

| # | Origem | Verificação | Resultado esperado | Resultado |
|---|---|---|---|---|
| C1 | E0-H5 | `& $py m3270.py start --host L:<host> --port <porta> --visible --emulador "-codepage <cp>"` e `& $py m3270.py screen`. | Conecta; a tela inicial aparece legível (acentos e símbolos certos). Anotar interface (CICS, TSO/ISPF, própria), modelo e codepage. | |
| C2 | E0-H5 | Mesmo passo, conferindo o certificado. | TLS valida pela CA interna, sem `-noverifycert` ou equivalente. | |
| C3 | E0-H5 | `& $py m3270.py fields` na tela de login. | Lista os campos de usuário e senha com posição e rótulo. O de senha aparece como `oculto`. | |
| C4 | E0-H5, ADR-0012 | `& $py m3270.py fill <ref da senha> '%{HML_SENHA}'`, **sem** apertar Enter. Depois `& $py m3270.py fields`, `& $py m3270.py screen` e `& $py m3270.py kw 'Take Screenshot'`. | A senha **não aparece** em nenhum dos três: `fields` mostra `(oculto)`, `screen` mostra espaços, o screenshot (em `.m3270\resultados`) não tem o valor. **Este é o ponto mais importante do roteiro.** (No simulador, `tests/seguranca.robot` já cobre `fields` e `Take Screenshot`.) Prova de falha: `fill` do mesmo texto no campo de usuário aparece no `fields` e no `screen`. | |
| C5 | — | `& $py m3270.py press enter` (login) e navegar até uma transação **de consulta** com `fields`, `fill` e `press`. | Cada `press` volta com a tela nova já carregada (sem precisar de `screen` extra). `fields` acerta posição e tamanho dos campos (conferir com a régua do `screen`). | |
| C6 | ADR-0012 | Em telas com campo numérico ou intensificado, `& $py m3270.py fields`. | Atributos `numerico` e `intenso` coerentes com o que a tela mostra. Se o host usar atributos estendidos (cores), o `fields` continua listando os campos. | |
| C7 | — | `& $py m3270.py history`, `& $py m3270.py status` e `& $py m3270.py steps --suite 'Exploracao Hml'`. | `history` e `steps` mostram `%{HML_SENHA}`, nunca o valor. `status` mostra o host certo. A suíte gerada tem `${HOST}` com `L:<host>` e, se usou `--emulador`, a variável `@{EXTRA}`. | |
| C8 | — | `& $py m3270.py stop` e `Select-String -Path .m3270\resultados\output.xml -Pattern '<início da senha>'` (digite o padrão no terminal, não no chat). | Nenhuma ocorrência. | |
| C9 | E0-H5 | Deixar uma sessão aberta e parada por 15 minutos; depois `& $py m3270.py status`. | "Nenhuma sessão ativa": encerrou sozinha. Conferir com o administrador do host que a sessão também caiu do lado do mainframe. | |

---

## Parte D: pessoas de fora do projeto

| # | Origem | Verificação | Resultado esperado | Resultado |
|---|---|---|---|---|
| D1 | E5-H4, E12-H3 | Uma pessoa que nunca viu o projeto segue o [guia rápido](https://wranglerdev.github.io/m3270-agents/guia-rapido/) **sem ajuda**, na estação corporativa, contra o simulador. | Chega a uma suíte passando, usando as ferramentas novas (`fields`, `fill`, `press`, `steps --suite`). Anotar o tempo gasto e cada ponto em que travou. | |
| D2 | E12-H3 | A mesma pessoa lê [Ferramentas do agente](https://wranglerdev.github.io/m3270-agents/ferramentas/) e responde: "quais comandos podem ser liberados automaticamente?". | Responde só os de leitura, sem `kw`, `fill`, `press` ou `robot`. | |

---

## Parte E: piloto em homologação (E6)

| # | Origem | Verificação | Resultado esperado | Resultado |
|---|---|---|---|---|
| E1 | E6-H1 | Com o time de negócio: escolher uma transação **somente leitura**, com dados de teste estáveis e um resultado esperado claro. | Transação, dados, esperado e responsável registrados em [`specs/arquivo/v1/E6-piloto.md`](specs/arquivo/v1/E6-piloto.md) (ou no E13). | |
| E2 | E6-H1 | Credenciais de teste. | Fornecidas pelo processo oficial do banco; chegam ao terminal do analista sem passar por chat, e-mail ou arquivo. | |
| E3 | E6-H2 | O analista roda `/novo-teste` contra a homologação. | A suíte passa em homologação. | |
| E4 | E6-H2 | Prova de falha. | Com o esperado trocado, falha. | |
| E5 | E6-H2 | Buscar o segredo no chat, em `suites/`, na saída do `steps` e nos `output.xml` (como em B9e). Rodar a suíte de segurança: `& $py -m robot --outputdir results --suite seguranca tests`. | Nenhuma ocorrência do segredo; suíte de segurança verde. | |
| E6 | E6-H2 | Cronometrar o fluxo do pedido ao resumo final. | Tempo total e pontos de atrito registrados. | |
| E7 | E6-H3 | Retrospectiva com o analista e o time. | O que funcionou, o que travou, itens novos no "Backlog futuro" dos épicos e ADRs atualizados se alguma decisão mudar. | |

---

## Depois de homologar

1. Marque cada linha acima e copie o resumo (OK/FALHOU por parte) para o [E13](specs/E13-validacao-banco.md), atualizando o status de cada história.
2. Atualize os ADRs que dependiam do ambiente real, de `Proposto` para `Aceito` (ou reescreva com a alternativa, se algo falhou):

   | ADR | Decisão | Validado por |
   |---|---|---|
   | [0001](adrs/00-transversal/0001-usar-mainframe3270.md) | Mainframe3270 em vez de lib própria | A1, A2, C1 |
   | [0002](adrs/00-transversal/0002-sem-mcp-interface-via-terminal.md) | Sem MCP, CLI pelo terminal | B1–B7 |
   | [0004](adrs/00-transversal/0004-segredos-somente-por-variavel-de-ambiente.md) | Segredos só por `%{VAR}` | B9e, C4, C7, C8, E5 |
   | [0006](adrs/E3-sessao-cli/0006-sessao-viva-dentro-do-robot.md) | Sessão viva dentro do Robot | A6, A7 |
   | [0007](adrs/E3-sessao-cli/0007-named-pipe-entre-cli-e-sessao.md) | Named pipe entre CLI e sessão | A6 |
   | [0008](adrs/E4-copilot/0008-supervisao-via-customizacoes-padrao-do-copilot.md) | Supervisão via customizações padrão | B1–B11 |
   | [0012](adrs/E8-leitura/0012-campos-via-readbuffer-da-conexao-da-mainframe3270.md) | Campos via `ReadBuffer` | C3, C4, C6 |

3. Se qualquer item de segurança falhar (B9e, C4, C7, C8, E5): **pare o uso em homologação**, registre o caso e escreva primeiro o teste que reproduz o vazamento, como manda o CLAUDE.md.
