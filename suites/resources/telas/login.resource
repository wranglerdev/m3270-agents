*** Settings ***
Documentation     Tela LOGIN. Coordenadas 1-based (linha, coluna).
Resource          ../ambiente.resource

*** Keywords ***
Fazer Login
    [Documentation]    Passe os argumentos como %{VAR}; nunca o valor da senha.
    [Arguments]    ${usuario}    ${senha}
    Write Bare In Position    ${usuario}    10    20
    Write Bare In Position    ${senha}      11    20
    Send Enter
    Wait Until String    MENU PRINCIPAL
