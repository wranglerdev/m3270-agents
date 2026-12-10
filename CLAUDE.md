# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## m3270-agents

Permite que o **GitHub Copilot (modo agente, VS Code)** crie testes automatizados de aplicações mainframe 3270/COBOL em **Robot Framework + Mainframe3270**, sempre com um humano supervisionando. Ambiente-alvo: estação Windows corporativa de banco.

- Visão, restrições e riscos: [`specs/README.md`](specs/README.md)
- Backlog por épico (incremento 2, E7–E13): [`specs/`](specs/). O incremento 1 (E0–E6) está arquivado em [`specs/arquivo/v1/`](specs/arquivo/v1/README.md).
- Meta do incremento 2: paridade com o **Playwright MCP** via subcomandos da CLI (`fields`, `fill`, `press`, `steps --suite`, `resultado`...), sempre gravando keywords da Mainframe3270 ([ADR-0011](adrs/E9-acoes/0011-comandos-de-alto-nivel-gravam-keywords-da-mainframe3270.md)).
- Decisões de arquitetura: [`adrs/`](adrs/)

## Autonomia: revisão humana mínima

O desenvolvimento **deste repositório** acontece com o mínimo possível de revisão humana. Os princípios abaixo e a suíte verde substituem a revisão.

- **Siga o backlog sem pedir confirmação:** pegue a próxima história, implemente com TDD, atualize os status, faça commit e push na `main`.
- **Decida sozinho** o que os princípios resolvem (TDD/KISS/YAGNI, ADRs aceitos). Registre a decisão num ADR em vez de perguntar.
- **Pare e pergunte só quando:**
  - uma decisão contradiz um ADR `Aceito` ou o escopo;
  - exige dependência nova;
  - é irreversível fora do repo (publicar pacote, mexer em infraestrutura);
  - depende do ambiente corporativo real (histórias do E0 marcadas "estação corporativa").
- **A suíte verde é o portão.** Nunca faça push com `robot tests/` vermelho. Sem suíte verde, não há entrega.
- **Relate em poucas linhas o que foi feito** e o que ficou bloqueado, sem pedir aprovação de cada passo.

> Isso vale para quem **desenvolve** o projeto. O **produto** continua exigindo supervisão humana do agente do Copilot no banco (ADR-0008). Uma coisa não substitui a outra.

## Regras inegociáveis

### TDD
1. **Nenhum código de produção sem um teste `.robot` que falhou antes.** Ciclo: red → green → refactor.
2. Os critérios de aceite de cada história **são** os nomes dos casos de teste. Comece escrevendo esses casos.
3. Bug corrigido começa por um teste que o reproduz.
4. A suíte do projeto (`robot tests/`) roda localmente, contra o simulador, sem acesso a mainframe real.
5. Asserção nova passa pela **prova de falha**: rode uma vez com o valor esperado errado e veja o FAIL.

### KISS
- Use a **Mainframe3270 como está**. Não escreva wrapper nem keyword que só renomeia outra.
- **Só stdlib** no nosso código Python. Única dependência de runtime: `robotframework` + `robotframework-mainframe3270`.
- Sem camadas de abstração, plugins, fábricas ou arquivos de configuração próprios. Configuração por argumentos de CLI e variáveis do Robot.
- Comunicação CLI ↔ sessão por **named pipe**. Não abra porta TCP.
- Compatível com **Python 3.8+**: sem `match`, sem `X | Y` em anotações, sem `str.removeprefix`.

### YAGNI
- Só implemente o que está numa história do backlog. Ideia nova vai para a seção "Backlog futuro" do épico, não para o código.
- Não reimplemente o que o Robot já faz: retries, templates, paralelismo, relatórios, evidências.

