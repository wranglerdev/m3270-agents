# 0008: Supervisão via aprovação de comandos e customizações padrão do Copilot

**Status:** Proposto · **Data:** 2026-12-09 · **Épico:** E4 · **Validação:** E0-H3

## Contexto
Os testes são criados por um agente, mas sempre com um humano supervisionando. O Copilot é governado pela organização, e não podemos depender de recursos que a política possa bloquear sem um plano B.

## Decisão
- **Supervisão:** a aprovação de cada comando de terminal pelo VS Code é o ponto de controle principal. Só comandos somente leitura (`m3270 screen`, `m3270 steps`) podem ser liberados via `chat.tools.terminal.autoApprove`. `m3270 kw` e `robot` **nunca** são liberados.
- **Customização:** só arquivos padrão, versionados no repo:
  - `.github/copilot-instructions.md`
  - `.github/instructions/robot.instructions.md`
  - `.github/agents/testador-mainframe.agent.md`
  - ~~`.github/prompts/novo-teste.prompt.md`~~ → substituído pela skill `.github/skills/novo-teste/SKILL.md` ([ADR-0010](0010-skill-no-lugar-de-prompt-file.md))
- **Regras do agente:** sem credenciais, para em tela de efetivação, prova de falha obrigatória, sem commit.

## Alternativas consideradas
- **Supervisão só por revisão final do diff:** o agente poderia apertar uma tecla de efetivação antes de alguém ver.
- **Muitos prompts especializados:** YAGNI. Começar com um (`/novo-teste`).

## Consequências
- Nenhum código para a supervisão: usa o que o VS Code já oferece.
- Mais cliques para o analista. É o preço da segurança, e dá para ajustar com a lista de aprovação automática.
- Se a política bloquear agentes personalizados, o fluxo vai para a skill + instruções (E4-H4).
