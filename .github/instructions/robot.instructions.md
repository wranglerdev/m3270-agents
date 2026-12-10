---
applyTo: '**/*.robot,**/*.resource'
---
# Convenções das suítes Robot (Mainframe3270)

Modelo: `suites/consulta_conta.robot` e `suites/resources/`.

## Estrutura
- `suites/<cenario>.robot`: só keywords de negócio em português (`Fazer Login`, `Consultar Conta`). **Nenhuma coordenada** no arquivo da suíte.
- `suites/resources/telas/<tela>.resource`: uma por tela, com as coordenadas e as keywords daquela tela. Importa `../ambiente.resource` (que importa a Mainframe3270 **uma vez**). Nunca importe `Mainframe3270` direto num `.resource` de tela.
- `suites/resources/ambiente.resource`: conexão (`Abrir Sessao`/`Fechar Sessao`), host e porta por variável.
- `Suite Setup    Abrir Sessao`, `Suite Teardown    Fechar Sessao` e `Test Teardown    Registrar Tela Se Falhou` (loga a tela em texto na falha; o `m3270 resultado` mostra).

## Caso de teste
- `[Documentation]` com o objetivo e o resultado esperado ("Dado..., ao..., então...").
- `[Tags]` obrigatórias: o domínio (ex.: `consulta`) + `somente-leitura` **ou** `altera-dados`.
- O valor esperado fica numa variável na seção `*** Variables ***` (ex.: `${MSG_CONTA_INEXISTENTE}`), para a prova de falha via `--variable`.

## Mainframe3270
- Coordenadas 1-based: `Write Bare In Position    <texto>    <linha>    <coluna>`, `Read    <linha>    <coluna>    <tamanho>`.
- Depois de cada AID (`Send Enter`, `Send PF`): `Wait Field Detected` ou `Wait Until String    <texto da próxima tela>`.
- Para validar mensagem: `Read` da linha de mensagens + `Should Contain`. Para validar tela: `Page Should Contain String`.

## Segredos
- Credenciais só como `%{HML_USUARIO}` / `%{HML_SENHA}`, passadas **direto** às keywords.
- Proibido: `${senha}=    Get Environment Variable    HML_SENHA` (o log grava o valor), asserção que compare o próprio segredo, `--loglevel TRACE`.
