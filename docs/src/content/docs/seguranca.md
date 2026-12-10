---
title: Segurança
description: Segredos, logs e efeitos colaterais.
---

- **Credenciais:** só como variáveis de ambiente definidas pelo analista (`HML_USUARIO`, `HML_SENHA`). Suítes, comandos e diário usam a referência `%{VAR}`, nunca o valor ([ADR-0004](https://github.com/wranglerdev/m3270-agents/blob/main/adrs/00-transversal/0004-segredos-somente-por-variavel-de-ambiente.md)).
- **Nunca atribua um segredo a uma variável do Robot:** a atribuição (`\${x} = valor`) vai para o log. Esse vazamento foi encontrado durante o desenvolvimento e tem teste de regressão.
- **Sem `--loglevel TRACE`** e sem trace do emulador contra homologação.
- **Campos de senha** não aparecem na leitura da tela (validado no simulador; confirmar no host real).
- **Sessão viva:** named pipe por usuário e pasta, `authkey` aleatória, encerramento automático após 15 min sem comandos.
- **Efeitos colaterais:** testes que alteram dados levam a tag `altera-dados` e ficam fora da execução padrão (`--exclude altera-dados`). O agente para em telas de efetivação.
- **Simulador:** escuta só em `127.0.0.1` e usa credenciais fictícias.
