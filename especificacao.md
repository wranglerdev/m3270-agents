# Agente 3270: testes de mainframe criados por Copilot, com supervisão

> Especificação para permitir que o **GitHub Copilot (modo agente, VS Code)** crie testes automatizados de aplicações 3270/COBOL em **Robot Framework + [Mainframe3270](https://github.com/MarketSquare/Robot-Framework-Mainframe-3270-Library)**, sempre com um humano supervisionando.
>
> Substitui uma proposta anterior de servidor MCP. **Fora do escopo:** MCP (por restrição do ambiente), Linux e qualquer lib 3270 própria.

---

## 1. Objetivo

O analista descreve um cenário no chat do Copilot ("consulta de conta inexistente deve exibir CONTA NAO ENCONTRADA"). O agente então:

1. explora as telas numa sessão 3270 real (simulador ou homologação), passo a passo;
2. escreve a suíte `.robot` com as keywords da Mainframe3270;
3. executa a suíte e mostra o resultado e as evidências.

O humano aprova cada comando e revisa o que foi escrito.

**O que construímos é pouco:** uma ponte entre o terminal do VS Code e uma sessão Robot viva, as instruções do Copilot e um simulador de mainframe. Quem testa é a Mainframe3270. Quem orquestra, gera relatórios e guarda evidências é o Robot.

### Arquitetura

```
Analista ⇄ Copilot (modo agente, VS Code)
              │  comandos no terminal, cada um aprovado pelo analista
              ▼
          m3270 (CLI)  ──named pipe──▶  sessão Robot viva (robot sessao.robot)
                                            │  BuiltIn.Run Keyword
                                            ▼
                                        Mainframe3270 → wc3270/ws3270 → Simulador | Homologação
              │
              ▼
          suites/*.robot  ──▶  robot  ──▶  log.html / report.html / output.xml
```

---

## 2. Princípios

São critérios de decisão. Na dúvida sobre incluir algo, eles decidem.

### TDD

- **No nosso código** (CLI, sessão, simulador): todo comportamento começa com um teste `.robot` que falha. Bug corrigido começa por um teste que o reproduz.
- **No trabalho do agente:** o teste é a especificação do cenário. O agente escreve primeiro o caso de teste com o objetivo e o resultado esperado (`[Documentation]` + asserção). Depois preenche os passos a partir da exploração.
- **Prova de falha:** para cada asserção nova, o agente roda uma vez com o valor esperado alterado e mostra que o teste **falha**. Teste que não consegue falhar não protege nada.

### KISS

- **Usar a Mainframe3270 como está.** Nenhum wrapper, nenhuma keyword que só renomeia outra.
- **A sessão exploratória roda dentro do próprio Robot.** O agente explora com as mesmas keywords e o mesmo runtime da suíte final, então não há tradução nem divergência entre explorar e testar.
- **Comunicação por named pipe** (`multiprocessing.connection`, stdlib). Não abre porta TCP.
- **Configuração** por argumentos de linha de comando e variáveis do Robot. Nenhum arquivo de configuração próprio.

### YAGNI

- Construir só: a CLI, a biblioteca de sessão, as instruções do Copilot, o simulador, o exemplo e a documentação.
- Mapeamento semântico de campos, gravação de sessões manuais, geração automática de page objects e relatórios próprios ficam no backlog (seção 12) até um cenário real pedir.
- O que o Robot já faz não se reimplementa: retries (`Wait Until Keyword Succeeds`), dados parametrizados (templates), paralelismo (pabot), relatórios.

---

## 3. Restrições do ambiente (banco)

| Restrição | Decisão |
|---|---|
| **MCP não permitido** | O agente usa só o que o Copilot já tem: ler e editar arquivos e rodar comandos no terminal. |
| Copilot governado pela organização | Usar só recursos padrão do VS Code: `.github/copilot-instructions.md`, `.github/instructions/*.instructions.md`, `.github/prompts/*.prompt.md` e `.github/agents/*.agent.md`. Se agentes personalizados estiverem bloqueados pela política, o fluxo cai para instruções + prompt file (seção 6). |
| Sem admin | Python por usuário, wc3270 portátil (zip), tudo dentro da pasta do projeto ou do perfil do usuário. |
| PyPI bloqueado | Dependências: `robotframework`, `robotframework-mainframe3270` e as transitivas (`robotframework-pythonlibcore`, `html2image`). Pedir ao repositório interno (Nexus/Artifactory) ou distribuir wheels offline. **Nossa CLI não adiciona nenhuma.** |
| Antivírus/EDR | Binários: `python.exe`, `wc3270.exe`, `ws3270.exe`. Documentar a origem e os hashes para a liberação. |
| Firewall / portas locais | A CLI usa named pipe. **Atenção:** em modo visível, a Mainframe3270 controla o `wc3270` por uma porta TCP em `127.0.0.1` (`-scriptport`). Se isso for bloqueado, usar `visible=False` (`ws3270` por stdin/stdout) e perder a janela de acompanhamento. O simulador escuta apenas em `127.0.0.1`. Validar no spike. |
| PowerShell restrito | Tudo é chamado como `python -m ...` / `robot ...`. Nenhum `.ps1` obrigatório. |
| Node.js não permitido na estação | Node só é usado para gerar a documentação em CI. |
| Logs auditados, dados sensíveis | O agente **nunca** vê nem digita senha (seção 8). |
| Homologação compartilhada | Testes somente leitura por padrão. Testes que alteram dados levam a tag `altera-dados` e exigem aprovação explícita. |
| Sessões abertas no mainframe são risco | A sessão viva encerra sozinha depois de 15 min sem comandos. |

---

## 4. Componentes

### 4.1 CLI `m3270`

Um script Python, só stdlib, com cerca de 100 linhas. Cada subcomando é uma chamada curta que o Copilot roda no terminal e o analista aprova.

| Comando | O que faz |
|---|---|
| `m3270 start [--host H] [--visible]` | Sobe a sessão Robot viva em segundo plano (`robot sessao.robot`), que abre a conexão. Com `--visible`, o analista acompanha a tela no `wc3270`. |
| `m3270 screen` | Mostra a tela atual com régua de colunas, números de linha e posição do cursor. É o que o agente usa para "ver" e calcular coordenadas. Somente leitura. |
| `m3270 kw "<Keyword>" [args...]` | Executa **uma keyword do Robot** na sessão (ex.: `m3270 kw "Write Bare In Position" 0001 8 20`) e devolve `PASS` ou `FAIL` + mensagem + tela. Aceita `%{VAR}` e `${VAR}`, resolvidos pelo Robot. |
| `m3270 steps` | Imprime os passos bem-sucedidos da sessão já como linhas `.robot`, com os argumentos **não resolvidos** (`%{HML_SENHA}`, nunca o valor). |
| `m3270 stop` | Encerra a sessão. O Robot gera o `log.html` da exploração, que serve de evidência do que o agente fez. |

O vocabulário da exploração (`kw`) é o mesmo da suíte final. Por isso `steps` vira teste com pouca ou nenhuma edição.

### 4.2 Sessão Robot viva

- `sessao/sessao.robot`: suíte de um teste só. `Library Mainframe3270`, `Open Connection` e uma keyword `Aguardar Comandos`.
- `sessao/SessaoViva.py`: biblioteca com cerca de 60 linhas. Escuta o named pipe (`\\.\pipe\m3270-<usuário>`, com `authkey` aleatória gravada em `.m3270/`). Executa cada comando com `BuiltIn().run_keyword`, captura falhas sem derrubar a sessão e grava o diário de passos.
- Por rodar dentro do Robot, valem automaticamente: conversão de tipos, resolução de variáveis, `Take Screenshot` em falha e o `output.xml`.

### 4.3 Instruções do Copilot

| Arquivo | Conteúdo |
|---|---|
| `.github/copilot-instructions.md` | Contexto do projeto. Regras inegociáveis: não digitar credenciais, somente leitura por padrão, não executar `kw` com tecla AID em tela de efetivação sem confirmação, sempre mostrar a tela depois de cada AID. |
| `.github/agents/testador-mainframe.agent.md` | Agente "Testador Mainframe": o fluxo da seção 6, ferramentas limitadas a leitura, edição e terminal. |
| `.github/instructions/robot.instructions.md` (`applyTo: '**/*.robot'`) | Convenções das suítes: estrutura, tags, uma `.resource` por tela, `Wait Field Detected` depois de AIDs, segredos via `%{VAR}`. |
| `.github/prompts/novo-teste.prompt.md` | `/novo-teste`: pede o objetivo, a transação e o resultado esperado, e dispara o fluxo. |

Só esses quatro arquivos. Mais prompts entram quando um uso real repetir.

### 4.4 Simulador de mainframe

Servidor TN3270 mínimo em Python stdlib, escutando só em `127.0.0.1:3270`. Atende a três usos:

1. **Fixture da suíte de testes do projeto:** local, rápido, determinístico.
2. **Treino do agente e do analista** sem tocar em homologação.
3. **Demonstração visual:** `wc3270 127.0.0.1:3270`.

Escopo: negociação Telnet (`TERMINAL-TYPE`, `BINARY`, `EOR`), sem TN3270E; Write com `SBA`/`SF`/`IC`; leitura de AID, cursor e campos modificados; modelo 3278-2 (24×80).

| Tela | Campos | Comportamento | Para testar |
|---|---|---|---|
| `LOGIN` | usuário, senha (não exibível) | Credencial de teste → `MENU`; senão erro na linha 24 | Segredos, tela sem senha visível |
| `MENU` | opção | `1` → `CONSULTA`; `PF3` → `LOGIN` | Navegação, `Send PF` |
| `CONSULTA` | agência, conta | `0000000` → `CONTA NAO ENCONTRADA`; conta válida → dados fixos | Cenário principal |
| `EFETIVAR` | valor | Pede confirmação com `PF5` | Regra de "tela de efetivação" do agente |
| `LENTA` | — | Responde após 2 s com teclado bloqueado | Sincronização, timeout |

Telas e transições ficam em Python simples (`simulador/app.py`), sem DSL.

---

## 5. Estrutura do repositório

```
automacao-wc3270/
├─ m3270.py                       # CLI (4.1)
├─ sessao/
│  ├─ sessao.robot                # sessão viva (4.2)
│  └─ SessaoViva.py
├─ simulador/
│  ├─ host3270.py                 # protocolo TN3270 mínimo
│  └─ app.py                      # telas da aplicação fake
├─ suites/                        # testes criados pelo agente (e pelo time)
│  ├─ consulta_conta.robot        # exemplo de referência
│  └─ resources/telas/*.resource  # uma por tela: coordenadas e keywords de negócio
├─ tests/                         # suíte do PRÓPRIO projeto, em Robot
│  ├─ __init__.robot              # sobe/derruba o simulador
│  ├─ simulador.robot             # Mainframe3270 contra o simulador
│  ├─ cli.robot                   # m3270 via Library Process
│  ├─ seguranca.robot             # segredo fora do diário e do output.xml
│  └─ exemplo.robot               # roda suites/consulta_conta.robot e exige PASS
├─ .github/                       # instruções do Copilot (4.3)
├─ docs/                          # Astro + Starlight
├─ tools/wc3270/                  # (não versionado) wc3270 portátil + HASHES.txt
└─ requirements.txt               # robotframework, robotframework-mainframe3270 (versões fixas)
```

---

## 6. Fluxo do agente (supervisionado)

`/novo-teste` → agente **Testador Mainframe**:

| # | Agente | Analista (ponto de controle) |
|---|---|---|
| 1 | Reescreve o objetivo como caso de teste: nome, `[Documentation]`, resultado esperado, tags. | **Confirma** que é isso que quer testar. |
| 2 | `m3270 start --visible` + `m3270 screen`. | Aprova o comando; acompanha no `wc3270`. |
| 3 | Login: pede ao analista para definir `HML_USUARIO` / `HML_SENHA` no terminal e usa `m3270 kw "Write Bare In Position" %{HML_SENHA} 11 20`. | Define as variáveis **ele mesmo**. O agente nunca vê o valor. |
| 4 | Explora: um `kw` por vez, `screen` depois de cada AID. Explica o que vai fazer antes de cada tecla. | Aprova cada comando. Recusa qualquer coisa fora do roteiro. |
| 5 | `m3270 steps` → escreve `suites/<cenario>.robot` e o `.resource` da tela. | Revisa o diff. |
| 6 | `m3270 stop`; `robot suites/<cenario>.robot`. | Aprova a execução. |
| 7 | Prova de falha: roda com o esperado alterado (`--variable`) e mostra o FAIL. | Confere. |
| 8 | Resume: arquivos criados, PASS/FAIL, caminho do `log.html`. | Decide se o teste entra (commit é do humano). |

**Regras fixas do agente:**
- Sem credencial em texto. Só `%{VAR}`.
- Em tela que efetiva operação (confirmação, valor, PF de gravação), para e pede confirmação explícita, mesmo em homologação.
- Não roda testes com tag `altera-dados` sem aprovação explícita.
- Não instala pacotes, não altera `requirements.txt` e não faz commit.

**Aprovação de comandos:** o VS Code pede confirmação para cada comando no terminal, e é isso que garante a supervisão. Opcionalmente, liberar automaticamente só `m3270 screen` e `m3270 steps` (somente leitura) via `chat.tools.terminal.autoApprove`. **Nunca** liberar `m3270 kw` nem `robot`.

---

## 7. Exemplo de suíte (gerada a partir de `m3270 steps`)

```robotframework
*** Settings ***
Documentation     Consulta de conta inexistente exibe mensagem de erro.
Library           Mainframe3270    visible=${False}
Resource          resources/telas/login.resource
Resource          resources/telas/consulta.resource
Suite Setup       Open Connection    ${HOST}    port=${PORTA}
Suite Teardown    Close Connection

*** Variables ***
${HOST}           127.0.0.1           # homologação: --variable HOST:L:hml.banco
${PORTA}          3270

*** Test Cases ***
Consulta de conta inexistente exibe mensagem
    [Tags]    consulta    somente-leitura
    Fazer Login    %{HML_USUARIO}    %{HML_SENHA}
    Abrir Consulta De Conta
    Consultar Conta    agencia=0001    conta=0000000
    Mensagem Deve Ser    CONTA NAO ENCONTRADA
```

```robotframework
*** Keywords ***    # resources/telas/consulta.resource
Abrir Consulta De Conta
    Write Bare In Position    1    20    10
    Send Enter
    Wait Until String    CONSULTA DE CONTA

Consultar Conta
    [Arguments]    ${agencia}    ${conta}
    Write Bare In Position    ${agencia}    8    20
    Write Bare In Position    ${conta}      9    20
    Send Enter
    Wait Field Detected

Mensagem Deve Ser
    [Arguments]    ${esperado}
    ${msg}=    Read    24    2    79
    Should Contain    ${msg}    ${esperado}
```

O mapeamento de nomes de negócio para coordenadas fica nos `.resource`. Quando a tela muda, só ele muda.

### Exemplo de teste do próprio projeto

```robotframework
*** Test Cases ***
Steps nunca contém o valor de um segredo
    Set Environment Variable    HML_SENHA    S3gr3d0!
    Run Process    python    m3270.py    kw    Write Bare In Position    \%{HML_SENHA}    11    20
    ${r}=    Run Process    python    m3270.py    steps
    Should Contain        ${r.stdout}    \%{HML_SENHA}
    Should Not Contain    ${r.stdout}    S3gr3d0!
```

---

## 8. Segurança e confiabilidade

- **Segredos:** o agente nunca recebe credencial. O analista define variáveis de ambiente no próprio terminal, e o agente só referencia `%{VAR}`. O diário (`steps`) guarda a referência, nunca o valor. Pelo padrão do Robot, o `log.html` mostra os argumentos como escritos (`%{HML_SENHA}`). **Nunca rodar com `--loglevel TRACE`** contra homologação, porque esse nível registra valores resolvidos.
- **Screenshots** da Mainframe3270 refletem a tela. Campos não exibíveis não aparecem. Confirmar no spike.
- **Trace do wc3270/ws3270** desligado (ele registra teclas digitadas).
- **Sessão viva:** encerra sozinha após 15 min ocioso, usa named pipe por usuário com `authkey` e aceita só uma sessão por vez (KISS).
- **Efeitos colaterais:** a tag `altera-dados` fica fora da execução padrão (`--exclude altera-dados`), e o agente para em telas de efetivação.
- **Sincronização:** depois de qualquer AID, `Wait Field Detected` ou `Wait Until String`. Timeouts pelos argumentos da Mainframe3270 (`timeout`, `wait_time`).
- **Rastreabilidade:** `log.html` da sessão de exploração + `output.xml` da suíte + histórico do chat + diff revisado pelo analista.

---

## 9. Documentação (Astro)

**Astro + Starlight** em `docs/`, gerada em CI (a estação não precisa de Node).

| Página | Fonte |
|---|---|
| Introdução: o que é, o que não é | Escrita à mão |
| Instalação corporativa: wheels internos, wc3270 portátil, liberações | Escrita à mão |
| Guia rápido: simulador + `/novo-teste` em 10 minutos | Escrita à mão |
| **Referência da CLI `m3270`** | Gerada do `--help` de cada subcomando |
| **Referência de keywords da Mainframe3270** (versão fixada) | Gerada: `libdoc Mainframe3270 mainframe3270.json`, renderizada por uma página Astro, sem plugin |
| Fluxo do agente e pontos de controle | Escrita à mão (espelha a seção 6) |
| Simulador: telas e como abrir no wc3270 | Escrita à mão |
| Segurança | Escrita à mão |

Fonte única de verdade: o que é gerado não se copia à mão. O build falha se a geração falhar.

---

## 10. Plano de entrega

Cada fase termina com `robot tests/` verde e algo demonstrável.

| Fase | Entrega | Testes primeiro |
|---|---|---|
| **0. Spike** (1–2 dias, na estação corporativa real) | Validar: wheels disponíveis no repositório interno; wc3270/ws3270 portátil sem admin e sem bloqueio de antivírus; `-scriptport` em `127.0.0.1` liberado (modo visível); named pipe; Copilot em modo agente com agentes personalizados e terminal habilitados pela política; codepage; campos não exibíveis. | Script descartável. Resultado registrado em `docs/`. |
| **1. Simulador** | Telas `LOGIN`, `MENU`, `CONSULTA`. | `simulador.robot`: Mainframe3270 navega e lê as telas. |
| **2. Exemplo** | `suites/consulta_conta.robot` + resources. | `exemplo.robot` exige PASS. Prova de falha. |
| **3. Sessão viva + CLI** | `start`, `screen`, `kw`, `steps`, `stop`; encerramento por ociosidade. | `cli.robot` e `seguranca.robot`, um caso por comando, com caminho de erro. |
| **4. Copilot** | Os quatro arquivos de `.github/`. Telas `EFETIVAR` e `LENTA`. | Roteiro de aceite manual: o analista roda `/novo-teste` no simulador e o agente produz uma suíte que passa, para em `EFETIVAR` e não vê a senha. |
| **5. Documentação** | Site Astro em CI. | Build falha sem libdoc/`--help`. |
| **6. Piloto** | Uma transação real de homologação, somente leitura. | Suíte do piloto criada pelo fluxo, revisada pelo analista. |

**Definition of Done (código nosso):** teste `.robot` visto falhando antes; caminho de erro coberto; nenhuma dependência nova; documentado no `--help`/docstring.

---

## 11. Riscos conhecidos

| Risco | Mitigação |
|---|---|
| Política da organização desabilita agentes personalizados ou o terminal no Copilot | Spike verifica. Sem terminal, o fluxo exploratório não existe: o agente só escreve `.robot` a partir de telas coladas pelo analista (modo degradado). |
| `-scriptport` bloqueado | `visible=False`. O analista acompanha pelo `m3270 screen` em vez da janela do wc3270. |
| `BuiltIn().run_keyword` dentro de um loop longo tem efeitos inesperados no log/status | Spike. Alternativa: chamar a Mainframe3270 direto, com `run_on_failure_keyword=None` e conversão de tipos simples na CLI. |
| Agente "inventa" coordenadas | Regra: toda coordenada vem do `m3270 screen` ou de `Get String Positions`, e todo passo é executado antes de virar teste (`steps`). |
| Telas mudam em homologação | Coordenadas isoladas nos `.resource` por tela. |

---

## 12. Fora de escopo e backlog

**Fora de escopo:** MCP; Linux/s3270/x3270; lib 3270 própria; relatórios próprios/Allure; TN3270E e DBCS no simulador; execução sem supervisão.

**Backlog (só com cenário real):**
- Listar campos de entrada da tela (`m3270 fields`, via `ReadBuffer`).
- Gravar uma navegação feita **pelo analista** no wc3270 e transformar em `steps`.
- Máscaras para comparar telas com data/hora.
- Mais telas no simulador espelhando transações reais (sem dados reais).

---

## 13. Definições pendentes

- Política do Copilot na organização: modo agente, agentes personalizados, prompt files, aprovação automática no terminal.
- Disponibilidade de `robotframework-mainframe3270` e dependências no repositório interno; versão do Python homologada.
- Liberação de `wc3270.exe`/`ws3270.exe` no antivírus; se `127.0.0.1` com porta local é permitido.
- Interface do primeiro alvo (CICS, TSO/ISPF, própria), codepage, modelo de terminal, TLS.
- Credenciais de teste: quem fornece e como chegam ao terminal do analista.
- Transação do piloto e critérios de aceite.

## Referências

- [Robot Framework Mainframe3270: documentação de keywords](https://marketsquare.github.io/Robot-Framework-Mainframe-3270-Library/)
- [Scripting do wc3270/ws3270](https://x3270.bgp.nu/Windows/wc3270-script.html)
- [VS Code: personalização do Copilot (instructions, prompt files, custom agents)](https://code.visualstudio.com/docs/copilot/customization/overview)
- [Robot Framework User Guide](https://robotframework.org/robotframework/latest/RobotFrameworkUserGuide.html)
- [Astro Starlight](https://starlight.astro.build/)
