# E7: Simulador v2

**Status:** Concluído · **Depende de:** — · **ADR:** [0005](../adrs/E1-simulador/0005-simulador-tn3270-proprio-em-stdlib.md)

**Objetivo:** dar ao simulador o que as ferramentas novas precisam exercitar: campos com atributos variados (numérico, intenso, pré-preenchido) e uma lista paginada, comum em transações CICS reais. Continua stdlib, `127.0.0.1`, dados fictícios.

---

### E7-H1: Atributos de campo variados
**Status:** Concluído
Na `CONSULTA`, agência e conta passam a ser numéricas. Na `EFETIVAR`, aparece um campo de entrada pré-preenchido (`MOEDA: BRL`) e um campo intensificado. Base para o `fields` (E8-H1) mostrar atributos reais.

**Critérios de aceite:**
- `tests/simulador.robot` › Campo Numerico Recusa Letra *(validação no host, com `SOMENTE NUMEROS` na linha 24, para não depender da configuração de trava numérica do emulador)*
- `tests/simulador.robot` › Campo Pre Preenchido Aparece Na Tela
- Os casos do E1 e do E4-H1 continuam verdes.

### E7-H2: Tela EXTRATO com paginação
**Status:** Concluído
Opção `4` do menu → `EXTRATO` da conta fictícia, com 30 lançamentos em páginas de 10. `PF8` avança, `PF7` volta; na última página, `PF8` mostra `ULTIMA PAGINA` na linha 24. Linha 3 mostra `PAGINA n/3`.

**Critérios de aceite:**
- `tests/simulador.robot` › Extrato Mostra Primeira Pagina
- `tests/simulador.robot` › PF8 Avanca E PF7 Volta Pagina
- `tests/simulador.robot` › PF8 Na Ultima Pagina Avisa

---

## Backlog futuro
- Modelos 3278-3/4/5 (herdado do E1).
- Telas espelhando transações reais (sem dados reais), quando o piloto pedir.
