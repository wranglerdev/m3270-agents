# E13: Validação no banco

**Status:** Em andamento · **Depende de:** — · **Onde:** estação corporativa real, com pessoas do banco

**Objetivo:** fechar o que o incremento 1 deixou aberto por depender do ambiente corporativo ou de pessoas. As histórias mantêm **os IDs originais**; o detalhe completo, com os resultados locais já obtidos, está no [arquivo do v1](arquivo/v1/README.md). Nenhuma delas é feita pelo agente de desenvolvimento sozinho: o CLAUDE.md manda parar e perguntar.

Ao rodar aqui, use as ferramentas do incremento 2 que já estiverem prontas: o piloto (E6) fica mais barato com `fields`, `fill`, `press` e `steps --suite`.

---

## Do spike ([E0](arquivo/v1/E0-spike.md))

| História | O que falta | Status |
|---|---|---|
| E0-H1: Dependências Python | Python homologado (≥ 3.8) e pacotes do repositório interno, com versões. | Em andamento |
| E0-H2: Emulador portátil | Antivírus/EDR libera `wc3270.exe`/`ws3270.exe`; `-scriptport` em `127.0.0.1` sem bloqueio do firewall. | Em andamento |
| E0-H3: Copilot em modo agente | Política da organização: modo agente, instruções, skill, agente personalizado, terminal com aprovação. | Pendente |
| E0-H4: Sessão Robot viva | Loop com `run_keyword` e named pipe sem alerta de segurança na estação. | Em andamento |
| E0-H5: Host de homologação | Interface, modelo, codepage, TLS e campo de senha fora do `Read All Screen`/screenshot no host real. **Incluir:** `m3270 fields` não mostra o conteúdo do campo de senha no host real (E8-H1). | Em andamento |

## Do Copilot ([E4](arquivo/v1/E4-copilot.md), roteiro em [E4-aceite](arquivo/v1/E4-aceite.md))

| História | O que falta | Status |
|---|---|---|
| E4-H2: Instruções | Teste manual: o Copilot escreve um `.robot` seguindo as convenções sem lembrete. | Em andamento |
| E4-H3: Agente e `/novo-teste` | Roteiro de aceite com o Copilot real (5 verificações). Repetir com as ferramentas do incremento 2 quando o E12-H1 fechar. | Em andamento |
| E4-H4: Modo degradado | Só se o E0-H3 apontar bloqueio. | Pendente |

## Da documentação ([E5](arquivo/v1/E5-documentacao.md))

| História | O que falta | Status |
|---|---|---|
| E5-H4: Páginas escritas à mão | Alguém de fora do projeto segue o guia rápido sem ajuda e chega a uma suíte passando contra o simulador. | Em andamento |

## Piloto ([E6](arquivo/v1/E6-piloto.md))

| História | O que falta | Status |
|---|---|---|
| E6-H1: Transação e critérios | Transação somente leitura, dados de teste, esperado, responsável e credenciais pelo processo oficial. | Pendente |
| E6-H2: Suíte do piloto | `/novo-teste` em homologação; suíte passa, prova de falha, nenhum segredo vazado; tempo e atritos registrados. | Pendente |
| E6-H3: Retrospectiva | O que funcionou e o que travou; itens novos no backlog futuro dos épicos. | Pendente |

Os critérios de aceite de cada história são os do arquivo original. Ao concluir uma, marque aqui e registre a data e o resultado no ADR correspondente.
