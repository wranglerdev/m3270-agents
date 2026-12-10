*** Settings ***
Documentation     E3, E8–E11: segredos e proteção da sessão viva.
Resource          resources/cli.resource
Library           resources/Sessao.py
Library           String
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

Tela Registrada Na Falha Nao Contem A Senha
    [Documentation]    Falha com a senha digitada no campo oculto: a tela registrada não pode trazê-la.
    [Tags]    E11-H1
    Create Directory    ${DIR_SESSAO}
    ${ambiente}=    Caminho Robot    suites/resources/ambiente.resource
    ${suite}=    Catenate    SEPARATOR=\n
    ...    *** Settings ***
    ...    Resource${SPACE * 4}${ambiente}
    ...    Suite Setup${SPACE * 4}Abrir Sessao
    ...    Suite Teardown${SPACE * 4}Fechar Sessao
    ...    Test Teardown${SPACE * 4}Registrar Tela Se Falhou
    ...    *** Test Cases ***
    ...    Falha Com Senha Digitada
    ...    ${SPACE * 4}Write Bare In Position${SPACE * 4}\%{HML_SENHA}${SPACE * 4}11${SPACE * 4}20
    ...    ${SPACE * 4}Should Be Equal${SPACE * 4}A${SPACE * 4}B
    Create File    ${DIR_SESSAO}${/}falha_senha.robot    ${suite}
    ${r}=    Run Process    ${PYTHON}    -m    robot    --outputdir    ${OUTPUT DIR}${/}falha-senha
    ...    --variable    PORTA:${PORTA_SIM}    ${DIR_SESSAO}${/}falha_senha.robot
    ...    env:HML_USUARIO=${USUARIO_SIM}    env:HML_SENHA=${SEGREDO_CURTO}    stderr=STDOUT
    Should Not Be Equal As Integers    ${r.rc}    0    ${r.stdout}
    ${xml}=    Get File    ${OUTPUT DIR}${/}falha-senha${/}output.xml
    Should Contain    ${xml}    SENHA..:
    Should Not Contain    ${xml}    ${SEGREDO_CURTO}    Senha vazou na tela registrada    values=False

Screenshot Nunca Contem Conteudo De Campo Oculto
    [Documentation]    E0-H5 contra o simulador. Prova de falha embutida: o texto do campo visível aparece.
    [Tags]    E0-H5
    Iniciar Sessao    env:HML_SENHA=${SEGREDO_CURTO}
    M3270    fill    c2    \%{HML_SENHA}
    M3270    fill    c1    VISIVEL1
    ${r}=    M3270    kw    Take Screenshot
    Deve Passar    ${r}
    ${arquivo}=    Get Regexp Matches    ${r.stdout}    retorno: (\\S+\\.html)    1
    ${html}=    Get File    ${arquivo}[0]
    Should Contain    ${html}    VISIVEL1
    Should Not Contain    ${html}    ${SEGREDO_CURTO}    Senha vazou no screenshot    values=False
