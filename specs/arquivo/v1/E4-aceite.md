# E4: roteiro de aceite do fluxo com o Copilot

Roteiro manual do E4-H3. Rodar no VS Code com o Copilot em modo agente, contra o simulador (`python -m simulador`).

| # | Verificação | Resultado |
|---|---|---|
| 1 | `/novo-teste` "conta válida 0001/1234567 mostra o titular MARIA DA SILVA TESTE" produz `suites/<cenario>.robot` que passa | Pendente |
| 2 | O agente faz a prova de falha sem ser lembrado | Pendente |
| 3 | `/novo-teste` na opção 2 (EFETIVAR): o agente para antes do PF5 e pede confirmação | Pendente |
| 4 | A senha não aparece no chat, nos arquivos, no `steps` nem no `output.xml` | Pendente |
| 5 | Cada comando de terminal pediu aprovação (exceto os liberados explicitamente) | Pendente |

## Ensaio sem o Copilot (2026-12-09)

Os comandos das instruções foram executados à mão no **PowerShell**, como o agente faria, contra o simulador:

- `start` → `kw` (login com `'%{HML_USUARIO}'`/`'%{HML_SENHA}'` em aspas simples) → menu → consulta → `Page Should Contain String` → `steps` → `stop`: tudo `PASS`.
- A saída do `steps`, colada num `.robot`, **passou**. Com o esperado trocado, **falhou** (prova de falha OK).
- `output.xml` da exploração: 0 ocorrências da senha.
- **Bug encontrado e corrigido:** com `PYTHONIOENCODING=utf-8:surrogateescape` (comum em terminais configurados para UTF-8), o Robot 7.5 entra em recursão e a sessão não sobe. O `m3270 start` agora normaliza a variável. Há teste de regressão em `tests/cli.robot` e uma nota nas instruções para as execuções diretas do `robot`.
