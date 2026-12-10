# CLAUDE.md: m3270-agents

Permite que o **GitHub Copilot (modo agente, VS Code)** crie testes automatizados de aplicações mainframe 3270/COBOL em **Robot Framework + Mainframe3270**, sempre com um humano supervisionando. Ambiente-alvo: estação Windows corporativa de banco.

- Visão, restrições e riscos: [`specs/README.md`](specs/README.md)
- Backlog por épico: [`specs/`](specs/)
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
├─ m3270.py                       # CLI: start | screen | kw | steps | stop          (E3)
├─ sessao/
│  ├─ sessao.robot                # sessão Robot viva que executa os comandos         (E3)
│  └─ SessaoViva.py               # escuta o named pipe, BuiltIn.run_keyword, diário  (E3)
├─ simulador/
│  ├─ __main__.py                 # python -m simulador [--port 3270]                 (E1)
│  ├─ host3270.py                 # protocolo TN3270 mínimo (Telnet + 3270 datastream)(E1)
│  └─ app.py                      # telas e transições da aplicação fake              (E1)
├─ suites/                        # testes de negócio (criados pelo agente/time)      (E2)
│  ├─ consulta_conta.robot
│  └─ resources/telas/*.resource  # uma por tela: coordenadas + keywords de negócio
├─ tests/                         # suíte do PRÓPRIO projeto, em Robot
│  ├─ __init__.robot              # sobe/derruba o simulador (porta 3271) e põe tools/wc3270 no PATH
│  ├─ simulador.robot  cli.robot  seguranca.robot  exemplo.robot  copilot.robot  documentacao.robot
│  └─ resources/                  # comum.resource, cli.resource e helpers Python de teste
├─ .github/                       # instruções, agente e prompt do Copilot            (E4)
│  └─ workflows/docs.yml          # CI: gera a referência e o site                    (E5)
├─ docs/                          # Astro + Starlight, gerado em CI                   (E5)
│  └─ scripts/gerar_referencia.py # libdoc da Mainframe3270 + --help da CLI → src/data/*.json
├─ specs/                         # visão + backlog por épico
├─ adrs/                          # decisões de arquitetura, uma pasta por épico
├─ tools/wc3270/                  # wc3270/ws3270 portátil (não versionado) + HASHES.txt
└─ requirements.txt               # versões fixas
```

Responsabilidades fixas: `host3270.py` só fala protocolo; `app.py` só tem telas e regras; `m3270.py` só formata e repassa; a lógica de execução fica em `SessaoViva.py`. Se um arquivo Python nosso passar de ~200 linhas, reavalie o que entrou sem história.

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

## Fluxo de trabalho

1. Pegue a próxima história **pendente** do épico ativo em `specs/`.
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