### Segurança (ambiente bancário)
- **Nunca** escreva, logue, imprima ou commite credenciais. Segredos só como `%{VAR}` (variável de ambiente definida pelo humano).
- O diário de passos (`m3270 steps`) guarda a referência (`%{HML_SENHA}`), nunca o valor.
- Não use `--loglevel TRACE` nem trace do wc3270/ws3270 contra homologação.
- Testes que alteram dados recebem a tag `altera-dados` e ficam fora da execução padrão.
- O simulador escuta **somente** em `127.0.0.1`.
- Não acrescente MCP, Linux/s3270 nem lib 3270 própria: estão fora do escopo (ver ADRs 0001 e 0002).

## Estrutura do código

```
m3270-agents/
├─ m3270.py                       # CLI: sessão, ver, agir, gerar, diagnosticar     (E3, E8–E11)
├─ m3270_formato.py               # só formata: tela com régua, células .robot, suíte gerada, resultado
├─ sessao/
│  ├─ sessao.robot                # sessão Robot viva que executa os comandos         (E3)
│  └─ SessaoViva.py               # named pipe, run_keyword, diário, fields/fill/press (E3, E8, E9)
├─ simulador/
│  ├─ __main__.py                 # python -m simulador [--port 3270]                 (E1)
│  ├─ host3270.py                 # protocolo TN3270 mínimo (Telnet + 3270 datastream)(E1)
│  └─ app.py                      # telas e transições da aplicação fake              (E1)
├─ suites/                        # testes de negócio (criados pelo agente/time)      (E2)
│  ├─ consulta_conta.robot
│  └─ resources/telas/*.resource  # uma por tela: coordenadas + keywords de negócio
├─ tests/                         # suíte do PRÓPRIO projeto, em Robot
│  ├─ __init__.robot              # sobe/derruba o simulador (porta 3271) e põe tools/wc3270 no PATH
│  ├─ simulador.robot  cli.robot  seguranca.robot  exemplo.robot  copilot.robot  copilot_ferramentas.robot  documentacao.robot
│  └─ resources/                  # comum.resource, cli.resource e helpers Python de teste
├─ .github/                       # instruções, agente e skill do Copilot             (E4)
│  └─ workflows/docs.yml          # CI: gera a referência e o site                    (E5)
├─ docs/                          # Astro + Starlight, gerado em CI                   (E5)
│  └─ scripts/gerar_referencia.py # libdoc da Mainframe3270 + --help da CLI → src/data/*.json
├─ specs/                         # visão + backlog ativo por épico; arquivo/v1/ = incremento 1
├─ adrs/                          # decisões de arquitetura, uma pasta por épico
├─ tools/wc3270/                  # wc3270/ws3270 portátil (não versionado) + HASHES.txt
└─ requirements.txt               # versões fixas
```

Responsabilidades fixas: `host3270.py` só fala protocolo; `app.py` só tem telas e regras; `m3270.py` repassa e `m3270_formato.py` formata; a lógica de execução fica em `SessaoViva.py`. A lista de subcomandos vem de `m3270.subcomandos()` (docs e testes usam a mesma fonte). Se um arquivo Python nosso passar de ~200 linhas, reavalie o que entrou sem história.

## Comandos

```bash
python -m venv .venv && .venv\Scripts\python -m pip install -r requirements.txt   # repositório interno no banco
# wc3270/ws3270 portátil em tools/wc3270/ (zip oficial; conferir HASHES.txt)
.venv\Scripts\python -m simulador                       # simulador em 127.0.0.1:3270
.venv\Scripts\python -m robot --outputdir results tests  # suíte do projeto (precisa ficar verde)
.venv\Scripts\python -m robot --outputdir results --exclude altera-dados suites   # suítes de negócio
.venv\Scripts\python m3270.py --help                    # CLI do agente
```

A suíte `tests/` põe `tools/wc3270` no `PATH` e sobe o simulador na porta 3271 sozinha.

**Um teste só:** sempre aponte para a pasta `tests` (o `Suite Setup` que sobe o simulador está em `tests/__init__.robot`; rodar `tests/cli.robot` direto pula esse setup) e filtre:

```bash
.venv\Scripts\python -m robot --outputdir results --suite cli tests                 # um arquivo
.venv\Scripts\python -m robot --outputdir results --test "*Nome do caso*" tests     # um caso
.venv\Scripts\python -m robot --outputdir results --include E3-H2 tests             # uma história (tags = id da história)
```

