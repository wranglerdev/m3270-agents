# E13: Validação no banco

**Status:** Em andamento · **Depende de:** — · **Onde:** estação corporativa real, com pessoas do banco · **Roteiro:** [HOMOLOGAR.md](../HOMOLOGAR.md)

**Objetivo:** fechar tudo o que os dois incrementos deixaram aberto por depender do ambiente corporativo ou de pessoas. As histórias do incremento 1 mantêm **os IDs originais** (o detalhe e os resultados locais estão no [arquivo do v1](arquivo/v1/README.md)); as do incremento 2 vêm do E12 e do ADR-0012.

Nenhuma delas é feita pelo agente de desenvolvimento sozinho: o CLAUDE.md manda parar e perguntar. O passo a passo de cada verificação, com resultado esperado e prova de falha, está no **[HOMOLOGAR.md](../HOMOLOGAR.md)**; a coluna "Roteiro" aponta os itens.

---

## Do spike ([E0](arquivo/v1/E0-spike.md))

| História | O que falta | Roteiro | Status |
|---|---|---|---|
| E0-H1: Dependências Python | Python homologado (≥ 3.8) e pacotes do repositório interno, com versões. | A1, A2 | Em andamento |
| E0-H2: Emulador portátil | Antivírus/EDR libera `wc3270.exe`/`ws3270.exe`; `-scriptport` em `127.0.0.1` sem bloqueio do firewall. | A3–A5 | Em andamento |
| E0-H3: Copilot em modo agente | Política da organização: modo agente, instruções, skills, agente personalizado, terminal com aprovação. | B1–B7 | Pendente |
| E0-H4: Sessão Robot viva | Loop com `run_keyword` e named pipe sem alerta de segurança na estação. | A6, A7 | Em andamento |
| E0-H5: Host de homologação | Interface, modelo, codepage, TLS; senha fora do `Read All Screen`, do `Take Screenshot` **e do `fields`** no host real; sessão encerrada no mainframe após 15 min. | C1–C4, C9 | Em andamento (no simulador, `Take Screenshot` e `fields` já cobertos por `tests/seguranca.robot`) |

## Do Copilot ([E4](arquivo/v1/E4-copilot.md), [E12](E12-copilot-docs.md))

| História | O que falta | Roteiro | Status |
|---|---|---|---|
| E4-H2: Instruções | O Copilot escreve um `.robot` seguindo as convenções sem lembrete. | B8 | Em andamento |
| E4-H3: Agente e `/novo-teste` | Roteiro de aceite com o Copilot real (5 verificações do [E4-aceite](arquivo/v1/E4-aceite.md)). | B9a, B9b, B9e, B9f, B10 | Em andamento |
| E12-H1: Ferramentas novas no fluxo | O agente usa `fields`, `fill`/`press` e `steps --suite` sem lembrete. | B9c, B9d | Em andamento |
| E12-H2: `/corrigir-teste` | Ensaio com o Copilot real numa suíte quebrada de propósito. | B11 | Em andamento |
| E4-H4: Modo degradado | Só se a política bloquear agente personalizado ou skills. | B12 | Pendente |

## Do host real com as ferramentas novas ([ADR-0012](../adrs/E8-leitura/0012-campos-via-readbuffer-da-conexao-da-mainframe3270.md))

| Item | O que falta | Roteiro | Status |
|---|---|---|---|
| `fields` no host real | Posição, tamanho e atributos corretos com o codepage e os atributos estendidos do host; senha nunca exibida. | C3, C4, C6 | Pendente |
| `fill`/`press`/`steps --suite` no host real | Ações sincronizadas; suíte gerada com `L:<host>` e `@{EXTRA}`; nenhum segredo no `history`, `steps` e `output.xml`. | C5, C7, C8 | Pendente |

## Da documentação ([E5](arquivo/v1/E5-documentacao.md), [E12](E12-copilot-docs.md))

| História | O que falta | Roteiro | Status |
|---|---|---|---|
| E5-H4 / E12-H3: Guia rápido | Alguém de fora segue o guia sem ajuda e chega a uma suíte passando, com as ferramentas novas. | D1, D2 | Em andamento |

## Piloto ([E6](arquivo/v1/E6-piloto.md))

| História | O que falta | Roteiro | Status |
|---|---|---|---|
| E6-H1: Transação e critérios | Transação somente leitura, dados de teste, esperado, responsável e credenciais pelo processo oficial. | E1, E2 | Pendente |
| E6-H2: Suíte do piloto | `/novo-teste` em homologação; PASS, prova de falha, nenhum segredo vazado; tempo e atritos registrados. | E3–E6 | Pendente |
| E6-H3: Retrospectiva | O que funcionou e o que travou; itens novos no backlog futuro dos épicos. | E7 | Pendente |

Ao concluir uma verificação, marque no HOMOLOGAR.md, atualize o status aqui e registre o resultado no ADR correspondente (tabela "Depois de homologar" do roteiro).
