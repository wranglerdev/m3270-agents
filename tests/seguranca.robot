*** Settings ***
Documentation     E3: segredos e proteção da sessão viva.
Resource          resources/cli.resource
Library           resources/Sessao.py
Test Teardown     Parar Sessao Se Ativa

*** Variables ***
${SEGREDO}        Segr3d0-De-Teste

*** Test Cases ***
Steps Nunca Contem O Valor De Um Segredo
    [Tags]    E3-H4
    Iniciar Sessao    env:HML_SENHA=${SEGREDO}
    ${r}=    M3270    kw    Write Bare In Position    \%{HML_SENHA}    11    20
    Deve Passar    ${r}
    ${r}=    M3270    steps
    Should Contain    ${r.stdout}    \%{HML_SENHA}
    Should Not Contain    ${r.stdout}    ${SEGREDO}    Segredo vazou no steps    values=False

Output Da Sessao Nunca Contem O Valor De Um Segredo
    [Tags]    E3-H4
    Iniciar Sessao    env:HML_SENHA=${SEGREDO}
    M3270    kw    Write Bare In Position    \%{HML_SENHA}    11    20
    M3270    screen
    M3270    stop
    ${xml}=    Get File    ${DIR_SESSAO}${/}.m3270${/}resultados${/}output.xml
    Should Not Contain    ${xml}    ${SEGREDO}    Segredo vazou no output.xml    values=False
    Should Contain    ${xml}    \%{HML_SENHA}

Cliente Sem Authkey E Recusado
    [Tags]    E3-H5
    Iniciar Sessao
    Cliente Com Authkey Errada Deve Ser Recusado    ${DIR_SESSAO}
    ${r}=    M3270    screen
    Deve Passar    ${r}

Sessao Ociosa Encerra Sozinha
    [Tags]    E3-H5
    Create Directory    ${DIR_SESSAO}
    ${r}=    M3270    start    --port    ${PORTA_SIM}    --ocioso    3
    Deve Passar    ${r}
    ${r}=    M3270    screen
    Deve Passar    ${r}
    Sleep    8s
    ${r}=    M3270    screen
    Deve Falhar    ${r}
    Should Contain    ${r.stdout}    Nenhuma sessão ativa
