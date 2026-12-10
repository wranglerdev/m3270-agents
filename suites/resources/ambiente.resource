*** Settings ***
Documentation     Conexão e credenciais. Host e porta por variável; o padrão é o simulador local.
...               Homologação: --variable HOST:L:hml.exemplo --variable PORTA:992
Library           Mainframe3270    visible=${VISIVEL}

*** Variables ***
${HOST}           127.0.0.1
${PORTA}          3270
${VISIVEL}        ${False}

*** Keywords ***
Abrir Sessao
    [Documentation]    Exige HML_USUARIO e HML_SENHA definidas pelo analista no terminal.
    Credenciais Devem Estar Definidas
    Open Connection    ${HOST}    port=${PORTA}
    Wait Field Detected

Fechar Sessao
    Close All Connections

Credenciais Devem Estar Definidas
    [Documentation]    Verifica sem ler o valor para uma variável do Robot (ela iria para o log).
    ${definidas}=    Evaluate    all(os.environ.get(n) for n in ('HML_USUARIO', 'HML_SENHA'))    modules=os
    Should Be True    ${definidas}    Defina HML_USUARIO e HML_SENHA no terminal antes de rodar
