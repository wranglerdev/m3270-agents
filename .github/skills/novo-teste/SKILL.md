---
name: novo-teste
description: Use quando o analista pedir um novo teste automatizado de uma tela ou transação mainframe 3270. Explora a tela numa sessão viva com a CLI m3270 e gera uma suíte Robot Framework + Mainframe3270, com aprovação do analista em cada passo.
argument-hint: Cenário, transação e resultado esperado (ex.: conta 0000000 mostra CONTA NAO ENCONTRADA)
disable-model-invocation: true
---
# Novo teste de mainframe

Crie um novo teste automatizado para o cenário descrito pelo analista.

Se faltar alguma destas informações, pergunte antes de começar:
- **Cenário:** o que está sendo testado, em uma frase.
- **Transação/caminho:** como se chega à tela (menu, código de transação).
- **Resultado esperado:** o texto ou estado que prova o comportamento.
- **Ambiente:** simulador local (padrão) ou homologação (host, porta e argumentos do emulador, como codepage).
- **Natureza:** somente leitura ou altera dados.

Depois siga **exatamente** o fluxo de 8 passos de `.github/agents/testador-mainframe.agent.md`, com os pontos **[PARE]**, respeitando as regras de `.github/copilot-instructions.md` e as convenções de `.github/instructions/robot.instructions.md`. Se o agente "Testador Mainframe" estiver disponível no seletor de agentes, prefira usá-lo.
