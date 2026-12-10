---
title: m3270-agents
description: Testes de mainframe 3270 criados por agentes Copilot, com supervisão humana.
---

O **m3270-agents** permite que o **GitHub Copilot (modo agente, VS Code)** crie testes automatizados de aplicações mainframe 3270/COBOL em **Robot Framework + [Mainframe3270](https://github.com/MarketSquare/Robot-Framework-Mainframe-3270-Library)**. Um analista aprova cada passo.

```
Analista ⇄ Copilot ──terminal──▶ m3270 (CLI) ──named pipe──▶ sessão Robot viva ──▶ Mainframe3270 ──▶ wc3270 ──▶ host
```

## O que é

- **`m3270`:** uma CLI para o agente explorar telas numa sessão 3270 que continua aberta entre os comandos. Ela usa as mesmas keywords que a suíte final vai usar.
- **Instruções do Copilot:** regras de segurança, convenções e o agente *Testador Mainframe* com o prompt `/novo-teste`.
- **Simulador:** um host TN3270 local para treinar e testar sem tocar em homologação.

## O que não é

- Não é uma lib 3270 nova: quem fala com o host é a Mainframe3270 ([ADR-0001](https://github.com/wranglerdev/m3270-agents/blob/main/adrs/00-transversal/0001-usar-mainframe3270.md)).
- Não usa MCP ([ADR-0002](https://github.com/wranglerdev/m3270-agents/blob/main/adrs/00-transversal/0002-sem-mcp-interface-via-terminal.md)).
- Não roda sem supervisão: o analista aprova cada comando ([ADR-0008](https://github.com/wranglerdev/m3270-agents/blob/main/adrs/E4-copilot/0008-supervisao-via-customizacoes-padrao-do-copilot.md)).

Comece pelo [guia rápido](/guia-rapido/).
