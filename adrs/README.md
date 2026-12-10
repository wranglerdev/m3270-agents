# ADRs: registros de decisão de arquitetura

Cada decisão de arquitetura vira um ADR curto, guardado na pasta do épico que a motivou. Decisões que valem para o projeto todo ficam em `00-transversal/`.

- A numeração é **global e sequencial** (`0001`, `0002`, ...), independente da pasta.
- Um ADR **não é apagado**. Se a decisão mudar, crie um ADR novo e marque o antigo como `Substituído por NNNN`.
- Escreva o ADR **antes** do código que depende dele.
- Commit: `docs(adr): <resumo> (NNNN)`.

**Status:** `Proposto` → `Aceito` | `Rejeitado`, ou depois `Substituído por NNNN`. ADRs que dependem do spike ficam `Proposto` até a história do E0 correspondente ser concluída.

## Índice

| # | Decisão | Épico | Status |
|---|---|---|---|
| [0001](00-transversal/0001-usar-mainframe3270.md) | Usar a Mainframe3270 em vez de uma lib 3270 própria | Transversal | Proposto |
| [0002](00-transversal/0002-sem-mcp-interface-via-terminal.md) | Sem MCP: o agente usa o terminal do VS Code | Transversal | Proposto |
| [0003](00-transversal/0003-suite-do-projeto-em-robot.md) | Suíte de testes do projeto em Robot Framework | Transversal | Aceito |
| [0004](00-transversal/0004-segredos-somente-por-variavel-de-ambiente.md) | Segredos só por variável de ambiente (`%{VAR}`) | Transversal | Proposto |
| [0005](E1-simulador/0005-simulador-tn3270-proprio-em-stdlib.md) | Simulador TN3270 próprio em Python stdlib | E1 | Aceito |
| [0006](E3-sessao-cli/0006-sessao-viva-dentro-do-robot.md) | Sessão exploratória roda dentro do próprio Robot | E3 | Proposto |
| [0007](E3-sessao-cli/0007-named-pipe-entre-cli-e-sessao.md) | Named pipe entre CLI e sessão | E3 | Proposto |
| [0008](E4-copilot/0008-supervisao-via-customizacoes-padrao-do-copilot.md) | Supervisão via aprovação de comandos e customizações padrão do Copilot | E4 | Proposto |
| [0009](E5-documentacao/0009-docs-astro-starlight-gerada-em-ci.md) | Documentação em Astro Starlight, gerada em CI | E5 | Aceito |
| [0010](E4-copilot/0010-skill-no-lugar-de-prompt-file.md) | Skill `novo-teste` no lugar do prompt file | E4 | Aceito |
| [0011](E9-acoes/0011-comandos-de-alto-nivel-gravam-keywords-da-mainframe3270.md) | Comandos de alto nível da CLI gravam keywords da Mainframe3270 | E9 | Aceito |
| [0012](E8-leitura/0012-campos-via-readbuffer-da-conexao-da-mainframe3270.md) | Campos da tela via `ReadBuffer` da conexão da Mainframe3270 | E8 | Proposto (falta o host real, E0-H5) |
| [0013](E10-geracao/0013-sem-gravacao-de-navegacao-manual.md) | Sem gravação da navegação manual no wc3270 | E10 | Rejeitado |

## Template

Copie para `adrs/<épico>/NNNN-titulo-em-kebab-case.md`:

```markdown
# NNNN: Título da decisão

**Status:** Proposto · **Data:** AAAA-MM-DD · **Épico:** EX · **Validação:** EX-HY (se depender do spike)

## Contexto
Qual problema ou força motivou a decisão. Restrições relevantes.

## Decisão
O que foi decidido, em uma ou duas frases afirmativas.

## Alternativas consideradas
- **Alternativa A:** por que não.

## Consequências
- O que fica mais fácil.
- O que fica mais difícil ou passa a ser risco.
```
