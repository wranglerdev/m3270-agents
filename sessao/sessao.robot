*** Settings ***
Documentation     Sessão exploratória viva (ADR-0006). Iniciada por `m3270 start`; não rode à mão.
Library           Mainframe3270    visible=${VISIVEL}    timeout=${TIMEOUT}
Library           SessaoViva.py
Suite Setup       Conectar
Suite Teardown    Close All Connections

*** Variables ***
${HOST}           127.0.0.1
${PORTA}          3270
${VISIVEL}        False
${TIMEOUT}        30
${PIPE}           ${EMPTY}
${AUTHKEY}        ${EMPTY}
${OCIOSO}         900

*** Test Cases ***
Sessao Exploratoria
    Aguardar Comandos    ${PIPE}    ${AUTHKEY}    ${OCIOSO}

*** Keywords ***
Conectar
    Open Connection    ${HOST}    port=${PORTA}
    Wait Field Detected
