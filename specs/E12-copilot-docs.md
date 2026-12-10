# E12: Copilot e documentação v2

**Status:** Em andamento (tudo o que depende do repositório está pronto; falta o ensaio com o Copilot real e alguém de fora, ver [HOMOLOGAR.md](../HOMOLOGAR.md)) · **Depende de:** E8–E11 · **ADRs:** [0008](../adrs/E4-copilot/0008-supervisao-via-customizacoes-padrao-do-copilot.md), [0009](../adrs/E5-documentacao/0009-docs-astro-starlight-gerada-em-ci.md), [0010](../adrs/E4-copilot/0010-skill-no-lugar-de-prompt-file.md)

**Objetivo:** o agente usar as ferramentas novas sem lembrete, e o site explicar o conjunto completo.

---

### E12-H1: Instruções e agente com as ferramentas novas
**Status:** Concluído
`copilot-instructions.md` e `testador-mainframe.agent.md` passam a orientar: `fields` antes de escrever, `fill`/`press` em vez de `kw` com coordenada, `steps --suite` como ponto de partida, `resultado` depois de uma falha. As regras fixas não mudam. Liberação automática sugerida passa a incluir `fields`, `status`, `history`, `keywords` e `resultado` (todos somente leitura); `fill` e `press` **nunca**.

**Critérios de aceite:**
- `tests/copilot_ferramentas.robot` › Instrucoes Citam Cada Subcomando Da CLI *(lista vem do parser da CLI; prova de falha feita apagando a menção a `keywords`)*
- `tests/copilot_ferramentas.robot` › Instrucoes Proibem Liberar Kw Fill Press E Robot (e o mesmo para a página do fluxo)
- `tests/copilot_ferramentas.robot` › Instrucoes Ensinam Ler Campos Antes De Escrever, Instrucoes Ensinam Diagnosticar Com Resultado, Agente Usa Fill E Press, Agente Gera A Suite Com Steps Suite, Convencoes Exigem Registrar Tela Na Falha
- `tests/copilot.robot` › casos do E4-H2 seguem verdes (regras fixas)

### E12-H2: Skill `/corrigir-teste`
**Status:** Em andamento (arquivo pronto, coberto por teste e ensaiado sem o Copilot; falta o ensaio com o Copilot real)
Fluxo para suíte que falhou: `resultado` → reproduz até o passo que falhou na sessão viva (`start`, keywords de negócio via `Import Resource`, `fields`) → propõe a correção no `.resource` → roda a suíte → prova de falha. Mesmos pontos de controle do `/novo-teste`.

**Critérios de aceite:**
- `tests/copilot_ferramentas.robot` › Skill Corrigir Teste Tem Frontmatter Valido (e: Diz Quando Deve Ser Usada, Nao E Carregada Sozinha, Parte Do Resultado)
- `tests/copilot_ferramentas.robot` › Skill Corrigir Teste Exige Prova De Falha, Skill Corrigir Teste Para Em Efetivacao
- [x] Ensaio sem o Copilot (2026-12-10), registrado abaixo.
- [ ] Ensaio com o Copilot real: ver [HOMOLOGAR.md](../HOMOLOGAR.md).

### E12-H3: Site com as ferramentas novas
**Status:** Em andamento (páginas prontas; falta a validação por alguém de fora)
A referência da CLI já é gerada do `--help` (E5-H3). Escritas à mão: página "Ferramentas do agente" com a tabela de paridade com o Playwright MCP (de `specs/README.md`), atualização dos guias "Explorar telas", "Criar um teste com a IA" e "Depurar testes" para `fields`/`fill`/`press`/`steps --suite`/`resultado`.

**Critérios de aceite:**
- `tests/documentacao.robot` › Gerador Produz Referencia De Keywords E Da CLI, Todo Subcomando Tem Help *(lista vem do parser da CLI)*
- `tests/documentacao.robot` › Site Tem Pagina De Ferramentas No Menu
- [x] `npm run build` em `docs/` sem erros (15 páginas), com "Ferramentas do agente" no menu.
- [ ] Guia rápido refeito com as ferramentas novas por alguém de fora (junto com o E5-H4, ver E13).

---

## Ensaio do `/corrigir-teste` sem o Copilot (2026-12-10)

Os passos da skill foram executados à mão, contra o simulador, numa cópia de `suites/` com a coordenada da conta trocada de propósito (`9 20` → `9 24` em `consulta.resource`):

1. Suíte quebrada: rc 1.
2. `m3270 resultado`: mostrou `Mensagem Deve Ser > Should Contain` e a tela com `AGENCIA E CONTA: SOMENTE NUMEROS`; a agência aparecia como `0000`. Diagnóstico: o valor da conta, escrito na coluna 24, transbordou o campo de 7 posições e o emulador pulou para o próximo campo de entrada (a agência, dando a volta na tela).
3. Sessão: `Import Resource` dos três `.resource`, `Fazer Login` e `Abrir Consulta De Conta` pela sessão; `fields` mostrou `c2 9 20 7 numerico CONTA..:`; `fill`/`press` com a posição certa → `CONTA NAO ENCONTRADA`.
4. Correção (`9 24` → `9 20`): rc 0. Prova de falha com o esperado trocado: rc 1.
5. `output.xml` da suíte e da exploração: 0 ocorrências da senha.

## Backlog futuro
- Skill `/revisar-teste`, se a revisão de suítes virar rotina (herdado do E4).
- Versionamento da documentação por release (herdado do E5).
