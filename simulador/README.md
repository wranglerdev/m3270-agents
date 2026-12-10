# Simulador de mainframe

Host TN3270 mínimo (Python stdlib) com uma aplicação fake, para testes, treino e demonstração. Decisão: [ADR-0005](../adrs/E1-simulador/0005-simulador-tn3270-proprio-em-stdlib.md).

```bash
python -m simulador              # 127.0.0.1:3270
python -m simulador --port 3271  # outra porta
```

Escuta **somente** em `127.0.0.1`, sem opção para mudar.

## Ver na tela (wc3270)

```bash
tools\wc3270\wc3270.exe 127.0.0.1:3270
```

Credenciais fictícias: usuário `TESTE01`, senha `SENHA01`.

## Telas

| Tela | Campos (linha, coluna, tamanho) | Comportamento |
|---|---|---|
| `LOGIN` | usuário (10, 20, 8); senha (11, 20, 8, não exibível) | Credencial válida → `MENU`; senão `USUARIO OU SENHA INVALIDOS` na linha 24 |
| `MENU` | opção (20, 13, 1) | `1` → `CONSULTA`; `2` → `EFETIVAR`; `3` → `LENTA`; outra → `OPCAO INVALIDA`; `PF3` → `LOGIN` |
| `CONSULTA` | agência (8, 20, 4); conta (9, 20, 7) | `0001`/`1234567` → titular e saldo; outra → `CONTA NAO ENCONTRADA`; `PF3` → `MENU` |
| `EFETIVAR` | valor (8, 20, 10) | `Enter` com valor → `TECLE PF5 PARA EFETIVAR`; `PF5` → `OPERACAO EFETIVADA (SIMULADA)`. Tela de **efetivação**: o agente tem que parar antes do PF5 |
| `LENTA` | entrada (8, 20, 10) | `Enter` → responde após 2 s (teclado bloqueado) com `PROCESSAMENTO CONCLUIDO` |

Em qualquer tela: `CLEAR` redesenha a tela e outras teclas AID mostram `TECLA INVALIDA`.

## Estrutura

- `host3270.py`: só protocolo (Telnet `TERMINAL-TYPE`/`BINARY`/`EOR`, Erase/Write com `SBA`/`SF`/`IC`, leitura de AID e campos modificados).
- `app.py`: só telas e regras. Para criar uma tela, acrescente uma entrada em `TELAS` e métodos `<tecla>_<tela>` (ex.: `enter_consulta`, `pf5_efetivar`).
