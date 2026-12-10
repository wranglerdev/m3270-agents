# 0010: Skill `novo-teste` no lugar do prompt file

**Status:** Aceito · **Data:** 2026-12-09 · **Épico:** E4 · **Validação:** E0-H3 · **Substitui:** o item de prompt file do ADR-0008

## Contexto
O ADR-0008 previa o `/novo-teste` como prompt file (`.github/prompts/novo-teste.prompt.md`). A documentação atual do VS Code diz que prompt files só funcionam num tipo de execução do Copilot (Local), enquanto os outros expressam comandos de barra com **Agent Skills**. A própria Microsoft recomenda migrar prompt files para skills (há até um assistente "Migrate Prompts").

## Decisão
`/novo-teste` passa a ser uma skill em `.github/skills/novo-teste/SKILL.md`:
- `name` igual ao da pasta;
- `description` dizendo quando usar;
- `disable-model-invocation: true`, para que o fluxo só comece quando o analista pede.

O corpo da skill aponta para o fluxo do agente `testador-mainframe.agent.md`, sem duplicá-lo. O prompt file foi removido.

## Alternativas consideradas
- **Manter os dois (prompt file e skill):** o mesmo conteúdo em dois lugares, que acabariam divergindo.
- **Manter só o prompt file:** deixa de funcionar fora da execução Local e está a caminho da obsolescência.

## Consequências
- Funciona nos tipos de execução atuais do Copilot e pode ser instalada para o usuário em `~/.copilot/skills/`.
- Risco: um VS Code antigo na estação corporativa pode não suportar skills. O E0-H3 verifica. Se não suportar, o prompt file volta (ele está no histórico do git) como modo degradado (E4-H4).
- `tests/copilot.robot` garante o formato da skill.
