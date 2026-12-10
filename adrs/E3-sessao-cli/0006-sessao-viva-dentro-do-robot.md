# 0006: Sessão exploratória roda dentro do próprio Robot

**Status:** Proposto · **Data:** 2026-12-09 · **Épico:** E3 · **Validação:** E0-H4

## Contexto
O agente precisa explorar telas passo a passo numa sessão 3270 que continue aberta entre um comando e outro, sem refazer o login a cada passo.

Ao ler o código da Mainframe3270 (v4.4), vimos que ela depende de uma execução Robot ativa para várias coisas:
- `run_on_failure_keyword` (padrão `Take Screenshot`) chama `BuiltIn().run_keyword`;
- a pasta de screenshots vem de `${OUTPUT_DIR}`;
- a conversão de tipos dos argumentos é feita pelo Robot, não pela lib.

## Decisão
A sessão viva **é uma execução Robot**: `robot sessao/sessao.robot`, com um único teste que chama a keyword `Aguardar Comandos` (`sessao/SessaoViva.py`). Essa keyword lê comandos do named pipe (ADR-0007) e executa cada um com `BuiltIn().run_keyword`, passando os argumentos **sem resolver** (ex.: `%{HML_SENHA}`). O próprio Robot resolve as variáveis, e o log registra só a referência. Falhas são capturadas e devolvidas sem encerrar o loop. O diário guarda os argumentos como recebidos.

## Alternativas consideradas
- **Instanciar a Mainframe3270 direto em Python, fora do Robot**, com `run_on_failure_keyword=None` e conversão de tipos feita por nós: funciona, mas reimplementa conversão de tipos e perde screenshot em falha e `output.xml`. É o **plano B**, caso o E0-H4 mostre problemas.
- **Daemon com py3270 direto:** o vocabulário da exploração seria diferente do da suíte final, e o `steps` não poderia ser colado como teste.

## Consequências
- Explorar e testar usam o mesmo runtime e as mesmas keywords. `steps` vira teste quase sem edição.
- A exploração gera seu próprio `log.html`, que serve de evidência do que o agente fez.
- Risco: um teste Robot que dura minutos em loop, com falhas capturadas em Python, pode marcar status estranhos no log. A validação é o E0-H4.

## Validação local (2026-12-09)
Protótipo com named pipe + `BuiltIn().run_keyword`: falhas capturadas, loop mantido, teste termina PASS, keywords que falharam aparecem como FAIL no log (o que é desejável). Resolver as variáveis antes com `replace_variables` **vazava o valor** para o `output.xml`; passar sem resolver registra só `%{VAR}`. Falta confirmar na estação corporativa.
