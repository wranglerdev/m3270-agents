# 0002: Sem MCP: o agente usa o terminal do VS Code

**Status:** Proposto · **Data:** 2026-12-09 · **Épico:** Transversal · **Validação:** E0-H3

## Contexto
O agente é o GitHub Copilot em modo agente, no VS Code do analista, numa estação corporativa de banco. A proposta original era um servidor MCP, mas o ambiente não permite MCP.

O Copilot em modo agente já sabe ler e editar arquivos e rodar comandos no terminal, e o VS Code pede aprovação humana para cada comando.

## Decisão
A interface entre o agente e o mainframe é uma **CLI chamada pelo terminal** (`m3270`, ver E3), mais as **customizações padrão do Copilot** (ver ADR-0008). Nenhum servidor MCP, extensão de VS Code ou serviço de rede.

## Alternativas consideradas
- **Servidor MCP:** proibido no ambiente.
- **Extensão de VS Code própria:** exige empacotamento, publicação e liberação. Pesado demais.
- **Só instruções, sem CLI** (o agente escreve `.robot` e roda a suíte inteira a cada passo): funciona, mas cada passo refaz o login, o que é lento e gera ruído de auditoria no mainframe. Fica como modo degradado (E4-H4).

## Consequências
- Funciona com qualquer agente que rode comandos no terminal. Não fica preso ao Copilot.
- A aprovação de cada comando pelo VS Code vira o mecanismo de supervisão.
- A saída da CLI precisa ser texto pensado para o agente ler (tela com régua, PASS/FAIL explícito).
