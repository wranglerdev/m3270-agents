# 0011: Comandos de alto nível da CLI gravam keywords da Mainframe3270

**Status:** Aceito · **Data:** 2026-12-09 (aceito em 2026-12-10, com o E9 implementado e testado) · **Épico:** E9

## Contexto
O incremento 2 aproxima a CLI do Playwright MCP: o agente age por ref de campo (`fill c2 ...`) e por nome de tecla (`press pf8`), em vez de `kw` com coordenada e nome de keyword decorado. O CLAUDE.md proíbe wrapper ou keyword que só renomeia outra, e a suíte final precisa continuar sendo Robot + Mainframe3270 puro.

## Decisão
Um comando de alto nível só existe se **acrescenta algo além do nome**: resolver uma ref para coordenada, validar o campo antes de digitar, ou sincronizar depois de uma AID. Ele executa e grava no diário **as keywords da Mainframe3270 equivalentes** (`Write Bare In Position`, `Send Enter`, `Send PF`, `Execute Command`, `Wait Field Detected`), com os argumentos sem resolver. Nenhuma keyword nova é criada para as suítes. A lógica fica na `SessaoViva.py`; a `m3270.py` só formata e repassa.

## Alternativas consideradas
- **Só `kw`** (como no incremento 1): funciona, mas o agente lê coordenada a olho na régua e esquece a sincronização depois da AID. São os dois erros mais comuns no ensaio do E4.
- **Keywords próprias (`Preencher Campo`, `Apertar`) numa biblioteca nossa:** a suíte passaria a depender do projeto. Contradiz o KISS e a ADR-0001.
- **Gravar o comando da CLI no diário** (`fill c2 ...`): a ref só vale durante a exploração; a suíte não teria como reproduzir.

## Consequências
- O `steps` continua produzindo Robot puro: a suíte roda sem o `m3270` instalado.
- `fill` e `press` digitam na tela: nunca entram na liberação automática de comandos do VS Code.
- Cada comando novo precisa de um caso que cole a saída do `steps` numa suíte e rode (PASS).
