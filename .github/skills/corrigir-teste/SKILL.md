---
name: corrigir-teste
description: Use quando uma suíte Robot Framework de mainframe 3270 que já existe falhar e o analista pedir para descobrir a causa e corrigir. Lê o resultado com m3270 resultado, reproduz o passo na sessão viva e corrige o .resource da tela, com aprovação do analista em cada passo.
argument-hint: Suíte que falhou (ex.: suites/consulta_conta.robot) e, se souber, o que mudou
disable-model-invocation: true
---
# Corrigir um teste de mainframe que falhou

Siga as regras de `.github/copilot-instructions.md` e as convenções de `.github/instructions/robot.instructions.md`. O analista supervisiona: explique antes de agir e espere a aprovação dele nos pontos **[PARE]**.

1. **Leia a falha.** Rode `.venv\Scripts\python m3270.py resultado results\output.xml` (ou o caminho que o analista indicar). Diga em uma frase: qual teste, qual keyword e o que a tela mostrava. Se não houver tela registrada, confira se a suíte tem `Test Teardown    Registrar Tela Se Falhou`.
2. **Formule a hipótese.** Classifique: coordenada mudou, texto esperado mudou, sincronização (tela lenta), dado de teste mudou ou defeito real da aplicação. Defeito real **não** se corrige no teste: **[PARE]** e reporte ao analista.
3. **Reproduza na sessão.** Peça ao analista para definir `HML_USUARIO`/`HML_SENHA` no terminal. `m3270 start ... --visible`, importe os `.resource` da suíte com `kw 'Import Resource' '<caminho com />'` e execute as keywords de negócio até a tela anterior à falha.
4. **Investigue a tela.** `m3270 fields` e `m3270 screen` na tela que falhou. Execute o passo corrigido com `fill`/`press`/`kw` e confirme o PASS. Toda coordenada nova vem do `fields` ou do `screen`, nunca de suposição.
   - Tela de efetivação: **[PARE]**, mostre a tela e só continue com "pode efetivar" explícito.
5. **Corrija no lugar certo.** A coordenada fica no `.resource` da tela; o esperado, na variável da suíte. Não mude o objetivo do teste para ele passar. **[PARE]** e peça a revisão do diff.
6. **Execute.** `m3270 stop`, depois `python -m robot --outputdir results <suíte>`. Precisa dar PASS.
7. **Prova de falha.** Rode de novo com o esperado alterado (`--variable <VAR_DO_ESPERADO>:VALOR QUE NAO EXISTE`) e mostre o FAIL. Se não falhar, a asserção está errada: corrija.
8. **Resuma:** causa, o que mudou (arquivo e linha), PASS e FAIL da prova. Não faça commit.

## Nunca
- "Corrigir" removendo ou afrouxando a asserção.
- Inventar coordenadas; pedir, ler ou exibir credenciais.
- Apertar tecla de efetivação sem confirmação explícita; rodar `altera-dados` sem aprovação.
