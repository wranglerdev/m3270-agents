*** Settings ***
Documentation     E3, E8–E11: CLI m3270 + sessão Robot viva.
Resource          resources/cli.resource
Library           String
Test Teardown     Parar Sessao Se Ativa

*** Test Cases ***
Start Conecta Ao Simulador E Retorna
    [Tags]    E3-H1
    Create Directory    ${DIR_SESSAO}
    ${r}=    M3270    start    --port    ${PORTA_SIM}
    Deve Passar    ${r}
    Should Contain    ${r.stdout}    Sessão iniciada

Start Com Sessao Ja Ativa Falha Com Mensagem Clara
    [Tags]    E3-H1
    Iniciar Sessao
    ${r}=    M3270    start    --port    ${PORTA_SIM}
    Deve Falhar    ${r}
    Should Contain    ${r.stdout}    já existe uma sessão ativa

Start Com Host Inacessivel Falha Dentro Do Timeout
    [Tags]    E3-H1
    Create Directory    ${DIR_SESSAO}
    ${r}=    M3270    start    --port    1    --timeout    5
    Deve Falhar    ${r}
    Should Contain    ${r.stdout}    Não foi possível iniciar a sessão

Start Funciona Com PYTHONIOENCODING Com Tratador De Erro
    [Documentation]    O Robot 7.5 quebra com PYTHONIOENCODING=utf-8:surrogateescape (achado no ensaio do E4).
    [Tags]    E3-H1
    Create Directory    ${DIR_SESSAO}
    ${r}=    M3270    start    --port    ${PORTA_SIM}    env:PYTHONIOENCODING=utf-8:surrogateescape
    Deve Passar    ${r}

Start Repassa Argumentos Ao Emulador
    [Tags]    E3-H6
    Create Directory    ${DIR_SESSAO}
    ${r}=    M3270    start    --port    ${PORTA_SIM}    --emulador    -codepage cp037
    Deve Passar    ${r}

Start Com Argumento De Emulador Invalido Falha
    [Tags]    E3-H6
    Create Directory    ${DIR_SESSAO}
    ${r}=    M3270    start    --port    ${PORTA_SIM}    --timeout    5    --emulador    -opcao-que-nao-existe x
    Deve Falhar    ${r}
    Should Contain    ${r.stdout}    Não foi possível iniciar a sessão

Stop Encerra A Sessao E Gera Log
    [Tags]    E3-H1
    Iniciar Sessao
    ${r}=    M3270    stop
    Deve Passar    ${r}
    Should Contain    ${r.stdout}    log.html
    File Should Exist    ${DIR_SESSAO}${/}.m3270${/}resultados${/}log.html
    ${r}=    M3270    screen
    Deve Falhar    ${r}

Comando Sem Sessao Ativa Orienta A Rodar Start
    [Tags]    E3-H1
    Create Directory    ${DIR_SESSAO}
    ${r}=    M3270    screen
    Deve Falhar    ${r}
    Should Contain    ${r.stdout}    m3270 start

Screen Mostra A Tela De Login Com Regua
    [Tags]    E3-H2
    Iniciar Sessao
    ${r}=    M3270    screen
    Deve Passar    ${r}
    Should Contain    ${r.stdout}    ${SPACE * 3}|12345678901234567890
    Should Contain    ${r.stdout}    10 |${SPACE * 9}USUARIO:
    Should Contain    ${r.stdout}    SISTEMA DE TESTES - LOGIN

Screen Informa A Posicao Do Cursor
    [Tags]    E3-H2
    Iniciar Sessao
    ${r}=    M3270    screen
    Should Contain    ${r.stdout}    Cursor: linha 10, coluna 20

Kw Executa Keyword E Retorna PASS Com A Tela
    [Tags]    E3-H3
    Iniciar Sessao
    ${r}=    M3270    kw    Write Bare In Position    TESTE01    10    20
    Deve Passar    ${r}
    Should Start With    ${r.stdout}    PASS
    Should Contain    ${r.stdout}    10 |${SPACE * 9}USUARIO:  TESTE01

Kw Com Keyword Que Falha Retorna FAIL E Mantem Sessao
    [Tags]    E3-H3
    Iniciar Sessao
    ${r}=    M3270    kw    Page Should Contain String    TEXTO QUE NAO EXISTE
    Deve Falhar    ${r}
    Should Start With    ${r.stdout}    FAIL
    ${r}=    M3270    screen
    Deve Passar    ${r}

