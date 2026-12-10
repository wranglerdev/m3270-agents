# 0012: Campos da tela via `ReadBuffer` da conexão da Mainframe3270

**Status:** Proposto · **Data:** 2026-12-09 · **Épico:** E8 · **Validação:** E8-H1, E0-H5 (host real)

## Contexto
O `m3270 fields` (E8-H1) precisa saber onde começa cada campo e seus atributos (protegido, oculto, numérico). A Mainframe3270 4.4 não tem keyword para isso: `Execute Command` descarta a resposta do emulador. O ws3270 tem a ação `ReadBuffer(Ascii)`, que devolve cada posição da tela e as ordens `SF(c0=xx)` com o byte de atributo.

Verificado em 2026-12-09 contra o simulador: `BuiltIn().get_library_instance("Mainframe3270").mf.exec_command(b"ReadBuffer(Ascii)").data` devolve as 24 linhas; o campo de senha aparece como `SF(c0=cc)` (não protegido, não exibível) e o de usuário como `SF(c0=c0)`.

**Achado importante:** depois de digitar no campo de senha, o `ReadBuffer` devolve o conteúdo em claro (`SF(c0=cd) 53 45 4e 48 41 30 31` = `SENHA01`). O atributo não exibível só esconde na tela; o buffer guarda o valor.

## Decisão
A `SessaoViva.py` lê o buffer pela conexão atual da instância da Mainframe3270 (`.mf`, o `Emulator` do `py3270` embutido), **numa única função** coberta por teste. O conteúdo de campo com atributo não exibível é descartado nessa função, antes de qualquer formatação, log ou resposta pelo pipe.

## Alternativas consideradas
- **Inferir campos pelo texto do `Read All Screen`:** não distingue campo de rótulo nem detecta campo oculto vazio.
- **Abrir uma segunda conexão ws3270 própria:** outra sessão no mainframe, sem o estado da primeira. Fora de questão.
- **Pedir uma keyword à Mainframe3270 (upstream):** desejável, mas não controlamos o prazo nem a liberação da versão nova no banco. Fica no backlog futuro.

## Consequências
- Dependemos de um atributo interno (`mf`) da Mainframe3270, fixada em `requirements.txt`. Uma atualização da biblioteca precisa rodar `tests/` antes; a quebra aparece em `Fields ...` e em nenhum outro lugar.
- `ReadBuffer` não passa pelo log do Robot: o conteúdo lido não vai para o `output.xml`.
- O filtro de campo oculto é a única barreira entre a senha digitada e a saída do `fields`: tem caso próprio em `tests/seguranca.robot`, com prova de falha.
