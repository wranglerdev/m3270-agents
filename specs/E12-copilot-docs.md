# E12: Copilot e documentação v2

**Status:** Pendente · **Depende de:** E8–E11 · **ADRs:** [0008](../adrs/E4-copilot/0008-supervisao-via-customizacoes-padrao-do-copilot.md), [0009](../adrs/E5-documentacao/0009-docs-astro-starlight-gerada-em-ci.md), [0010](../adrs/E4-copilot/0010-skill-no-lugar-de-prompt-file.md)

**Objetivo:** o agente usar as ferramentas novas sem lembrete, e o site explicar o conjunto completo.

---

### E12-H1: Instruções e agente com as ferramentas novas
**Status:** Pendente
`copilot-instructions.md` e `testador-mainframe.agent.md` passam a orientar: `fields` antes de escrever, `fill`/`press` em vez de `kw` com coordenada, `steps --suite` como ponto de partida, `resultado` depois de uma falha. As regras fixas não mudam. Liberação automática sugerida passa a incluir `fields`, `status`, `history`, `keywords` e `resultado` (todos somente leitura); `fill` e `press` **nunca**.

**Critérios de aceite:**
- `tests/copilot.robot` › Instrucoes Citam Cada Subcomando Da CLI *(lista vem do `--help`; comando novo sem menção faz o caso falhar)*
- `tests/copilot.robot` › Instrucoes Nunca Sugerem Liberar Fill Press Kw Ou Robot
- `tests/copilot.robot` › Regras Fixas Continuam Presentes *(casos do E4-H2 seguem verdes)*

### E12-H2: Skill `/corrigir-teste`
**Status:** Pendente
Fluxo para suíte que falhou: `resultado` → reproduz até o passo que falhou na sessão viva (`start`, keywords de negócio via `Import Resource`, `fields`) → propõe a correção no `.resource` → roda a suíte → prova de falha. Mesmos pontos de controle do `/novo-teste`.

**Critérios de aceite:**
- `tests/copilot.robot` › Skill Corrigir Teste Tem Frontmatter Valido
- `tests/copilot.robot` › Skill Corrigir Teste Exige Prova De Falha E Para Em Efetivacao
- [ ] Ensaio manual registrado neste arquivo: uma suíte quebrada de propósito (coordenada errada) é corrigida pelo fluxo.

### E12-H3: Site com as ferramentas novas
**Status:** Pendente
A referência da CLI já é gerada do `--help` (E5-H3). Escritas à mão: página "Ferramentas do agente" com a tabela de paridade com o Playwright MCP (de `specs/README.md`), atualização dos guias "Explorar telas", "Criar um teste com a IA" e "Depurar testes" para `fields`/`fill`/`press`/`steps --suite`/`resultado`.

**Critérios de aceite:**
- `tests/documentacao.robot` › Gerador Produz Referencia De Keywords E Da CLI *(segue verde com os subcomandos novos)*
- [ ] `npm run build` em `docs/` sem erros, com a página nova no menu.
- [ ] Guia rápido refeito com as ferramentas novas por alguém de fora (junto com o E5-H4, ver E13).

---

## Backlog futuro
- Skill `/revisar-teste`, se a revisão de suítes virar rotina (herdado do E4).
- Versionamento da documentação por release (herdado do E5).