Kw Com Keyword Inexistente Retorna FAIL
    [Tags]    E3-H3
    Iniciar Sessao
    ${r}=    M3270    kw    Keyword Que Nao Existe
    Deve Falhar    ${r}
    Should Contain    ${r.stdout}    No keyword with name

Kw Converte Argumentos Numericos Como O Robot
    [Tags]    E3-H3
    Iniciar Sessao
    ${r}=    M3270    kw    Move Cursor To    11    20
    Deve Passar    ${r}
    Should Contain    ${r.stdout}    Cursor: linha 11, coluna 20

Steps Lista Somente Passos Bem Sucedidos
    [Tags]    E3-H4
    Iniciar Sessao
    M3270    kw    Write Bare In Position    TESTE01    10    20
    M3270    kw    Page Should Contain String    TEXTO QUE NAO EXISTE
    ${r}=    M3270    steps
    Deve Passar    ${r}
    Should Contain    ${r.stdout}    ${SPACE * 4}Write Bare In Position${SPACE * 4}TESTE01${SPACE * 4}10${SPACE * 4}20
    Should Not Contain    ${r.stdout}    TEXTO QUE NAO EXISTE

Steps Gera Linhas Robot Validas
    [Tags]    E3-H4
    Iniciar Sessao
    M3270    kw    Write Bare In Position    ${USUARIO_SIM}    10    20
    M3270    kw    Write Bare In Position    ${SENHA_SIM}    11    20
    M3270    kw    Send Enter
    M3270    kw    Page Should Contain String    MENU PRINCIPAL
    ${r}=    M3270    steps
    Deve Passar    ${r}
    Linhas Do Steps Devem Rodar Como Suite    ${r.stdout}

Fields Lista Os Campos Do Login Com Posicao E Rotulo
    [Tags]    E8-H1
    Iniciar Sessao
    M3270    kw    Write Bare In Position    TESTE01    10    20
    ${r}=    M3270    fields
    Deve Passar    ${r}
    Should Match Regexp    ${r.stdout}    (?m)^c1 +10 +20 +8 .*USUARIO: +TESTE01 *$
    Should Match Regexp    ${r.stdout}    (?m)^c2 +11 +20 +8 +oculto +SENHA\\.\\.: +\\(oculto\\) *$

Fields Mostra Atributo Numerico
    [Tags]    E8-H1
    Iniciar Sessao
    Ir Para Opcao    1
    ${r}=    M3270    fields
    Deve Passar    ${r}
    Should Match Regexp    ${r.stdout}    (?m)^c1 +8 +20 +4 +numerico +AGENCIA:
    Should Match Regexp    ${r.stdout}    (?m)^c2 +9 +20 +7 +numerico +CONTA\\.\\.:

Fields Sem Sessao Orienta A Rodar Start
    [Tags]    E8-H1
    Create Directory    ${DIR_SESSAO}
    ${r}=    M3270    fields
    Deve Falhar    ${r}
    Should Contain    ${r.stdout}    m3270 start

Status Mostra Host Porta E Passos
    [Tags]    E8-H2
    Iniciar Sessao
    M3270    kw    Write Bare In Position    TESTE01    10    20
    ${r}=    M3270    status
    Deve Passar    ${r}
    Should Contain    ${r.stdout}    Host: 127.0.0.1:${PORTA_SIM}
    Should Contain    ${r.stdout}    Conectado: sim
    Should Contain    ${r.stdout}    Passos no diário: 1

Status Mostra Tempo Ate Encerrar Por Ociosidade
    [Tags]    E8-H2
    Iniciar Sessao
    ${r}=    M3270    status
    Should Match Regexp    ${r.stdout}    Encerra sozinha em \\d+ s sem comandos \\(limite: 120 s\\)

Status Sem Sessao Informa E Retorna Codigo De Erro
    [Tags]    E8-H2
    Create Directory    ${DIR_SESSAO}
    ${r}=    M3270    status
    Deve Falhar    ${r}
    Should Contain    ${r.stdout}    Nenhuma sessão ativa

History Inclui Passos Que Falharam Com Mensagem
    [Tags]    E8-H3
    Iniciar Sessao
    M3270    kw    Write Bare In Position    TESTE01    10    20
    M3270    kw    Page Should Contain String    TEXTO QUE NAO EXISTE
    ${r}=    M3270    history
    Deve Passar    ${r}
    Should Match Regexp    ${r.stdout}    (?m)^ *1 +PASS +kw Write Bare In Position +TESTE01 +10 +20$
    Should Match Regexp    ${r.stdout}    (?m)^ *2 +FAIL +kw Page Should Contain String +TEXTO QUE NAO EXISTE$
    Should Contain    ${r.stdout}    was not found

