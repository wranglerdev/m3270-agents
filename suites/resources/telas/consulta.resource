*** Settings ***
Documentation     Tela CONSULTA DE CONTA.
Resource          ../ambiente.resource

*** Keywords ***
Consultar Conta
    [Arguments]    ${agencia}    ${conta}
    Write Bare In Position    ${agencia}    8    20
    Write Bare In Position    ${conta}      9    20
    Send Enter
    Wait Field Detected

Mensagem Deve Ser
    [Documentation]    Linha 24 é a linha de mensagens desta aplicação.
    [Arguments]    ${esperado}
    ${mensagem}=    Read    24    2    78
    Should Contain    ${mensagem}    ${esperado}
