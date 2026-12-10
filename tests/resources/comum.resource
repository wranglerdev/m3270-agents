*** Settings ***
Documentation     Variáveis e keywords compartilhadas pela suíte do projeto.
Library           Process
Library           OperatingSystem
Library           Rede.py

*** Variables ***
${RAIZ}           ${CURDIR}/../..
${HOST_SIM}       127.0.0.1
${PORTA_SIM}      3271
${USUARIO_SIM}    TESTE01
${SENHA_SIM}      SENHA01

*** Keywords ***
Subir Simulador
    ${python}=    Evaluate    sys.executable    modules=sys
    Set Global Variable    ${PYTHON}    ${python}
    Set Environment Variable    PATH    ${RAIZ}${/}tools${/}wc3270;%{PATH}
    Start Process    ${python}    -m    simulador    --port    ${PORTA_SIM}
    ...    cwd=${RAIZ}    alias=simulador    stdout=${OUTPUT DIR}${/}simulador.log    stderr=STDOUT
    Wait Until Keyword Succeeds    10s    0.2s    Porta Deve Aceitar Conexao    ${HOST_SIM}    ${PORTA_SIM}

Derrubar Simulador
    Terminate All Processes    kill=True
