*** Settings ***
Documentation     E5: fontes da documentação gerada (help da CLI e referência de keywords).
Library           OperatingSystem
Resource          resources/cli.resource

*** Variables ***
${DIR_DADOS}      ${TEMPDIR}${/}m3270-docs-dados

*** Test Cases ***
Todo Subcomando Tem Help
    [Tags]    E5-H3
    Create Directory    ${DIR_SESSAO}
    FOR    ${cmd}    IN    start    screen    kw    steps    stop
        ${r}=    M3270    ${cmd}    --help
        Deve Passar    ${r}
        Should Contain    ${r.stdout}    usage: m3270 ${cmd}
    END

Gerador Produz Referencia De Keywords E Da CLI
    [Tags]    E5-H2    E5-H3
    Remove Directory    ${DIR_DADOS}    recursive=True
    ${r}=    Run Process    ${PYTHON}    ${RAIZ}${/}docs${/}scripts${/}gerar_referencia.py    ${DIR_DADOS}
    ...    stderr=STDOUT
    Should Be Equal As Integers    ${r.rc}    0    ${r.stdout}
    ${keywords}=    Get File    ${DIR_DADOS}${/}mainframe3270.json
    Should Contain    ${keywords}    "name": "Write Bare In Position"
    ${cli}=    Get File    ${DIR_DADOS}${/}cli.json
    FOR    ${cmd}    IN    start    screen    kw    steps    stop
        Should Contain    ${cli}    usage: m3270 ${cmd}
    END
