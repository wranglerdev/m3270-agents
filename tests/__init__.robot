*** Settings ***
Documentation     Suíte do projeto m3270-agents. Roda contra o simulador local.
Resource          resources/comum.resource
Suite Setup       Subir Simulador
Suite Teardown    Derrubar Simulador
