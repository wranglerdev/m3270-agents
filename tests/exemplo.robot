*** Settings ***
Documentation     E2: a suíte de exemplo em suites/ roda contra o simulador.
Resource          resources/comum.resource

*** Variables ***
${SUITE_EXEMPLO}    ${RAIZ}/suites/consulta_conta.robot

*** Test Cases ***
Suite De Exemplo Passa Contra O Simulador
    [Tags]    E2-H1
    ${r}=    Rodar Suite De Exemplo
    Should Be Equal As Integers    ${r.rc}    0    ${r.stdout}

Suite De Exemplo Falha Com Esperado Alterado
    [Tags]    E2-H1
    ${r}=    Rodar Suite De Exemplo    --variable    MSG_CONTA_INEXISTENTE:MENSAGEM QUE NAO EXISTE
    Should Not Be Equal As Integers    ${r.rc}    0    ${r.stdout}

Output Da Suite De Exemplo Nao Contem A Senha
    [Tags]    E2-H1    seguranca
    ${r}=    Rodar Suite De Exemplo
    Should Be Equal As Integers    ${r.rc}    0    ${r.stdout}
    ${xml}=    Get File    ${OUTPUT DIR}${/}exemplo${/}output.xml
    Should Not Contain    ${xml}    ${SENHA_SIM}    Senha vazou no output.xml    values=False
    Should Contain        ${xml}    \%{HML_SENHA}

Suite Sem Credenciais Falha Com Mensagem Clara
    [Tags]    E2-H1    E2-H2
    ${r}=    Run Process    ${PYTHON}    -m    robot    --outputdir    ${OUTPUT DIR}${/}exemplo-sem-cred
    ...    --variable    PORTA:${PORTA_SIM}    ${SUITE_EXEMPLO}
    ...    env:HML_USUARIO=${EMPTY}    env:HML_SENHA=${EMPTY}    stderr=STDOUT
    Should Not Be Equal As Integers    ${r.rc}    0
    Should Contain    ${r.stdout}    Defina HML_USUARIO e HML_SENHA

Falha Da Suite De Exemplo Registra A Tela No Output
    [Tags]    E11-H1
    ${r}=    Rodar Suite De Exemplo    --variable    MSG_CONTA_INEXISTENTE:MENSAGEM QUE NAO EXISTE
    Should Not Be Equal As Integers    ${r.rc}    0    ${r.stdout}
    ${xml}=    Get File    ${OUTPUT DIR}${/}exemplo${/}output.xml
    Should Contain    ${xml}    AGENCIA:${SPACE * 2}0001

*** Keywords ***
Rodar Suite De Exemplo
    [Arguments]    @{extras}
    ${r}=    Run Process    ${PYTHON}    -m    robot    --outputdir    ${OUTPUT DIR}${/}exemplo
    ...    --variable    PORTA:${PORTA_SIM}    @{extras}    ${SUITE_EXEMPLO}
    ...    env:HML_USUARIO=${USUARIO_SIM}    env:HML_SENHA=${SENHA_SIM}    stderr=STDOUT
    RETURN    ${r}
