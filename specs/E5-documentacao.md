# E5: Documentação (Astro)

**Status:** Pendente · **Depende de:** E3 · **ADR:** [0009](../adrs/E5-documentacao/0009-docs-astro-starlight-gerada-em-ci.md)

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
**Status:** Pendente
Projeto Starlight mínimo e um workflow de CI que gera o site e falha se a geração falhar.

**Critérios de aceite:**
- [ ] `npm run build` em `docs/` gera o site sem erros.
- [ ] O CI falha se o build falhar.

### E5-H2: Referência de keywords gerada
**Status:** Pendente
No build, `python -m robot.libdoc Mainframe3270 docs/src/data/mainframe3270.json`. Uma página Astro renderiza o JSON (nome, argumentos, documentação), sem plugin de terceiros.

**Critérios de aceite:**
- [ ] A página lista todas as keywords da versão fixada no `requirements.txt`.
- [ ] O build falha se o libdoc falhar.

### E5-H3: Referência da CLI gerada
**Status:** Pendente
No build, `python m3270.py <cmd> --help` de cada subcomando vira uma página.

**Critérios de aceite:**
- [ ] Todos os subcomandos aparecem.
- [ ] `tests/cli.robot` › Todo Subcomando Tem Help *(garante a fonte)*

### E5-H4: Páginas escritas à mão
**Status:** Pendente
Introdução, instalação corporativa, guia rápido, fluxo do agente, simulador, segurança. Curtas, com links para specs e ADRs quando fizer sentido.

**Critérios de aceite:**
- [ ] Alguém de fora do projeto segue o guia rápido sem ajuda e chega a uma suíte passando contra o simulador.

---

## Backlog futuro
- Versionamento da documentação por release.
