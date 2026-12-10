# E1: Simulador de mainframe

**Status:** Concluído · **Depende de:** E0 · **ADR:** [0005](../../../adrs/E1-simulador/0005-simulador-tn3270-proprio-em-stdlib.md)

**Objetivo:** host TN3270 local e determinístico, para três usos:
1. fixture da suíte do projeto;
2. treino do agente e do analista sem tocar em homologação;
3. demonstração visual no `wc3270`.

**Escopo técnico:**
- Python stdlib, escuta **somente** em `127.0.0.1`, porta padrão 3270.
- Negociação Telnet `TERMINAL-TYPE`, `BINARY` e `EOR`, sem TN3270E.
- Write com `SBA`/`SF`/`IC`; leitura de AID, cursor e campos modificados.
- Modelo 3278-2 (24×80).
- Telas em Python simples (`simulador/app.py`), sem DSL. Protocolo isolado em `simulador/host3270.py`.

---

### E1-H1: Simulador sobe e desce pela suíte
**Status:** Concluído
`python -m simulador [--port N]` sobe o servidor. `tests/__init__.robot` sobe o simulador no Suite Setup e derruba no Suite Teardown, via `Library Process`.

**Critérios de aceite:**
- `tests/simulador.robot` › Simulador Aceita Conexao Na Porta Configurada
- `tests/simulador.robot` › Simulador Recusa Conexao De Fora Do Localhost *(bind só em 127.0.0.1)*

### E1-H2: Tela de LOGIN
**Status:** Concluído
Negociação TN3270 + tela `LOGIN` com campos usuário e senha (senha não exibível). A Mainframe3270 conecta e lê a tela.

**Critérios de aceite:**
- `tests/simulador.robot` › Mainframe3270 Conecta E Le Tela De Login
- `tests/simulador.robot` › Senha Digitada Nao Aparece Na Tela
- `tests/simulador.robot` › Credencial Invalida Exibe Erro Na Linha 24

### E1-H3: Tela de MENU
**Status:** Concluído
Credencial de teste → `MENU`. Opção `1` → `CONSULTA`. `PF3` → volta para `LOGIN`.

**Critérios de aceite:**
- `tests/simulador.robot` › Login Valido Leva Ao Menu
- `tests/simulador.robot` › PF3 No Menu Volta Ao Login
- `tests/simulador.robot` › Opcao Invalida Exibe Erro

### E1-H4: Tela de CONSULTA de conta
**Status:** Concluído
Campos agência e conta. Conta `0000000` → `CONTA NAO ENCONTRADA` na linha 24. Conta válida → dados fixos de teste (sem dados reais).

**Critérios de aceite:**
- `tests/simulador.robot` › Conta Inexistente Exibe Mensagem
- `tests/simulador.robot` › Conta Valida Exibe Dados Da Conta
- `tests/simulador.robot` › PF3 Na Consulta Volta Ao Menu

### E1-H5: Uso visual no wc3270
**Status:** Concluído
Documentar como abrir o simulador no `wc3270` e navegar à mão. Teste manual, registrado no `simulador/README.md`.

> Validado em 2026-12-09: a suíte `tests/simulador.robot` com `visible=${True}` navega pelo `wc3270` 4.5ga6 (via `-scriptport` em `127.0.0.1`) do LOGIN até a CONSULTA.

**Critérios de aceite:**
- [x] `wc3270 127.0.0.1:3270` exibe o LOGIN, aceita digitação e navega até a CONSULTA.

---

## Backlog futuro
- Telas espelhando transações reais (sem dados reais), quando o piloto (E6) pedir.
- Modelos 3278-3/4/5.
