# 0013: Sem gravação da navegação manual no wc3270

**Status:** Rejeitado · **Data:** 2026-12-10 · **Épico:** E10 · **Validação:** E10-H3 (spike)

## Contexto
O E10-H3 propôs um "codegen" como o do Playwright: o analista navega no `wc3270` visível e a sessão transforma isso em passos `.robot`. Restrição dura: sem trace do emulador, porque o trace registra as teclas digitadas, inclusive a senha (ADR-0004).

Hipótese testada: ler o buffer (`ReadBuffer`, ADR-0012) em intervalos curtos e inferir `Write Bare In Position` pelos campos modificados e a tecla AID pela troca de tela.

## Resultado do spike (2026-12-10, ws3270/wc3270 4.5ga6)
- **A tecla AID não é observável sem trace.** O `Query()` do emulador não tem nada como "última AID" (consultados: `ConnectionState`, `Cursor`, `Formatted`, `KeyboardLock`, `Stats*`, `Tls*` e os demais). A troca de tela não diz se foi `Enter`, `PF5` ou `PA1`. Inferir errado aqui é grave: `PF5` é justamente a tecla que efetiva.
- **Os valores digitados podem se perder.** Depois da AID o host apaga a tela; o que foi digitado só aparece no buffer se a leitura acontecer antes, o que depende de tempo.
- **O buffer contém a senha em claro** (achado do ADR-0012). Gravar exigiria decidir, campo a campo, qual `%{VAR}` usar, e o valor passaria pela memória da gravação.
- O trace de tela (`ScreenTraceFile`) também não registra a AID e grava o conteúdo das telas: mesmo problema, com mais risco.

## Decisão
**Não implementar** a gravação da navegação manual. O caminho para o analista que prefere conduzir é **ditar** os passos ao agente, que usa `fill`/`press` (E9): cada passo é aprovado e cai no diário como keyword da Mainframe3270, e `steps --suite` (E10-H1) gera a suíte.

## Alternativas consideradas
- **Trace do emulador:** registra a senha digitada. Proibido.
- **Inferir a AID pela tela seguinte:** ambíguo e perigoso (`PF5` de efetivação).
- **Proxy TN3270 entre o wc3270 e o host, lendo a AID do datastream:** abriria uma porta TCP nossa e veria a senha no tráfego. Contradiz o CLAUDE.md (named pipe, nunca porta) e a ADR-0004.

## Consequências
- Nenhum código novo. O E10 fecha com `steps --suite` e trechos do diário.
- Se uma versão futura do x3270 expuser a última AID por `Query`, reabrir com um ADR novo.
