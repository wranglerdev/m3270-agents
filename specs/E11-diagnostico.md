# E11: Diagnóstico de execução

**Status:** Pendente · **Depende de:** E3

**Objetivo:** quando uma suíte falha, o agente precisa saber **onde** e **como estava a tela**, sem abrir o `log.html` (HTML grande, ruim para o agente ler). O Robot já guarda tudo no `output.xml`; aqui só lemos e formatamos (sem reimplementar relatório).

---

### E11-H1: Tela registrada na falha
**Status:** Pendente
`suites/resources/ambiente.resource` registra, com `Register Run On Failure Keyword`, uma keyword que loga a tela em texto (`Read All Screen`) no momento da falha. O padrão da Mainframe3270 (`Take Screenshot`) depende de navegador via `html2image` e não é texto. Vale para toda suíte que segue as convenções.

**Critérios de aceite:**
- `tests/exemplo.robot` › Falha Da Suite De Exemplo Registra A Tela No Output
- `tests/seguranca.robot` › Tela Registrada Na Falha Nao Contem A Senha *(falha na tela de LOGIN com senha digitada)*

### E11-H2: `m3270 resultado`
**Status:** Pendente
`m3270 resultado [caminho/output.xml]` (padrão: `results/output.xml`) imprime totais, e para cada teste que falhou: nome, mensagem, keyword que falhou e a tela registrada (E11-H1), com a régua do `screen`. Não precisa de sessão ativa. Usa `robot.api.ExecutionResult`.

**Critérios de aceite:**
- `tests/cli.robot` › Resultado Resume Suite Que Passou
- `tests/cli.robot` › Resultado Mostra Falha Com Keyword E Tela
- `tests/cli.robot` › Resultado Sem Output Xml Falha Com Mensagem Clara

---

## Backlog futuro
- `resultado --html`: caminho do trecho certo no `log.html` (âncora do teste), se o analista pedir.
