# E11: Diagnóstico de execução

**Status:** Concluído · **Depende de:** E3

**Objetivo:** quando uma suíte falha, o agente precisa saber **onde** e **como estava a tela**, sem abrir o `log.html` (HTML grande, ruim para o agente ler). O Robot já guarda tudo no `output.xml`; aqui só lemos e formatamos (sem reimplementar relatório).

---

### E11-H1: Tela registrada na falha
**Status:** Concluído
`suites/resources/ambiente.resource` ganha `Registrar Tela Se Falhou`, usada como `Test Teardown` nas suítes: se o teste falhou, loga a tela em texto (`Read All Screen`). A suíte de referência passa a usá-la, e o `steps --suite` já a gera.

> **Decisão:** `Test Teardown`, e não `Register Run On Failure Keyword`. O run-on-failure da Mainframe3270 só dispara quando falha uma keyword **dela**; a asserção mais comum nas suítes (`Should Contain` do BuiltIn, em `Mensagem Deve Ser`) não dispararia. No teardown, a tela ainda é a do momento da falha.

**Critérios de aceite:**
- `tests/exemplo.robot` › Falha Da Suite De Exemplo Registra A Tela No Output
- `tests/seguranca.robot` › Tela Registrada Na Falha Nao Contem A Senha *(falha na tela de LOGIN com senha digitada)*

### E11-H2: `m3270 resultado`
**Status:** Concluído
`m3270 resultado [caminho/output.xml]` (padrão: `results/output.xml`) imprime totais, e para cada teste que falhou: nome, mensagem, keyword que falhou e a tela registrada (E11-H1), com a régua do `screen`. Não precisa de sessão ativa. Usa `robot.api.ExecutionResult`.

**Critérios de aceite:**
- `tests/cli.robot` › Resultado Resume Suite Que Passou
- `tests/cli.robot` › Resultado Mostra Falha Com Keyword E Tela
- `tests/cli.robot` › Resultado Sem Output Xml Falha Com Mensagem Clara

---

## Notas de implementação

- Prova de falha do caso de segurança: fazer `Registrar Tela` logar `%{HML_SENHA}` faz `Tela Registrada Na Falha Nao Contem A Senha` falhar.
- O `resultado` acha a tela pela maior mensagem logada dentro de `Registrar Tela` (o `${tela} =` da atribuição é cortado pelo Robot em 200 caracteres; o `Log` traz a tela inteira).
- Código de saída do `resultado`: 1 se houver falha, para o agente não precisar interpretar o texto.

## Backlog futuro
- `resultado --html`: caminho do trecho certo no `log.html` (âncora do teste), se o analista pedir.
