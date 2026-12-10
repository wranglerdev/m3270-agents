# E6: Piloto em homologação

**Status:** Pendente · **Depende de:** E4

**Objetivo:** provar o fluxo numa transação real, **somente leitura**, com um analista do time de negócio.

---

### E6-H1: Escolha da transação e critérios de aceite
**Status:** Pendente
Junto com o time de negócio: uma transação somente leitura, com dados de teste estáveis e um resultado esperado claro.

**Critérios de aceite:**
- [ ] Transação, dados de teste, resultado esperado e responsável registrados neste arquivo.
- [ ] Credenciais de teste fornecidas pelo processo oficial do banco.

### E6-H2: Suíte do piloto criada pelo fluxo
**Status:** Pendente
O analista roda `/novo-teste` contra homologação. O resultado é revisado e entra em `suites/`.

**Critérios de aceite:**
- [ ] Suíte passa em homologação.
- [ ] Prova de falha feita.
- [ ] Nenhum segredo em chat, arquivos ou `output.xml` (verificação manual + `tests/seguranca.robot` verde).
- [ ] Tempo total do fluxo e pontos de atrito registrados neste arquivo.

### E6-H3: Retrospectiva
**Status:** Pendente
O que funcionou, o que travou, o que vai para o backlog. Atualizar ADRs se alguma decisão mudar.

**Critérios de aceite:**
- [ ] Seção "Retrospectiva" preenchida neste arquivo.
- [ ] Itens novos adicionados ao "Backlog futuro" do épico correspondente.

---

## Backlog futuro
(vazio)
