*** Settings ***
Documentation     E5: fontes da documentação gerada (help da CLI e referência de keywords).
Library           OperatingSystem
Resource          resources/cli.resource
Library           resources/Cli.py

*** Variables ***
${DIR_DADOS}      ${TEMPDIR}${/}m3270-docs-dados

*** Test Cases ***
Todo Subcomando Tem Help
    [Tags]    E5-H3
    Create Directory    ${DIR_SESSAO}
    ${subcomandos}=    Subcomandos Da Cli
    Should Contain    ${subcomandos}    resultado
    FOR    ${cmd}    IN    @{subcomandos}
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
    ${subcomandos}=    Subcomandos Da Cli
    FOR    ${cmd}    IN    @{subcomandos}
        Should Contain    ${cli}    usage: m3270 ${cmd}
    END

Site Tem Pagina De Ferramentas No Menu
    [Tags]    E12-H3
    File Should Exist    ${RAIZ}${/}docs${/}src${/}content${/}docs${/}ferramentas.mdx
    ${config}=    Get File    ${RAIZ}${/}docs${/}astro.config.mjs
    Should Contain    ${config}    slug: 'ferramentas'
