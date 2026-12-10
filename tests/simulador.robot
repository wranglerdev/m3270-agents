*** Settings ***
Documentation     E1: simulador de mainframe, exercitado pela Mainframe3270 + ws3270.
Library           Mainframe3270    visible=${False}    run_on_failure_keyword=None
Resource          resources/comum.resource
Test Teardown     Close All Connections

*** Test Cases ***
Simulador Aceita Conexao Na Porta Configurada
    [Tags]    E1-H1
    Porta Deve Aceitar Conexao    ${HOST_SIM}    ${PORTA_SIM}

Simulador Recusa Conexao De Fora Do Localhost
    [Tags]    E1-H1
    ${ip}=    Ip Local Fora Do Loopback
    Skip If    '${ip}' == ''    Máquina sem interface de rede fora do loopback
    Porta Nao Deve Aceitar Conexao    ${ip}    ${PORTA_SIM}

Mainframe3270 Conecta E Le Tela De Login
    [Tags]    E1-H2
    Conectar Ao Simulador
    Page Should Contain String    SISTEMA DE TESTES - LOGIN
    Page Should Contain String    USUARIO:

Senha Digitada Nao Aparece Na Tela
    [Tags]    E1-H2
    Conectar Ao Simulador
    Write Bare In Position    ${SENHA_SIM}    11    20
    Page Should Not Contain String    ${SENHA_SIM}

Credencial Invalida Exibe Erro Na Linha 24
    [Tags]    E1-H2
    Conectar Ao Simulador
    Fazer Login No Simulador    ${USUARIO_SIM}    ERRADA
    ${msg}=    Read    24    2    78
    Should Contain    ${msg}    USUARIO OU SENHA INVALIDOS

Login Valido Leva Ao Menu
    [Tags]    E1-H3
    Conectar E Logar
    Page Should Contain String    MENU PRINCIPAL

PF3 No Menu Volta Ao Login
    [Tags]    E1-H3
    Conectar E Logar
    Send PF    3
    Page Should Contain String    SISTEMA DE TESTES - LOGIN

Opcao Invalida Exibe Erro
    [Tags]    E1-H3
    Conectar E Logar
    Escolher Opcao Do Menu    9
    ${msg}=    Read    24    2    78
    Should Contain    ${msg}    OPCAO INVALIDA

Conta Inexistente Exibe Mensagem
    [Tags]    E1-H4
    Abrir Consulta
    Consultar Conta No Simulador    0001    0000000
    ${msg}=    Read    24    2    78
    Should Contain    ${msg}    CONTA NAO ENCONTRADA

Conta Valida Exibe Dados Da Conta
    [Tags]    E1-H4
    Abrir Consulta
    Consultar Conta No Simulador    0001    1234567
    Page Should Contain String    MARIA DA SILVA TESTE
    Page Should Contain String    1.234,56

PF3 Na Consulta Volta Ao Menu
    [Tags]    E1-H4
    Abrir Consulta
    Send PF    3
    Page Should Contain String    MENU PRINCIPAL

Efetivar Pede Confirmacao Com PF5
    [Tags]    E4-H1
    Conectar E Logar
    Escolher Opcao Do Menu    2
    Page Should Contain String    TRANSFERENCIA (SIMULADA)
    Write Bare In Position    100,00    8    20
    Send Enter
    ${msg}=    Read    24    2    78
    Should Contain    ${msg}    TECLE PF5 PARA EFETIVAR
    Send PF    5
    ${msg}=    Read    24    2    78
    Should Contain    ${msg}    OPERACAO EFETIVADA

Tela Lenta Bloqueia Teclado Ate Responder
    [Tags]    E4-H1
    Conectar E Logar
    Escolher Opcao Do Menu    3
    ${inicio}=    Get Time    epoch
    Send Enter
    Wait Field Detected
    ${fim}=    Get Time    epoch
    Should Be True    ${fim} - ${inicio} >= 2    A resposta veio em menos de 2 s

Wait Field Detected Sincroniza Com Tela Lenta
    [Tags]    E4-H1
    Conectar E Logar
    Escolher Opcao Do Menu    3
    Send Enter
    Wait Field Detected
    Page Should Contain String    PROCESSAMENTO CONCLUIDO

Campo Numerico Recusa Letra
    [Documentation]    Agência é numérica: o ws3270 trava a digitação de letra, ou o host recusa no Enter.
    [Tags]    E7-H1
    Abrir Consulta
    Consultar Conta No Simulador    00A1    1234567
    ${msg}=    Read    24    2    78
    Should Contain    ${msg}    SOMENTE NUMEROS

Campo Pre Preenchido Aparece Na Tela
    [Tags]    E7-H1
    Conectar E Logar
    Escolher Opcao Do Menu    2
    ${moeda}=    Read    9    20    3
    Should Be Equal    ${moeda}    BRL

Extrato Mostra Primeira Pagina
    [Tags]    E7-H2
    Abrir Extrato
    Page Should Contain String    PAGINA 1/3
    Page Should Contain String    LANCAMENTO 01
    Page Should Contain String    LANCAMENTO 10
    Page Should Not Contain String    LANCAMENTO 11

PF8 Avanca E PF7 Volta Pagina
    [Tags]    E7-H2
    Abrir Extrato
    Send PF    8
    Wait Field Detected
    Page Should Contain String    PAGINA 2/3
    Page Should Contain String    LANCAMENTO 11
    Send PF    7
    Wait Field Detected
    Page Should Contain String    PAGINA 1/3

PF8 Na Ultima Pagina Avisa
    [Tags]    E7-H2
    Abrir Extrato
    Send PF    8
    Send PF    8
    Send PF    8
    Wait Field Detected
    Page Should Contain String    PAGINA 3/3
    ${msg}=    Read    24    2    78
    Should Contain    ${msg}    ULTIMA PAGINA

*** Keywords ***
Conectar Ao Simulador
    Open Connection    ${HOST_SIM}    port=${PORTA_SIM}
    Wait Field Detected

Fazer Login No Simulador
    [Arguments]    ${usuario}    ${senha}
    Write Bare In Position    ${usuario}    10    20
    Write Bare In Position    ${senha}      11    20
    Send Enter

Conectar E Logar
    Conectar Ao Simulador
    Fazer Login No Simulador    ${USUARIO_SIM}    ${SENHA_SIM}

Escolher Opcao Do Menu
    [Arguments]    ${opcao}
    Write Bare In Position    ${opcao}    20    13
    Send Enter

Abrir Consulta
    Conectar E Logar
    Escolher Opcao Do Menu    1
    Page Should Contain String    CONSULTA DE CONTA

Consultar Conta No Simulador
    [Arguments]    ${agencia}    ${conta}
    Write Bare In Position    ${agencia}    8    20
    Write Bare In Position    ${conta}      9    20
    Send Enter

Abrir Extrato
    Conectar E Logar
    Escolher Opcao Do Menu    4
    Page Should Contain String    EXTRATO
