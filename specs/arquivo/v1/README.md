# Specs v1 (arquivado em 2026-12-09)

> **Arquivo.** Backlog do primeiro incremento (E0–E6), congelado como estava. O backlog ativo está em [`specs/README.md`](../../README.md).
>
> **Estado no arquivamento:** tudo o que dependia só do repositório foi entregue (E1, E2, E3 concluídos; arquivos do E4 e site do E5 prontos; suíte do projeto com 62 casos verdes; site com 14 páginas gerando sem erro). O que ficou aberto depende da estação corporativa ou de pessoas: E0 (spike no banco), E4-H2/H3/H4 (aceite com o Copilot real), E5-H4 (validação do guia por alguém de fora) e E6 (piloto). Essas histórias foram levadas, com os mesmos IDs, para o [E13: Validação no banco](../../E13-validacao-banco.md).

# Specs: visão e backlog

## Visão

O analista descreve um cenário no chat do Copilot (ex.: "consulta de conta inexistente deve exibir CONTA NAO ENCONTRADA"). O agente então:

1. explora as telas numa sessão 3270 real (simulador ou homologação), passo a passo;
2. escreve a suíte `.robot` com as keywords da Mainframe3270;
3. executa a suíte e mostra o resultado e as evidências.

O humano aprova cada comando e revisa o que foi escrito.

**O que construímos é pouco:** uma ponte entre o terminal do VS Code e uma sessão Robot viva, as instruções do Copilot e um simulador de mainframe. Quem testa é a Mainframe3270. Quem orquestra, gera relatórios e guarda evidências é o Robot.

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

## Épicos

| Épico | Objetivo | Depende de | Status |
|---|---|---|---|
| [E0: Spike](E0-spike.md) | Validar as premissas na estação corporativa real | — | Em andamento (validação local feita; falta a estação corporativa) |
| [E1: Simulador](E1-simulador.md) | Host TN3270 local com as telas de exemplo | E0 | Concluído |
| [E2: Suíte de exemplo](E2-suite-exemplo.md) | Suíte de referência de Robot + Mainframe3270 | E1 | Concluído |
| [E3: Sessão viva + CLI](E3-sessao-cli.md) | `m3270`: explorar telas pelo terminal | E1 | Concluído |
| [E4: Copilot](E4-copilot.md) | Instruções, agente e skill para o fluxo supervisionado | E2, E3 | Em andamento (falta o aceite com o Copilot real) |
| [E5: Documentação](E5-documentacao.md) | Site Astro com referência gerada | E3 | Em andamento (falta validar o guia com alguém de fora) |
| [E6: Piloto](E6-piloto.md) | Uma transação real de homologação | E4 | Pendente |

Status possíveis: `Pendente` → `Em andamento` → `Concluído`. Cada história tem um ID (`E3-H2`), usado no rodapé dos commits (`Refs: E3-H2`).

### Formato de uma história

```markdown
### E1-H2: Título curto
**Status:** Pendente
O que entrega e por quê, em 1–3 linhas.

**Critérios de aceite** (= casos de teste .robot, escritos antes do código):
- `tests/arquivo.robot` › Nome Do Caso De Teste
```

## Restrições do ambiente (banco)

