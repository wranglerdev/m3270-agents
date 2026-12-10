*** Settings ***
Documentation     E4: as customizações do Copilot contêm as regras fixas e as convenções do E2.
...               Protege contra remoção acidental de uma regra de segurança.
Library           OperatingSystem
Resource          resources/comum.resource
Test Template     Arquivo Deve Conter
Test Tags         E4-H2    E4-H3

*** Variables ***
${INSTR}          ${RAIZ}/.github/copilot-instructions.md
${ROBOT}          ${RAIZ}/.github/instructions/robot.instructions.md
${AGENTE}         ${RAIZ}/.github/agents/testador-mainframe.agent.md
${SKILL}          ${RAIZ}/.github/skills/novo-teste/SKILL.md
${EXTENSOES}      ${RAIZ}/.vscode/extensions.json

*** Test Cases ***                                         ARQUIVO      TRECHO
Instrucoes Exigem Credenciais Por Variavel De Ambiente     ${INSTR}     \%{HML_SENHA}
Instrucoes Proibem Atribuir Segredo A Variavel             ${INSTR}     Nunca atribua um segredo
Instrucoes Exigem Parar Em Tela De Efetivacao              ${INSTR}     **pare**
Instrucoes Proibem Inventar Coordenadas                    ${INSTR}     Coordenadas nunca são inventadas
Instrucoes Proibem Commit E Altera Dados Sem Aprovacao     ${INSTR}     não** faça commit
Instrucoes Proibem Loglevel Trace                          ${INSTR}     --loglevel TRACE
Instrucoes Ensinam Aspas Simples No PowerShell             ${INSTR}     **aspas simples**
Instrucoes Ensinam Barra Invertida Dobrada                 ${INSTR}     barra invertida precisa ser **dobrada**
Convencoes Valem Para Robot E Resource                     ${ROBOT}     applyTo: '**/*.robot,**/*.resource'
Convencoes Exigem Uma Resource Por Tela                    ${ROBOT}     uma por tela
Convencoes Exigem Tags De Natureza                         ${ROBOT}     `somente-leitura` **ou** `altera-dados`
Convencoes Exigem Sincronizar Depois De AID                ${ROBOT}     Wait Field Detected
Convencoes Exigem Esperado Em Variavel                     ${ROBOT}     prova de falha
Agente Tem Ferramentas Limitadas                           ${AGENTE}    tools: ['read', 'edit', 'search', 'execute']
Agente Faz Prova De Falha                                  ${AGENTE}    **Prova de falha.**
Agente Para Antes De Efetivar                              ${AGENTE}    **[PARE]**, mostre a tela
Skill Tem Nome Igual Ao Da Pasta                           ${SKILL}     name: novo-teste
Skill Diz Quando Deve Ser Usada                            ${SKILL}     description: Use quando
Skill Segue O Fluxo Do Agente Testador                     ${SKILL}     .github/agents/testador-mainframe.agent.md
Skill Nao E Carregada Sozinha                              ${SKILL}     disable-model-invocation: true
Repo Recomenda Copilot Chat                                ${EXTENSOES}    "github.copilot-chat"
Repo Recomenda Extensao Do Robot Framework                 ${EXTENSOES}    "d-biehl.robotcode"

*** Keywords ***
Arquivo Deve Conter
    [Arguments]    ${arquivo}    ${trecho}
    ${conteudo}=    Get File    ${arquivo}
    Should Contain    ${conteudo}    ${trecho}
