---
title: Guia rápido
description: Do zero a uma suíte passando contra o simulador.
---

Tudo no PowerShell, na raiz do repositório, sem precisar de admin.

## 1. Instalar

```powershell
python -m venv .venv
.venv\Scripts\python -m pip install -r requirements.txt
```

Baixe o `wc3270-4.5ga6-noinstall-64.zip` de [x3270.bgp.nu](https://x3270.bgp.nu/download.html), extraia em `tools\wc3270\` e confira os hashes em `tools\wc3270\HASHES.txt`.

```powershell
$env:PATH = "$PWD\tools\wc3270;$env:PATH"
```

## 2. Subir o simulador

Num terminal separado:

```powershell
.venv\Scripts\python -m simulador
```

Para ver a tela: `tools\wc3270\wc3270.exe 127.0.0.1:3270` (usuário `TESTE01`, senha `SENHA01`, ambos fictícios).

## 3. Rodar a suíte de exemplo

```powershell
$env:HML_USUARIO = 'TESTE01'; $env:HML_SENHA = 'SENHA01'
.venv\Scripts\python -m robot --outputdir results suites\consulta_conta.robot
```

## 4. Explorar com a CLI

```powershell
.venv\Scripts\python m3270.py start --visible
.venv\Scripts\python m3270.py screen
.venv\Scripts\python m3270.py kw 'Write Bare In Position' '%{HML_USUARIO}' 10 20
.venv\Scripts\python m3270.py steps
.venv\Scripts\python m3270.py stop
```

## 5. Pedir um teste ao Copilot

No chat do Copilot (modo agente), digite `/novo-teste` e descreva o cenário. Por exemplo: *"conta 0001/1234567 mostra o titular MARIA DA SILVA TESTE"*. O agente vai explorar a tela, escrever `suites/<cenario>.robot`, rodar o teste e fazer a prova de falha. Você aprova cada passo.
