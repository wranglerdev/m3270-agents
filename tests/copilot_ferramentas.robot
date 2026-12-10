*** Settings ***
Documentation     E12: as customizações do Copilot ensinam as ferramentas do incremento 2
...               e nunca sugerem liberar automaticamente um comando que digita na tela.
Library           OperatingSystem
Library           Collections
Library           resources/Cli.py
Resource          resources/comum.resource
Test Template     Arquivo Deve Conter

*** Variables ***
${INSTR}          ${RAIZ}/.github/copilot-instructions.md
${ROBOT}          ${RAIZ}/.github/instructions/robot.instructions.md
${AGENTE}         ${RAIZ}/.github/agents/testador-mainframe.agent.md
${CORRIGIR}       ${RAIZ}/.github/skills/corrigir-teste/SKILL.md
${FLUXO}          ${RAIZ}/docs/src/content/docs/fluxo-do-agente.mdx

*** Test Cases ***                                         ARQUIVO        TRECHO
Instrucoes Proibem Liberar Kw Fill Press E Robot           ${INSTR}       Nunca libere `kw`, `fill`, `press` nem `robot`
    [Tags]    E12-H1
Fluxo Proibe Liberar Kw Fill Press E Robot                 ${FLUXO}       Nunca libere `kw`, `fill`, `press` nem `robot`
    [Tags]    E12-H1
Instrucoes Ensinam Ler Campos Antes De Escrever            ${INSTR}       m3270.py fields
    [Tags]    E12-H1
Instrucoes Ensinam Diagnosticar Com Resultado              ${INSTR}       m3270.py resultado
    [Tags]    E12-H1
Agente Usa Fill E Press                                    ${AGENTE}      `fill` e `press`
    [Tags]    E12-H1
Agente Gera A Suite Com Steps Suite                        ${AGENTE}      steps --suite
    [Tags]    E12-H1
Convencoes Exigem Registrar Tela Na Falha                  ${ROBOT}       Test Teardown${SPACE * 4}Registrar Tela Se Falhou
    [Tags]    E12-H1
Skill Corrigir Teste Tem Frontmatter Valido                ${CORRIGIR}    name: corrigir-teste
    [Tags]    E12-H2
Skill Corrigir Teste Diz Quando Deve Ser Usada             ${CORRIGIR}    description: Use quando
    [Tags]    E12-H2
Skill Corrigir Teste Nao E Carregada Sozinha               ${CORRIGIR}    disable-model-invocation: true
    [Tags]    E12-H2
Skill Corrigir Teste Parte Do Resultado                    ${CORRIGIR}    m3270.py resultado
    [Tags]    E12-H2
Skill Corrigir Teste Exige Prova De Falha                  ${CORRIGIR}    **Prova de falha.**
    [Tags]    E12-H2
Skill Corrigir Teste Para Em Efetivacao                    ${CORRIGIR}    **[PARE]**
    [Tags]    E12-H2

Instrucoes Citam Cada Subcomando Da CLI
    [Documentation]    Subcomando novo sem menção nas instruções faz este caso falhar.
    [Tags]    E12-H1
    [Template]    NONE
    ${instrucoes}=    Get File    ${INSTR}
    ${subcomandos}=    Subcomandos Da Cli
    ${faltando}=    Create List
    FOR    ${cmd}    IN    @{subcomandos}
        IF    'm3270.py ${cmd}' not in $instrucoes    Append To List    ${faltando}    ${cmd}
    END
    Should Be Empty    ${faltando}    Subcomandos sem menção em copilot-instructions.md: ${faltando}

*** Keywords ***
Arquivo Deve Conter
    [Arguments]    ${arquivo}    ${trecho}
    ${conteudo}=    Get File    ${arquivo}
    Should Contain    ${conteudo}    ${trecho}