History Limita Aos Ultimos N
    [Tags]    E8-H3
    Iniciar Sessao
    M3270    kw    Move Cursor To    11    20
    M3270    kw    Move Cursor To    10    20
    ${r}=    M3270    history    -n    1
    Deve Passar    ${r}
    Should Contain    ${r.stdout}    Move Cursor To${SPACE * 4}10${SPACE * 4}20
    Should Not Contain    ${r.stdout}    Move Cursor To${SPACE * 4}11

Keywords Lista As Da Mainframe3270 Com Argumentos
    [Tags]    E8-H4
    [Documentation]    Saída grande vai para arquivo: o Run Process trava se ela encher o pipe.
    Iniciar Sessao
    ${r}=    M3270    keywords    stdout=${DIR_SESSAO}${/}keywords.txt
    Deve Passar    ${r}
    Should Match Regexp    ${r.stdout}    (?m)^Write Bare In Position +txt.*ypos.*xpos.*Mainframe3270
    Should Contain    ${r.stdout}    Should Be Equal

Keywords Filtra Por Texto
    [Tags]    E8-H4
    Iniciar Sessao
    ${r}=    M3270    keywords    bare in
    Deve Passar    ${r}
    Should Contain    ${r.stdout}    Write Bare In Position
    Should Not Contain    ${r.stdout}    Send Enter

Keywords Inclui Resource Importado Na Sessao
    [Tags]    E8-H4
    Iniciar Sessao
    ${login}=    Caminho Robot    suites/resources/telas/login.resource
    ${r}=    M3270    kw    Import Resource    ${login}
    Deve Passar    ${r}
    ${r}=    M3270    keywords    login
    Should Match Regexp    ${r.stdout}    (?m)^Fazer Login +usuario.*senha.*login

Fill Por Ref Escreve No Campo E Grava Write Bare In Position
    [Tags]    E9-H1
    Iniciar Sessao
    ${r}=    M3270    fill    c1    TESTE01
    Deve Passar    ${r}
    Should Contain    ${r.stdout}    10 |${SPACE * 9}USUARIO:  TESTE01
    ${r}=    M3270    steps
    Should Contain    ${r.stdout}    ${SPACE * 4}Write Bare In Position${SPACE * 4}TESTE01${SPACE * 4}10${SPACE * 4}20

Fill Por Linha E Coluna Escreve No Campo
    [Tags]    E9-H1
    Iniciar Sessao
    ${r}=    M3270    fill    10,20    TESTE01
    Deve Passar    ${r}
    Should Contain    ${r.stdout}    10 |${SPACE * 9}USUARIO:  TESTE01

Fill Em Ref Inexistente Falha Sem Executar
    [Tags]    E9-H1
    Iniciar Sessao
    ${r}=    M3270    fill    c9    X
    Deve Falhar    ${r}
    Should Contain    ${r.stdout}    c9
    ${r}=    M3270    steps
    Should Be Empty    ${r.stdout}

Fill Em Posicao Protegida Falha Sem Executar
    [Tags]    E9-H1
    Iniciar Sessao
    ${r}=    M3270    fill    10,10    X
    Deve Falhar    ${r}
    Should Contain    ${r.stdout}    fora de campo de entrada
    ${r}=    M3270    steps
    Should Be Empty    ${r.stdout}

Fill Com Valor Maior Que O Campo Falha Sem Executar
    [Tags]    E9-H1
    Iniciar Sessao
    ${r}=    M3270    fill    c1    ABCDEFGHIJ
    Deve Falhar    ${r}
    Should Contain    ${r.stdout}    maior que o campo
    ${r}=    M3270    steps
    Should Be Empty    ${r.stdout}

Fill Com Variavel Nao Definida Falha E Mantem Sessao
    [Tags]    E9-H1
    Iniciar Sessao
    ${r}=    M3270    fill    c2    \%{VARIAVEL_QUE_NAO_EXISTE}
    Deve Falhar    ${r}
    Should Contain    ${r.stdout}    VARIAVEL_QUE_NAO_EXISTE
    ${r}=    M3270    screen
    Deve Passar    ${r}

Press Enter Envia E Sincroniza Com Tela Lenta
    [Tags]    E9-H2
    Iniciar Sessao
    Ir Para Opcao    3
    ${r}=    M3270    press    enter
    Deve Passar    ${r}
    Should Contain    ${r.stdout}    PROCESSAMENTO CONCLUIDO

