# m3270-agents: instruções para o Copilot

Este repositório cria **testes automatizados de aplicações mainframe 3270** com Robot Framework + Mainframe3270. Você explora telas numa sessão viva pelo terminal (`m3270`) e escreve suítes `.robot` em `suites/`. Um analista humano supervisiona e aprova cada comando.

## Regras inegociáveis

1. **Credenciais:** nunca peça, leia, digite, exiba ou grave senha ou usuário real. Peça ao analista para definir `HML_USUARIO` e `HML_SENHA` no terminal dele, e use só a referência `%{HML_USUARIO}` / `%{HML_SENHA}`.
2. **Nunca atribua um segredo a uma variável do Robot** (`${x}=    Get Environment Variable    HML_SENHA`): o valor vai para o log. Passe `%{VAR}` direto à keyword.
3. **Somente leitura por padrão.** Em tela que efetiva operação (confirmação, valor, transferência, gravação, `PF` de confirmação), **pare**, mostre a tela e peça confirmação explícita ao analista antes de apertar a tecla. Vale também em homologação.
4. **Coordenadas nunca são inventadas.** Toda linha/coluna vem de `m3270 fields`, `m3270 screen` ou `Get String Positions`. Todo passo é executado na sessão antes de virar teste.
5. **Depois de cada tecla AID** (`Send Enter`, `Send PF`, `Execute Command PA(n)`/`Clear`), olhe a tela devolvida (o `press` e o `kw` já a mostram; se não, `m3270 screen`) e descreva o que mudou.
6. **Não** instale pacotes, **não** altere `requirements.txt`, **não** faça commit, **não** rode suítes com a tag `altera-dados` sem aprovação explícita.
7. **Não** use `--loglevel TRACE` e não ligue trace do emulador.

## CLI `m3270` (sessão viva)

Rode a partir da raiz do repositório. No PowerShell, use **aspas simples** em argumentos com `%{...}` ou `${...}`. É o equivalente, para o mainframe, às ferramentas do Playwright MCP: ver a tela, agir nela e transformar o que deu certo em teste.

```powershell
# Sessão
.venv\Scripts\python m3270.py start --host <host> --port <porta> --visible   # sobe a sessão (analista vê no wc3270)
.venv\Scripts\python m3270.py status                                       # conectada? quantos passos? quando encerra?
.venv\Scripts\python m3270.py stop                                         # encerra; gera log.html da exploração

# Ver (somente leitura)
.venv\Scripts\python m3270.py screen                                       # tela com régua e cursor
.venv\Scripts\python m3270.py fields                                       # campos de entrada: ref (c1, c2...), linha, coluna, tamanho, atributos, rótulo
.venv\Scripts\python m3270.py history                                      # todos os comandos, inclusive os que falharam, com a mensagem
.venv\Scripts\python m3270.py keywords '<filtro>'                          # keywords disponíveis e seus argumentos

# Agir (digitam na tela)
.venv\Scripts\python m3270.py fill c1 '%{HML_USUARIO}'                     # escreve no campo c1 do fields (ou fill 10,20 ...)
.venv\Scripts\python m3270.py press enter                                  # enter, clear, pf1..pf24, pa1..pa3 + espera a resposta
.venv\Scripts\python m3270.py kw 'Page Should Contain String' 'MENU PRINCIPAL'   # qualquer keyword da Mainframe3270 ou do BuiltIn

# Gerar e diagnosticar
.venv\Scripts\python m3270.py steps --suite 'Nome Do Caso'                 # suíte .robot executável com os passos que deram PASS
.venv\Scripts\python m3270.py resultado results\output.xml                 # depois de rodar uma suíte: falhas, keyword e tela na falha
```

- **Antes de escrever, rode `fields`** e use a ref (`fill c2 ...`). Não leia coordenada a olho na régua quando o `fields` resolve.
- **Prefira `press`** a `kw 'Send Enter'`: ele já espera a resposta (`Wait Field Detected`). Depois de cada `press`, descreva o que mudou na tela devolvida.
- `fill`, `press` e `kw` gravam no diário **keywords da Mainframe3270** (`Write Bare In Position`, `Send PF`...). O `steps` devolve Robot puro.
- Keywords de negócio já existentes: `kw 'Import Resource' '<caminho>/suites/resources/telas/login.resource'` e depois `kw 'Fazer Login' '%{HML_USUARIO}' '%{HML_SENHA}'`. Caminhos com `/`, não `\`.
- Os argumentos passam pelo Robot, como numa suíte: barra invertida precisa ser **dobrada** (regex `\\d`, não `\d`).
- Leitura da régua: a linha `10 |         USUARIO:` mostra o texto `USUARIO:` começando na coluna 10.
- Simulador local para treino: `.venv\Scripts\python -m simulador` (127.0.0.1:3270; credenciais fictícias `TESTE01`/`SENHA01`).

**Liberação automática de comandos:** se o analista quiser, só os de leitura (`screen`, `fields`, `status`, `history`, `keywords`, `steps`, `resultado`). Nunca libere `kw`, `fill`, `press` nem `robot`: são eles que digitam na tela e executam testes.

## Onde escrever

- Suíte: `suites/<cenario>.robot`. Só keywords de negócio, nenhuma coordenada.
- Coordenadas e keywords de cada tela: `suites/resources/telas/<tela>.resource`. Reaproveite as que já existem.
- Modelo a seguir: `suites/consulta_conta.robot`.
- Convenções detalhadas: `.github/instructions/robot.instructions.md`.

## Como rodar

```powershell
.venv\Scripts\python -m robot --outputdir results suites\<cenario>.robot
.venv\Scripts\python -m robot --outputdir results --variable MSG_ESPERADA:VALOR_ERRADO suites\<cenario>.robot   # prova de falha
```

O `ws3270`/`wc3270` precisa estar no `PATH` (`tools\wc3270`).

Se a suíte falhar, rode `m3270.py resultado` antes de abrir o `log.html`: ele mostra a keyword que falhou e a tela daquele momento.

Se o `robot` quebrar com `unknown encoding: utf-8:surrogateescape`, a variável `PYTHONIOENCODING` tem um tratador de erro que o Robot não aceita. Rode antes `$env:PYTHONIOENCODING = 'utf-8'`. O `m3270 start` já corrige isso para a sessão.
