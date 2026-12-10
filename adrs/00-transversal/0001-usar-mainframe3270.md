# 0001: Usar a Mainframe3270 em vez de uma lib 3270 própria

**Status:** Proposto · **Data:** 2026-12-09 · **Épico:** Transversal · **Validação:** E0-H1

## Contexto
Precisamos de keywords Robot Framework para conectar, navegar, ler e validar telas 3270 no Windows. A primeira versão da especificação propunha uma lib própria (`Terminal3270Library`), com 16 keywords sobre o `ws3270`.

A [robotframework-mainframe3270](https://github.com/MarketSquare/Robot-Framework-Mainframe-3270-Library) (MarketSquare, MIT, v4.4) já cobre esses cenários: conexão (inclusive várias sessões), escrita por posição, PF/Enter/comandos arbitrários, leitura por região e tela inteira, asserções, espera por texto e por campo, e screenshot em falha. Ela usa `wc3270` (visível) ou `ws3270`.

## Decisão
Usar a Mainframe3270 **como está**, com a versão fixada no `requirements.txt`. Não escrever wrapper nem keywords que só renomeiam as dela.

## Alternativas consideradas
- **Lib própria sobre o `ws3270`:** controle total e só stdlib, mas duplica algo maduro e mantido. Viola o YAGNI.
- **Fork da Mainframe3270:** só se um bloqueio real aparecer. Hoje não há nenhum.

## Consequências
- Muito menos código. O projeto passa a ser só a ponte com o agente, o simulador e as instruções.
- Dependências transitivas para liberar no repositório interno: `robotframework-pythonlibcore` e `html2image`.
- Em modo visível, a lib controla o `wc3270` por TCP em `127.0.0.1` (`-scriptport`), o que pode esbarrar no firewall corporativo (ver E0-H2).
- Ficamos sujeitos ao ciclo de releases da lib. Por isso a versão é fixada.
