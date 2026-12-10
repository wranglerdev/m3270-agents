*** Settings ***
Documentation     Consulta de conta inexistente exibe mensagem de erro.
...               Suíte de referência: modelo do que o agente deve produzir (E2).
Resource          resources/ambiente.resource
Resource          resources/telas/login.resource
Resource          resources/telas/menu.resource
Resource          resources/telas/consulta.resource
Suite Setup       Abrir Sessao
Suite Teardown    Fechar Sessao
Test Teardown     Registrar Tela Se Falhou

*** Variables ***
${MSG_CONTA_INEXISTENTE}    CONTA NAO ENCONTRADA

*** Test Cases ***
Consulta De Conta Inexistente Exibe Mensagem
    [Documentation]    Dado um usuário logado, ao consultar a conta 0000000 da agência 0001,
    ...                a linha de mensagens exibe "${MSG_CONTA_INEXISTENTE}".
    [Tags]    consulta    somente-leitura
    Fazer Login    %{HML_USUARIO}    %{HML_SENHA}
    Abrir Consulta De Conta
    Consultar Conta    agencia=0001    conta=0000000
    Mensagem Deve Ser    ${MSG_CONTA_INEXISTENTE}
