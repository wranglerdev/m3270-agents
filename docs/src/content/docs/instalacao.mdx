---
title: Instalação corporativa
description: Como instalar numa estação de banco, sem admin e sem internet.
---

| Item | Como |
|---|---|
| Python ≥ 3.8 | Instalação por usuário. Tudo roda num `venv` na pasta do projeto. |
| Pacotes | `robotframework`, `robotframework-mainframe3270` e as transitivas: `robotframework-pythonlibcore`, `html2image` → `requests`, `websocket-client`, `urllib3`, `idna`, `certifi`, `charset-normalizer`. Peça ao repositório interno (Nexus/Artifactory) ou instale de wheels offline. Versões em [`requirements.txt`](https://github.com/wranglerdev/m3270-agents/blob/main/requirements.txt). |
| Emulador | `wc3270-4.5ga6-noinstall-64.zip` (portátil, sem instalador). Para pedir a liberação no antivírus, use os hashes de [`tools/wc3270/HASHES.txt`](https://github.com/wranglerdev/m3270-agents/blob/main/tools/wc3270/HASHES.txt). |
| Firewall | A CLI usa **named pipe** (sem porta TCP). No modo visível, a Mainframe3270 controla o `wc3270` por uma porta em `127.0.0.1` (`-scriptport`). Se for bloqueado, use o modo sem janela (padrão). |
| Copilot | Modo agente, agentes personalizados (`.github/agents`), skills (`.github/skills`) e terminal habilitados pela política da organização. |
| Node.js | **Não** é necessário na estação. Só o CI usa Node, para gerar este site. |

## Problemas conhecidos

- **`unknown encoding: utf-8:surrogateescape`:** o Robot não aceita `PYTHONIOENCODING` com tratador de erro. Rode `$env:PYTHONIOENCODING = 'utf-8'` antes de chamar o `robot`. O `m3270 start` já faz essa correção sozinho.

O que ainda precisa ser validado na estação real está no [E0: spike](https://github.com/wranglerdev/m3270-agents/blob/main/specs/E0-spike.md).