Press PF8 Grava Send PF E Wait Field Detected
    [Tags]    E9-H2
    Iniciar Sessao
    Ir Para Opcao    4
    ${r}=    M3270    press    pf8
    Deve Passar    ${r}
    Should Contain    ${r.stdout}    PAGINA 2/3
    ${r}=    M3270    steps
    Should Contain    ${r.stdout}    ${SPACE * 4}Send PF${SPACE * 4}8\n${SPACE * 4}Wait Field Detected

Press Com Tecla Desconhecida Falha Listando As Validas
    [Tags]    E9-H2
    Iniciar Sessao
    ${r}=    M3270    press    pf99
    Deve Falhar    ${r}
    Should Contain    ${r.stdout}    enter, clear, pf1
    ${r}=    M3270    steps
    Should Be Empty    ${r.stdout}

Steps De Fill E Press Rodam Como Suite
    [Tags]    E9-H2
    Iniciar Sessao
    M3270    fill    c1    ${USUARIO_SIM}
    M3270    fill    c2    ${SENHA_SIM}
    M3270    press    enter
    M3270    kw    Page Should Contain String    MENU PRINCIPAL
    ${r}=    M3270    steps
    Linhas Do Steps Devem Rodar Como Suite    ${r.stdout}

Kw Executa Keyword De Resource Importado
    [Tags]    E9-H3
    Iniciar Sessao
    ${login}=    Caminho Robot    suites/resources/telas/login.resource
    ${r}=    M3270    kw    Import Resource    ${login}
    Deve Passar    ${r}
    ${r}=    M3270    kw    Fazer Login    ${USUARIO_SIM}    ${SENHA_SIM}
    Deve Passar    ${r}
    Should Contain    ${r.stdout}    MENU PRINCIPAL

Steps Inclui Keyword De Negocio Como Foi Chamada
    [Tags]    E9-H3
    Iniciar Sessao
    ${login}=    Caminho Robot    suites/resources/telas/login.resource
    M3270    kw    Import Resource    ${login}
    M3270    kw    Fazer Login    ${USUARIO_SIM}    ${SENHA_SIM}
    ${r}=    M3270    steps
    Should Contain    ${r.stdout}    ${SPACE * 4}Import Resource${SPACE * 4}${login}
    Should Contain    ${r.stdout}    ${SPACE * 4}Fazer Login${SPACE * 4}${USUARIO_SIM}${SPACE * 4}${SENHA_SIM}

Steps Suite Gera Arquivo Que Passa Contra O Simulador
    [Tags]    E10-H1
    Iniciar Sessao
    Explorar Login Pela Sessao
    ${r}=    M3270    steps    --suite    Login Leva Ao Menu
    Deve Passar    ${r}
    Should Contain    ${r.stdout}    [Tags]${SPACE * 4}somente-leitura
    ${g}=    Rodar Suite Gerada    ${r.stdout}
    Should Be Equal As Integers    ${g.rc}    0    ${g.stdout}

Steps Suite Gera Arquivo Que Falha Com Esperado Alterado
    [Tags]    E10-H1
    Iniciar Sessao
    Explorar Login Pela Sessao
    ${r}=    M3270    steps    --suite    Login Leva Ao Menu
    ${alterada}=    Replace String    ${r.stdout}    MENU PRINCIPAL    TEXTO QUE NAO EXISTE
    ${g}=    Rodar Suite Gerada    ${alterada}
    Should Not Be Equal As Integers    ${g.rc}    0    ${g.stdout}

Steps Suite Marca Altera Dados Quando Houve Efetivacao
    [Tags]    E10-H1
    Iniciar Sessao
    Ir Para Opcao    2
    M3270    fill    c1    1,00
    M3270    press    enter
    M3270    press    pf5
    ${r}=    M3270    steps    --suite    Transferencia Simulada
    Deve Passar    ${r}
    Should Contain    ${r.stdout}    [Tags]${SPACE * 4}altera-dados
    Should Not Contain    ${r.stdout}    somente-leitura

Steps Numerado Mostra Indice De Cada Passo
    [Tags]    E10-H2
    Iniciar Sessao
    M3270    kw    Move Cursor To    11    20
    M3270    kw    Move Cursor To    10    20
    ${r}=    M3270    steps    -n
    Deve Passar    ${r}
    Should Match Regexp    ${r.stdout}    (?m)^ {4}Move Cursor To {4}11 {4}20 {4}# 1$
    Should Match Regexp    ${r.stdout}    (?m)^ {4}Move Cursor To {4}10 {4}20 {4}# 2$