| Restrição | Decisão |
|---|---|
| **MCP não permitido** | O agente usa só o que o Copilot já tem: ler e editar arquivos e rodar comandos no terminal ([ADR-0002](../../../adrs/00-transversal/0002-sem-mcp-interface-via-terminal.md)). |
| Copilot governado pela organização | Só recursos padrão do VS Code: `copilot-instructions.md`, `*.instructions.md`, `*.agent.md` e skills (`SKILL.md`). Se agentes personalizados estiverem bloqueados, o fluxo cai para instruções + skill. |
| Sem admin | Python por usuário, wc3270 portátil (zip), tudo na pasta do projeto ou do perfil. |
| PyPI bloqueado | Dependências: `robotframework`, `robotframework-mainframe3270` e as transitivas (`robotframework-pythonlibcore`, `html2image`). Repositório interno (Nexus/Artifactory) ou wheels offline. Nosso código não adiciona nenhuma. |
| Antivírus/EDR | Binários: `python.exe`, `wc3270.exe`, `ws3270.exe`. Origem e hashes documentados para a liberação. |
| Firewall / portas locais | A CLI usa named pipe. Em modo visível, a Mainframe3270 controla o `wc3270` por TCP em `127.0.0.1` (`-scriptport`); se for bloqueado, usar `visible=False`. Simulador só em `127.0.0.1`. |
| PowerShell restrito | Tudo via `python ...` / `robot ...`. Nenhum `.ps1` obrigatório. |
| Node.js não permitido na estação | Node só no CI, para a documentação. |
| Logs auditados, dados sensíveis | O agente nunca vê nem digita senha. |
| Homologação compartilhada | Somente leitura por padrão. Tag `altera-dados` exige aprovação explícita. |
| Sessões abertas no mainframe são risco | A sessão viva encerra após 15 min ociosa. |

## Segurança e confiabilidade

- **Segredos:** o analista define variáveis de ambiente no próprio terminal; o agente só referencia `%{VAR}`. O diário de passos guarda a referência, nunca o valor. O `log.html` mostra os argumentos como escritos. Nunca usar `--loglevel TRACE` contra homologação.
- **Screenshots:** campos não exibíveis não podem aparecer (validar no E0).
- **Trace do emulador** sempre desligado (ele registra teclas digitadas).
- **Sessão viva:** named pipe por usuário com `authkey`, uma sessão por vez, encerra quando fica ociosa.
- **Efeitos colaterais:** `--exclude altera-dados` por padrão; o agente para em telas de efetivação.
- **Sincronização:** depois de qualquer tecla AID, `Wait Field Detected` ou `Wait Until String`.
- **Rastreabilidade:** `log.html` da exploração + `output.xml` da suíte + histórico do chat + diff revisado.

## Riscos

| Risco | Mitigação |
|---|---|
| Política desabilita agentes personalizados ou o terminal no Copilot | E0 verifica. Sem terminal, o modo degradado é o agente escrever `.robot` a partir de telas coladas pelo analista. |
| `-scriptport` bloqueado | `visible=False`; o analista acompanha pelo `m3270 screen`. |
| `BuiltIn().run_keyword` num loop longo afeta log/status | E0 verifica. Alternativa no [ADR-0006](../../../adrs/E3-sessao-cli/0006-sessao-viva-dentro-do-robot.md). |
| Agente "inventa" coordenadas | Toda coordenada vem do `m3270 screen` ou de `Get String Positions`, e todo passo é executado antes de virar teste. |
| Telas mudam em homologação | Coordenadas isoladas nos `.resource` por tela. |

## Fora de escopo

MCP; Linux/s3270/x3270; lib 3270 própria; relatórios próprios/Allure; TN3270E e DBCS no simulador; execução sem supervisão.

## Definições pendentes

- Política do Copilot na organização: modo agente, agentes personalizados, skills, aprovação automática no terminal.
- `robotframework-mainframe3270` e dependências no repositório interno; versão do Python homologada.
- Liberação de `wc3270.exe`/`ws3270.exe` no antivírus; uso de porta local em `127.0.0.1`.
- Interface do primeiro alvo (CICS, TSO/ISPF, própria), codepage, modelo de terminal, TLS.
- Credenciais de teste: quem fornece e como chegam ao terminal do analista.
- Transação do piloto e critérios de aceite.

## Referências

- [Robot Framework Mainframe3270](https://marketsquare.github.io/Robot-Framework-Mainframe-3270-Library/)
- [Scripting do wc3270/ws3270](https://x3270.bgp.nu/Windows/wc3270-script.html)
- [VS Code: personalização do Copilot](https://code.visualstudio.com/docs/copilot/customization/overview)
- [Robot Framework User Guide](https://robotframework.org/robotframework/latest/RobotFrameworkUserGuide.html)
- [Astro Starlight](https://starlight.astro.build/)
