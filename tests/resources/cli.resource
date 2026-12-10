*** Settings ***
Documentation     Keywords para exercitar a CLI m3270 como caixa-preta.
Resource          comum.resource

*** Variables ***
${DIR_SESSAO}     ${TEMPDIR}${/}m3270-testes

*** Keywords ***
M3270
    [Documentation]    Roda `python m3270.py <args>` com a pasta de trabalho isolada dos testes.
    [Arguments]    @{args}    &{opcoes}
    ${r}=    Run Process    ${PYTHON}    ${RAIZ}${/}m3270.py    @{args}
    ...    cwd=${DIR_SESSAO}    stderr=STDOUT    timeout=120s    output_encoding=UTF-8    &{opcoes}
    Log    ${r.stdout}
    RETURN    ${r}

Deve Passar
    [Arguments]    ${r}
    Should Be Equal As Integers    ${r.rc}    0    rc=${r.rc}\n${r.stdout}    values=False

Deve Falhar
    [Arguments]    ${r}
    Should Not Be Equal As Integers    ${r.rc}    0    rc=0\n${r.stdout}    values=False

Iniciar Sessao
    [Arguments]    @{extras}    &{opcoes}
    Create Directory    ${DIR_SESSAO}
    ${r}=    M3270    start    --port    ${PORTA_SIM}    --ocioso    120    @{extras}    &{opcoes}
    Deve Passar    ${r}

Parar Sessao Se Ativa
    M3270    stop

Logar Pela Sessao
    [Documentation]    Login no simulador pela sessão viva, com keywords da Mainframe3270.
    M3270    kw    Write Bare In Position    ${USUARIO_SIM}    10    20
    M3270    kw    Write Bare In Position    ${SENHA_SIM}    11    20
    M3270    kw    Send Enter
    M3270    kw    Wait Field Detected

Ir Para Opcao
    [Arguments]    ${opcao}
    Logar Pela Sessao
    M3270    kw    Write Bare In Position    ${opcao}    20    13
    M3270    kw    Send Enter
    M3270    kw    Wait Field Detected

Caminho Robot
    [Documentation]    Caminho absoluto com barras normais (a barra invertida é escape no Robot).
    [Arguments]    ${relativo}
    ${caminho}=    Evaluate    os.path.abspath(os.path.join(r'''${RAIZ}''', r'''${relativo}''')).replace(os.sep, '/')    modules=os
    RETURN    ${caminho}

Rodar Exemplo Em
    [Documentation]    Roda suites/consulta_conta.robot contra o simulador; devolve o caminho do output.xml.
    [Arguments]    ${pasta}    @{extras}
    Run Process    ${PYTHON}    -m    robot    --outputdir    ${pasta}    --variable    PORTA:${PORTA_SIM}
    ...    @{extras}    ${RAIZ}${/}suites${/}consulta_conta.robot
    ...    env:HML_USUARIO=${USUARIO_SIM}    env:HML_SENHA=${SENHA_SIM}    stderr=STDOUT
    RETURN    ${pasta}${/}output.xml
