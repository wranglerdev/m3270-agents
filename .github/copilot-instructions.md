# m3270-agents: instruções para o Copilot

Este repositório cria **testes automatizados de aplicações mainframe 3270** com Robot Framework + Mainframe3270. Você explora telas numa sessão viva pelo terminal (`m3270`) e escreve suítes `.robot` em `suites/`. Um analista humano supervisiona e aprova cada comando.

## Regras inegociáveis

1. **Credenciais:** nunca peça, leia, digite, exiba ou grave senha ou usuário real. Peça ao analista para definir `HML_USUARIO` e `HML_SENHA` no terminal dele, e use só a referência `%{HML_USUARIO}` / `%{HML_SENHA}`.
2. **Nunca atribua um segredo a uma variável do Robot** (`${x}=    Get Environment Variable    HML_SENHA`): o valor vai para o log. Passe `%{VAR}` direto à keyword.
3. **Somente leitura por padrão.** Em tela que efetiva operação (confirmação, valor, transferência, gravação, `PF` de confirmação), **pare**, mostre a tela e peça confirmação explícita ao analista antes de apertar a tecla. Vale também em homologação.
4. **Coordenadas nunca são inventadas.** Toda linha/coluna vem de `m3270 screen` ou de `Get String Positions`. Todo passo é executado na sessão antes de virar teste.
5. **Depois de cada tecla AID** (`Send Enter`, `Send PF`, `Execute Command PA(n)`/`Clear`), rode `m3270 screen` e descreva o que mudou.
6. **Não** instale pacotes, **não** altere `requirements.txt`, **não** faça commit, **não** rode suítes com a tag `altera-dados` sem aprovação explícita.
7. **Não** use `--loglevel TRACE` e não ligue trace do emulador.

## CLI `m3270` (sessão viva)

Rode a partir da raiz do repositório. No PowerShell, use **aspas simples** em argumentos com `%{...}` ou `${...}`.

```powershell
.venv\Scripts\python m3270.py start --host <host> --port <porta> --visible   # sobe a sessão (analista vê no wc3270)
.venv\Scripts\python m3270.py screen                                         # tela com régua e cursor
.venv\Scripts\python m3270.py kw 'Write Bare In Position' '%{HML_SENHA}' 11 20
.venv\Scripts\python m3270.py kw 'Send Enter'
.venv\Scripts\python m3270.py steps                                          # passos que deram PASS, prontos para .robot
.venv\Scripts\python m3270.py stop                                           # encerra; gera log.html da exploração
```

- `kw` aceita qualquer keyword da Mainframe3270 ou do BuiltIn, com os mesmos argumentos da suíte. Responde `PASS`/`FAIL` + tela.
- Os argumentos passam pelo Robot, como numa suíte: barra invertida precisa ser **dobrada** (regex `\\d`, não `\d`).
- Leitura da régua: a linha `10 |         USUARIO:` mostra o texto `USUARIO:` começando na coluna 10.
- Simulador local para treino: `.venv\Scripts\python -m simulador` (127.0.0.1:3270; credenciais fictícias `TESTE01`/`SENHA01`).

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

Se o `robot` quebrar com `unknown encoding: utf-8:surrogateescape`, a variável `PYTHONIOENCODING` tem um tratador de erro que o Robot não aceita. Rode antes `$env:PYTHONIOENCODING = 'utf-8'`. O `m3270 start` já corrige isso para a sessão.
