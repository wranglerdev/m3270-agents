# E0: Spike de viabilidade

**Status:** Pendente · **Timebox:** 1–2 dias · **Onde:** estação corporativa real

**Objetivo:** confirmar ou derrubar as premissas antes de escrever código de produção. O código do spike é descartável e **não** entra no repositório. O resultado de cada história é registrado no ADR correspondente: o status do ADR muda para `Aceito`, ou o ADR é reescrito com a alternativa.

Diferente dos outros épicos, os critérios de aceite aqui são **perguntas com resposta registrada**, não casos de teste.

---

### E0-H1: Dependências Python disponíveis
**Status:** Pendente
Instalar `robotframework` e `robotframework-mainframe3270` (e as transitivas `robotframework-pythonlibcore` e `html2image`) a partir do repositório interno, com o Python homologado.

**Critérios de aceite:**
- [ ] Versão do Python homologada registrada (precisa ser ≥ 3.8).
- [ ] Pacotes instalados sem admin, com as versões anotadas para o `requirements.txt`.
- Registro: [ADR-0001](../adrs/00-transversal/0001-usar-mainframe3270.md)

### E0-H2: Emulador portátil roda sem bloqueio
**Status:** Pendente
wc3270/ws3270 extraídos do zip oficial, sem instalador e sem admin.

**Critérios de aceite:**
- [ ] `ws3270.exe` e `wc3270.exe` executam sem bloqueio do antivírus/EDR (ou com liberação obtida).
- [ ] Hashes SHA-256 registrados em `tools/wc3270/HASHES.txt`.
- [ ] Com `visible=True`, a Mainframe3270 controla o `wc3270` via `-scriptport` em `127.0.0.1`, sem bloqueio do firewall.

### E0-H3: Copilot em modo agente com as customizações
**Status:** Pendente
Verificar o que a política da organização permite.

**Critérios de aceite:**
- [ ] Modo agente disponível.
- [ ] `.github/copilot-instructions.md` e `*.instructions.md` são lidos.
- [ ] `*.prompt.md` (`/novo-teste`) funciona.
- [ ] `*.agent.md` (agente personalizado) funciona; se não funcionar, registrar o modo degradado.
- [ ] O agente consegue rodar comandos no terminal, e cada um pede aprovação.
- [ ] `chat.tools.terminal.autoApprove` é permitido (opcional).
- Registro: [ADR-0008](../adrs/E4-copilot/0008-supervisao-via-customizacoes-padrao-do-copilot.md)

### E0-H4: Sessão Robot viva é viável
**Status:** Pendente
Protótipo de uns 30 linhas: um teste Robot que, em loop, lê comandos de um named pipe e executa com `BuiltIn().run_keyword`, capturando a falha de uma keyword sem encerrar o loop.

**Critérios de aceite:**
- [ ] Uma keyword que falha dentro do loop não derruba a sessão e não marca estados estranhos no `log.html`.
- [ ] `%{VAR}` resolvido via `BuiltIn().replace_variables` funciona, e o log mostra a referência, não o valor.
- [ ] Named pipe (`multiprocessing.connection`, `\\.\pipe\...`) funciona sem alerta de segurança.
- Registro: [ADR-0006](../adrs/E3-sessao-cli/0006-sessao-viva-dentro-do-robot.md), [ADR-0007](../adrs/E3-sessao-cli/0007-named-pipe-entre-cli-e-sessao.md)

### E0-H5: Comportamento do host de homologação
**Status:** Pendente
Conectar manualmente ao host de homologação, só com leitura.

**Critérios de aceite:**
- [ ] Tipo de interface (CICS, TSO/ISPF, própria), modelo de terminal e codepage registrados.
- [ ] Uso de TLS (`L:host:porta`) e validação do certificado pela CA interna.
- [ ] Campo de senha não aparece em `Read All Screen` nem em `Take Screenshot`.
- Registro: [ADR-0004](../adrs/00-transversal/0004-segredos-somente-por-variavel-de-ambiente.md)

---

## Backlog futuro
(vazio)