**Site de documentação** (`docs/`, Node): `npm ci`, depois `npm run dev` ou `npm run build`. Os dois rodam antes `scripts/gerar_referencia.py`, que precisa do `requirements.txt` instalado no Python do `PATH`. `docs/src/data/*.json` é gerado e não é versionado. O CI (`docs.yml`) publica no GitHub Pages a partir da `main`.

Se o `robot` quebrar com `unknown encoding: utf-8:surrogateescape`, rode antes `$env:PYTHONIOENCODING = 'utf-8'` (o Robot não aceita o sufixo do tratador de erro).

## Como a CLI e a sessão se encaixam

- `m3270 start` gera um `authkey` aleatório em `.m3270/` (na pasta atual, não versionada) e sobe `python -m robot sessao/sessao.robot` em subprocesso. O console vai para `.m3270/robot.log` e os resultados para `.m3270/resultados/`.
- `sessao.robot` abre a conexão com a Mainframe3270 e chama `Aguardar Comandos`. A `SessaoViva.py` escuta um named pipe `m3270-<usuário>-<sha1 da pasta>` (`multiprocessing.connection`, `AF_PIPE`, autenticado pelo `authkey`), por isso existe uma sessão por usuário e por pasta de trabalho.
- Cada `kw` vira `BuiltIn().run_keyword(nome, *args)` com os argumentos **sem resolver**: o Robot resolve `%{VAR}`, e o log e o diário guardam só a referência. Os passos que dão PASS entram no diário, que o `steps` devolve; a CLI só formata (régua, `${SPACE}`/`${EMPTY}`).
- A sessão encerra sozinha depois de 900 s ociosa: uma thread vigia o tempo e manda `stop` pelo próprio pipe.

## Fluxo de trabalho

1. Pegue a próxima história **pendente** do épico ativo em `specs/` (ordem em `specs/README.md`; `specs/arquivo/` é só leitura).
2. Decisão de arquitetura nova ou alterada? Escreva ou atualize o ADR na pasta do épico (`adrs/<épico>/`) **antes** do código.
3. Escreva os casos `.robot` dos critérios de aceite e veja-os falhar.
4. Implemente o mínimo para passar. Refatore com a suíte verde.
5. Marque a história como concluída no arquivo do épico.
6. Commit seguindo o padrão abaixo.

## Padrão de commits (Conventional Commits)

```
<tipo>(<escopo>): <descrição no imperativo, minúscula, sem ponto final>

[corpo opcional: o porquê, não o como]

[rodapé opcional: Refs: E3-H2 | BREAKING CHANGE: ...]
```

| Tipo | Uso |
|---|---|
| `feat` | Comportamento novo (história do backlog) |
| `fix` | Correção de bug |
| `test` | Só testes (novos casos, ajuste de suíte) |
| `refactor` | Mudança sem alterar comportamento |
| `docs` | Specs, ADRs, CLAUDE.md, README, site Astro |
| `chore` | Manutenção: `.gitignore`, dependências, scripts |
| `ci` | Pipelines |
| `build` | Empacotamento, wheels, `requirements.txt` |

**Escopos:** `simulador`, `sessao`, `cli`, `suites`, `copilot`, `docs`, `specs`, `adr`, `repo`.

Exemplos:
```
feat(simulador): renderiza tela de login com campo de senha não exibível
test(cli): cobre steps sem vazar valor de segredo
docs(adr): registra decisão do named pipe (0004)
fix(sessao): encerra sessão após 15 min ociosa
```

Regras:
- Um commit = uma mudança lógica. Teste e implementação da mesma história podem ir juntos.
- Nunca commite com `robot tests/` vermelho na `main`.
- Mudança incompatível: `!` depois do tipo (`feat(cli)!: ...`) + `BREAKING CHANGE:` no rodapé.
- Rodapé `Refs: <id da história>` sempre que houver história.
