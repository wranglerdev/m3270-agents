# 0009: Documentação em Astro Starlight, gerada em CI

**Status:** Proposto · **Data:** 2026-12-09 · **Épico:** E5

## Contexto
Precisamos de documentação de API (CLI e keywords) e de guias. A estação corporativa pode não ter Node.js, e documentação copiada à mão fica desatualizada.

## Decisão
- Site **Astro + Starlight** em `docs/`, gerado **só no CI**.
- Referência de keywords gerada no build com `python -m robot.libdoc Mainframe3270 docs/src/data/mainframe3270.json` e renderizada por uma página Astro própria, sem plugin.
- Referência da CLI gerada do `--help`.
- Build falha se qualquer geração falhar.

## Alternativas consideradas
- **Só o HTML do libdoc:** zero esforço, mas não cobre a CLI nem os guias.
- **MkDocs:** é Python, mas foi pedido Astro e ele não traz ganho que justifique a troca.
- **Plugin de terceiros para libdoc no Astro:** mais uma dependência. A página própria é pequena.

## Consequências
- Uma fonte de verdade para a referência: o código e a lib na versão fixada.
- Node só no CI, nunca na estação do analista.
- Quem quiser consultar offline usa o HTML do libdoc, gerado pelo mesmo comando.
