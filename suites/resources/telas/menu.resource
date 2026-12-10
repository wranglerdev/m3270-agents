*** Settings ***
Documentation     Tela MENU PRINCIPAL.
Resource          ../ambiente.resource

*** Keywords ***
Abrir Consulta De Conta
    Write Bare In Position    1    20    13
    Send Enter
    Wait Until String    CONSULTA DE CONTA
