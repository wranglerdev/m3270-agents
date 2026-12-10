---
name: novo-teste
description: Cria um teste Robot Framework para uma transação 3270, explorando a tela com supervisão
agent: Testador Mainframe
argument-hint: Cenário, transação e resultado esperado (ex.: consulta de conta inexistente mostra CONTA NAO ENCONTRADA)
---
Crie um novo teste automatizado de mainframe para o cenário descrito pelo analista.

Se faltar alguma destas informações, pergunte antes de começar:
- **Cenário:** o que está sendo testado, em uma frase.
- **Transação/caminho:** como se chega à tela (menu, código de transação).
- **Resultado esperado:** o texto ou estado que prova o comportamento.
- **Ambiente:** simulador local (padrão) ou homologação (host e porta).
- **Natureza:** somente leitura ou altera dados.

Depois siga o fluxo do agente Testador Mainframe, do passo 1 ao 8.