Steps Desde N Omite Passos Anteriores
    [Tags]    E10-H2
    Iniciar Sessao
    M3270    kw    Move Cursor To    11    20
    M3270    kw    Move Cursor To    10    20
    ${r}=    M3270    steps    --desde    2
    Deve Passar    ${r}
    Should Contain    ${r.stdout}    Move Cursor To${SPACE * 4}10${SPACE * 4}20
    Should Not Contain    ${r.stdout}    Move Cursor To${SPACE * 4}11

Steps Desde Fora Do Intervalo Falha Com Mensagem Clara
    [Tags]    E10-H2
    Iniciar Sessao
    M3270    kw    Move Cursor To    11    20
    ${r}=    M3270    steps    --desde    9
    Deve Falhar    ${r}
    Should Contain    ${r.stdout}    fora do intervalo

Resultado Resume Suite Que Passou
    [Tags]    E11-H2
    Create Directory    ${DIR_SESSAO}
    ${xml}=    Rodar Exemplo Em    ${OUTPUT DIR}${/}resultado-ok
    ${r}=    M3270    resultado    ${xml}
    Deve Passar    ${r}
    Should Contain    ${r.stdout}    1 teste: 1 PASS, 0 FAIL, 0 SKIP

Resultado Mostra Falha Com Keyword E Tela
    [Tags]    E11-H2
    Create Directory    ${DIR_SESSAO}
    ${xml}=    Rodar Exemplo Em    ${OUTPUT DIR}${/}resultado-falha
    ...    --variable    MSG_CONTA_INEXISTENTE:MENSAGEM QUE NAO EXISTE
    ${r}=    M3270    resultado    ${xml}
    Deve Falhar    ${r}
    Should Contain    ${r.stdout}    1 teste: 0 PASS, 1 FAIL, 0 SKIP
    Should Contain    ${r.stdout}    FAIL${SPACE * 2}Consulta De Conta Inexistente Exibe Mensagem
    Should Contain    ${r.stdout}    Mensagem Deve Ser > Should Contain
    Should Contain    ${r.stdout}    MENSAGEM QUE NAO EXISTE
    Should Contain    ${r.stdout}    ${SPACE * 3}|12345678901234567890
    Should Contain    ${r.stdout}    AGENCIA:${SPACE * 2}0001

Resultado Sem Output Xml Falha Com Mensagem Clara
    [Tags]    E11-H2
    Create Directory    ${DIR_SESSAO}
    ${r}=    M3270    resultado    ${DIR_SESSAO}${/}nao-existe.xml
    Deve Falhar    ${r}
    Should Contain    ${r.stdout}    não encontrado

*** Keywords ***
Linhas Do Steps Devem Rodar Como Suite
    [Arguments]    ${passos}
    ${suite}=    Catenate    SEPARATOR=\n
    ...    *** Settings ***
    ...    Library${SPACE * 4}Mainframe3270${SPACE * 4}visible=\${False}
    ...    Suite Setup${SPACE * 4}Open Connection${SPACE * 4}${HOST_SIM}${SPACE * 4}port=${PORTA_SIM}
    ...    Suite Teardown${SPACE * 4}Close All Connections
    ...    *** Test Cases ***
    ...    Gerado Pelo Steps
    ...    ${passos}
    Create File    ${DIR_SESSAO}${/}gerado.robot    ${suite}
    ${g}=    Run Process    ${PYTHON}    -m    robot    --outputdir    ${OUTPUT DIR}${/}gerado
    ...    ${DIR_SESSAO}${/}gerado.robot    stderr=STDOUT
    Should Be Equal As Integers    ${g.rc}    0    ${g.stdout}

Explorar Login Pela Sessao
    M3270    fill    c1    ${USUARIO_SIM}
    M3270    fill    c2    ${SENHA_SIM}
    M3270    press    enter
    ${r}=    M3270    kw    Page Should Contain String    MENU PRINCIPAL
    Deve Passar    ${r}

Rodar Suite Gerada
    [Arguments]    ${conteudo}
    Create File    ${DIR_SESSAO}${/}gerada.robot    ${conteudo}
    ${g}=    Run Process    ${PYTHON}    -m    robot    --outputdir    ${OUTPUT DIR}${/}gerada
    ...    ${DIR_SESSAO}${/}gerada.robot    stderr=STDOUT
    RETURN    ${g}
