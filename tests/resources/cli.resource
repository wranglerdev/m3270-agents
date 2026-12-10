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
