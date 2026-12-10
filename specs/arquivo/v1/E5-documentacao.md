# E5: Documentação (Astro)

**Status:** Em andamento · **Depende de:** E3 · **ADR:** [0009](../../../adrs/E5-documentacao/0009-docs-astro-starlight-gerada-em-ci.md)

**Objetivo:** site **Astro + Starlight** em `docs/`, gerado em CI. A estação corporativa não precisa de Node. O que é gerado vem do código e nunca é copiado à mão.

| Página | Fonte |
|---|---|
| Introdução: o que é, o que não é | Escrita à mão |
| Instalação corporativa: wheels internos, wc3270 portátil, liberações | Escrita à mão (resultados do E0) |
| Guia rápido: simulador + `/novo-teste` em 10 minutos | Escrita à mão |
| Referência da CLI `m3270` | Gerada do `--help` |
| Referência de keywords da Mainframe3270 (versão fixada) | Gerada: libdoc JSON |
| Fluxo do agente e pontos de controle | Escrita à mão (espelha o E4) |
| Simulador | Escrita à mão |
| Segurança | Escrita à mão |

---

### E5-H1: Esqueleto Starlight + build em CI
**Status:** Concluído
Projeto Starlight mínimo e um workflow de CI que gera o site e falha se a geração falhar.

**Critérios de aceite:**
- [x] `npm run build` em `docs/` gera o site sem erros (Astro 7, Starlight 0.43).
- [x] O CI falha se o build falhar (`.github/workflows/docs.yml`; o `npm run build` roda o gerador antes e para se ele falhar).

### E5-H2: Referência de keywords gerada
**Status:** Concluído
No build, `docs/scripts/gerar_referencia.py` roda o libdoc (`docs/src/data/mainframe3270.json`). Uma página Astro renderiza o JSON (nome, argumentos, documentação), sem plugin de terceiros.

**Critérios de aceite:**
- [x] A página lista todas as keywords da versão fixada no `requirements.txt` (45 na 4.4).
- [x] O build falha se o libdoc falhar.
- `tests/documentacao.robot` › Gerador Produz Referencia De Keywords E Da CLI

### E5-H3: Referência da CLI gerada
**Status:** Concluído
No build, `python m3270.py <cmd> --help` de cada subcomando vira uma página.

**Critérios de aceite:**
- [x] Todos os subcomandos aparecem.
- `tests/documentacao.robot` › Todo Subcomando Tem Help *(garante a fonte)*

### E5-H4: Páginas escritas à mão
**Status:** Em andamento (páginas prontas; falta validação por alguém de fora do projeto)
Introdução, instalação corporativa, guia rápido, fluxo do agente, simulador, segurança. Curtas, com links para specs e ADRs quando fizer sentido.

**Critérios de aceite:**
- [ ] Alguém de fora do projeto segue o guia rápido sem ajuda e chega a uma suíte passando contra o simulador.

---

## Notas

- Rodar localmente: `cd docs && npm install && npm run build`, com o Python do venv no `PATH` (o gerador precisa do Robot e da Mainframe3270).
- Os JSON gerados (`docs/src/data/*.json`) não são versionados: o build sempre os regenera.

## Backlog futuro
- Versionamento da documentação por release.
