"""Formatação de texto da CLI m3270: tela com régua, células .robot e suíte gerada.

Só formata. Não fala com a sessão (isso fica em m3270.py) nem executa nada.
"""
import re

COLS = 80

MODELO_SUITE = """*** Settings ***
Documentation     Gerado por `m3270 steps --suite`. Antes de levar para suites/, refatore:
...               coordenadas para suites/resources/telas/*.resource e o esperado para variável.
Library           Mainframe3270    visible=${False}
Suite Setup       Conectar
Suite Teardown    Close All Connections
Test Teardown     Run Keyword If Test Failed    Registrar Tela

*** Variables ***
%(variaveis)s

*** Test Cases ***
%(nome)s
    [Tags]    %(tag)s
%(passos)s

*** Keywords ***
Conectar
    Open Connection    ${HOST}    port=${PORTA}%(extra)s
    Wait Field Detected

Registrar Tela
    [Documentation]    Loga a tela em texto no momento da falha (lida pelo `m3270 resultado`).
    ${tela}=    Read All Screen
    Log    ${tela}
"""


def formatar_tela(texto, cursor=None):
    """Tela (string de 24x80) → linhas com régua de colunas e número de linha."""
    dezenas = "".join(str(c // 10 % 10) if c % 10 == 0 else " " for c in range(1, COLS + 1))
    unidades = "".join(str(c % 10) for c in range(1, COLS + 1))
    linhas = ["   |" + dezenas, "   |" + unidades]
    linhas += ["%2d |%s" % (n, texto[i:i + COLS])
               for n, i in enumerate(range(0, len(texto), COLS), 1)]
    if cursor:
        linhas.append("Cursor: linha %d, coluna %d" % tuple(cursor))
    return "\n".join(linhas)


def escapar(arg):
    """Argumento → célula .robot (espaços significativos viram ${SPACE})."""
    if arg == "":
        return "${EMPTY}"
    arg = re.sub(r" (?= )", "${SPACE}", arg)
    if arg.startswith(" "):
        arg = "${SPACE}" + arg[1:]
    if arg.endswith(" "):
        arg = arg[:-1] + "${SPACE}"
    return arg


def linha_robot(passo, numero=None):
    linha = "    " + "    ".join(escapar(p) for p in passo)
    return linha + ("    # %d" % numero if numero is not None else "")


def formatar_suite(nome, passos, efetivacoes, host, porta, extra):
    """Suíte .robot executável com os passos. efetivacoes: números (1-based) dos passos que
    apertaram PF numa tela de efetivação; se houver algum, a tag vira altera-dados."""
    corpo = []
    for numero, passo in passos:
        if numero in efetivacoes:
            corpo.append("    # ATENÇÃO: PF numa tela de efetivação. Só rode com aprovação.")
        corpo.append(linha_robot(passo))
    variaveis = ["${HOST}           %s" % escapar(host), "${PORTA}          %s" % porta]
    if extra.split():
        variaveis.append("@{EXTRA}          " + "    ".join(escapar(a) for a in extra.split()))
    return MODELO_SUITE % {
        "variaveis": "\n".join(variaveis), "nome": nome, "passos": "\n".join(corpo),
        "tag": "altera-dados" if efetivacoes else "somente-leitura",
        "extra": "    extra_args=${EXTRA}" if extra.split() else ""}


def resumir_resultado(caminho):
    """output.xml → (texto para o agente, número de falhas). Lê com a API do Robot."""
    from robot.api import ExecutionResult
    suite = ExecutionResult(caminho).suite
    testes = list(suite.all_tests)
    contagem = {s: sum(1 for t in testes if t.status == s) for s in ("PASS", "FAIL", "SKIP")}
    linhas = ["Suíte: %s" % suite.name, "%d teste%s: %d PASS, %d FAIL, %d SKIP" % (
        len(testes), "" if len(testes) == 1 else "s", contagem["PASS"], contagem["FAIL"],
        contagem["SKIP"])]
    for teste in (t for t in testes if t.status == "FAIL"):
        linhas += ["", "FAIL  %s" % teste.name, "      Mensagem: %s" % teste.message,
                   "      Keyword:  %s" % " > ".join(_caminho_da_falha(teste.body))]
        tela = _tela_registrada(teste)
        if tela:
            linhas += ["      Tela na falha:", formatar_tela(tela)]
        else:
            linhas.append("      Tela na falha: (não registrada; use "
                          "'Test Teardown    Registrar Tela Se Falhou')")
    return "\n".join(linhas), contagem["FAIL"]


def _caminho_da_falha(corpo):
    for item in corpo:
        if getattr(item, "status", None) == "FAIL":
            nome = getattr(item, "name", None) or item.type
            return [nome] + _caminho_da_falha(getattr(item, "body", []))
    return []


def _tela_registrada(teste):
    """Maior mensagem logada dentro de uma keyword "Registrar Tela" (o Log da tela inteira)."""
    def mensagens(item, dentro):
        dentro = dentro or getattr(item, "name", "") == "Registrar Tela"
        if getattr(item, "type", "") == "MESSAGE":
            return [item.message] if dentro else []
        return [m for filho in getattr(item, "body", []) for m in mensagens(filho, dentro)]
    itens = list(teste.body) + ([teste.teardown] if teste.teardown else [])
    candidatas = [m for item in itens for m in mensagens(item, False)]
    return max(candidatas, key=len) if candidatas else None
