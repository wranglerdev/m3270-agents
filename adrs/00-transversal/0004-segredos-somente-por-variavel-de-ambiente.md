# 0004: Segredos só por variável de ambiente (`%{VAR}`)

**Status:** Proposto · **Data:** 2026-12-09 · **Épico:** Transversal · **Validação:** E0-H4, E0-H5

## Contexto
Os testes fazem login no mainframe. Num banco, logs são auditados e retidos, e o histórico do chat do agente também é um registro. O Robot grava em `output.xml`/`log.html` os argumentos das keywords. Com `--loglevel TRACE`, ele grava também os valores resolvidos.

## Decisão
- Credenciais só existem como **variáveis de ambiente definidas pelo analista** no próprio terminal.
- Suítes, resources, comandos `m3270 kw` e o diário (`steps`) usam só a referência `%{VAR}`, nunca o valor.
- O agente nunca pede, recebe, digita nem exibe credenciais.
- Proibido `--loglevel TRACE` e trace do emulador contra homologação.

## Alternativas consideradas
- **Arquivo de variáveis com senha** (`--variablefile`): fica no disco e corre risco de ir para commit.
- **Cofre corporativo integrado:** depende do cofre de cada banco. Fica para quando houver um cenário real (pendente no `specs/README.md`).
- **Keyword própria que lê a variável e não loga:** a referência `%{VAR}` já resolve sem código novo.

## Consequências
- Zero código de proteção. A regra é de uso e fica garantida por testes em `tests/seguranca.robot`.
- Depende de a tela não ecoar o campo de senha (campo não exibível), a validar no E0-H5.
- **Nunca atribuir um segredo a uma variável do Robot** (`${x}=    Get Environment Variable    HML_SENHA`): o Robot loga a atribuição (`${x} = valor`) em nível INFO. Achado no E2 e coberto por `tests/exemplo.robot › Output Da Suite De Exemplo Nao Contem A Senha`. Para checar se existe, use uma expressão que devolva só booleano.
