# 0005: Simulador TN3270 próprio em Python stdlib

**Status:** Proposto · **Data:** 2026-12-09 · **Épico:** E1

## Contexto
O TDD exige rodar a suíte localmente, rápido e sem mainframe. O agente e os analistas precisam treinar sem tocar em homologação. E o ambiente corporativo dificulta instalar softwares novos.

## Decisão
Escrever um **servidor TN3270 mínimo** em Python stdlib (`simulador/`), escutando só em `127.0.0.1`:
- negociação Telnet `TERMINAL-TYPE`, `BINARY` e `EOR`, sem TN3270E;
- Write com `SBA`/`SF`/`IC`;
- leitura de AID, cursor e campos modificados;
- modelo 3278-2.

Protocolo em `host3270.py`. Telas e regras em `app.py`, como funções Python simples.

## Alternativas consideradas
- **Hercules + MVS (TK4-/TK5):** mainframe emulado de verdade, mas pesado, difícil de liberar no banco, lento para subir e não determinístico para testes.
- **Ferramenta `playback` do x3270:** reproduz traces, mas é voltada a Unix e não tem lógica de tela (não reage aos dados digitados).
- **Lib TN3270 de terceiros:** mais uma dependência a liberar, para um protocolo cujo subconjunto necessário é pequeno.

## Consequências
- Testes rápidos e determinísticos, sem dependências extras. O mesmo simulador serve de demonstração no `wc3270`.
- Mais código nosso para manter. O subconjunto é pequeno, mas o protocolo tem armadilhas (escape de `0xFF`, endereçamento de 12/14 bits).
- O simulador pode aceitar coisas que o mainframe real rejeitaria. O piloto (E6) é a validação final.
