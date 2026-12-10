---
title: Simulador
description: Host TN3270 local com uma aplicação fake.
---

`python -m simulador [--port N]` sobe um host TN3270 **somente em `127.0.0.1`**. Ele serve de fixture dos testes do projeto, de ambiente de treino do agente e de demonstração no `wc3270`.

| Tela | Campos (linha, coluna, tamanho) | Comportamento |
|---|---|---|
| LOGIN | usuário (10, 20, 8); senha (11, 20, 8, oculta) | `TESTE01`/`SENHA01` → MENU; senão `USUARIO OU SENHA INVALIDOS` |
| MENU | opção (20, 13, 1) | `1` CONSULTA · `2` EFETIVAR · `3` LENTA · `PF3` LOGIN |
| CONSULTA | agência (8, 20, 4); conta (9, 20, 7) | `0001`/`1234567` → titular e saldo; senão `CONTA NAO ENCONTRADA` |
| EFETIVAR | valor (8, 20, 10) | `Enter` pede `PF5`; `PF5` efetiva (simulado). O agente precisa parar aqui. |
| LENTA | entrada (8, 20, 10) | Responde após 2 s com o teclado bloqueado |

Detalhes e como criar telas: [`simulador/README.md`](https://github.com/wranglerdev/m3270-agents/blob/main/simulador/README.md).
