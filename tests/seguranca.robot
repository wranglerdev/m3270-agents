*** Settings ***
Documentation     E3, E8–E11: segredos e proteção da sessão viva.
Resource          resources/cli.resource
Library           resources/Sessao.py
Test Teardown     Parar Sessao Se Ativa

*** Variables ***
${SEGREDO}        Segr3d0-De-Teste
${SEGREDO_CURTO}    Sgr3d0x9    # cabe nas 8 posições do campo de senha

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

Fields Nunca Mostra Conteudo De Campo Oculto
    [Documentation]    O ReadBuffer devolve o que foi digitado no campo oculto: o filtro é a única barreira (ADR-0012).
    [Tags]    E8-H1
    Iniciar Sessao    env:HML_SENHA=${SEGREDO}
    M3270    kw    Write Bare In Position    \%{HML_SENHA}    11    20
    ${r}=    M3270    fields
    Deve Passar    ${r}
    Should Contain    ${r.stdout}    (oculto)
    Should Not Contain    ${r.stdout}    ${SEGREDO}    Segredo vazou no fields    values=False

History Nunca Contem O Valor De Um Segredo
    [Documentation]    Inclusive na mensagem de falha de uma asserção que (indevidamente) usa o segredo.
    [Tags]    E8-H3
    Iniciar Sessao    env:HML_SENHA=${SEGREDO}
    M3270    kw    Write Bare In Position    \%{HML_SENHA}    11    20
    ${kw}=    M3270    kw    Page Should Contain String    \%{HML_SENHA}
    Should Not Contain    ${kw.stdout}    ${SEGREDO}    Segredo vazou na saída do kw    values=False
    ${r}=    M3270    history
    Should Contain    ${r.stdout}    \%{HML_SENHA}
    Should Not Contain    ${r.stdout}    ${SEGREDO}    Segredo vazou no history    values=False

Fill Com Segredo Nao Vaza Valor
    [Tags]    E9-H1
    Iniciar Sessao    env:HML_SENHA=${SEGREDO_CURTO}
    ${r}=    M3270    fill    c2    \%{HML_SENHA}
    Deve Passar    ${r}
    ${r}=    M3270    steps
    Should Contain    ${r.stdout}    \%{HML_SENHA}
    Should Not Contain    ${r.stdout}    ${SEGREDO_CURTO}    Segredo vazou no steps    values=False
    ${r}=    M3270    history
    Should Not Contain    ${r.stdout}    ${SEGREDO_CURTO}    Segredo vazou no history    values=False
    M3270    stop
    ${xml}=    Get File    ${DIR_SESSAO}${/}.m3270${/}resultados${/}output.xml
    Should Not Contain    ${xml}    ${SEGREDO_CURTO}    Segredo vazou no output.xml    values=False

Steps Suite Usa Referencia De Segredo E Nunca O Valor
    [Tags]    E10-H1
    Iniciar Sessao    env:HML_SENHA=${SEGREDO_CURTO}
    M3270    fill    c2    \%{HML_SENHA}
    ${r}=    M3270    steps    --suite    Com Segredo
    Deve Passar    ${r}
    Should Contain    ${r.stdout}    \%{HML_SENHA}
    Should Not Contain    ${r.stdout}    ${SEGREDO_CURTO}    Segredo vazou no steps --suite    values=False
