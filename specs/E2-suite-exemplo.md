# E2: Suíte de exemplo

**Status:** Pendente · **Depende de:** E1

**Objetivo:** uma suíte de negócio de referência, escrita à mão, que serve de **modelo** para o que o agente vai produzir. Ela fixa as convenções que depois entram nas instruções do Copilot (E4).

**Convenções que esta suíte estabelece:**
- Uma `.resource` por tela em `suites/resources/telas/`, com coordenadas e keywords de negócio em português.
- Os casos de teste só chamam keywords de negócio; coordenadas nunca aparecem no `.robot` da suíte.
- Segredos via `%{HML_USUARIO}` / `%{HML_SENHA}`.
- Host e porta por variável (`--variable HOST:...`), com o simulador como padrão.
- Tags obrigatórias: domínio (`consulta`) + `somente-leitura` ou `altera-dados`.
- Depois de cada AID: `Wait Field Detected` ou `Wait Until String`.

---

### E2-H1: Suíte "consulta de conta inexistente"
**Status:** Pendente
`suites/consulta_conta.robot` + `resources/telas/login.resource` + `resources/telas/consulta.resource`.

**Critérios de aceite:**
- `tests/exemplo.robot` › Suite De Exemplo Passa Contra O Simulador *(roda `robot suites/consulta_conta.robot` via `Run Process` e exige rc 0)*
- `tests/exemplo.robot` › Suite De Exemplo Falha Com Esperado Alterado *(prova de falha)*

### E2-H2: Credenciais ausentes falham cedo
**Status:** Pendente
Se `HML_USUARIO` ou `HML_SENHA` não estiver definida, a suíte falha no Suite Setup com uma mensagem clara, sem tentar o login.

**Critérios de aceite:**
- `tests/exemplo.robot` › Suite Sem Credenciais Falha Com Mensagem Clara

---

## Backlog futuro
- Exemplo com template de dados (várias contas) quando houver um cenário real.
