"""m3270: ferramentas para um agente explorar telas 3270 pelo terminal, numa sessão Robot viva
(ADR-0006, ADR-0007). Equivalente, para o mainframe, ao Playwright MCP para o navegador.

Sessão:
  start      sobe a sessão (Robot + Mainframe3270) e conecta ao host
  stop       encerra a sessão e informa o log.html da exploração
  status     host, conexão, passos no diário e ociosidade

Ver (somente leitura):
  screen     tela atual com régua e cursor
  fields     campos de entrada da tela, com ref, posição, atributos e rótulo
  history    comandos da sessão, inclusive os que falharam
  keywords   keywords disponíveis na sessão, com argumentos

Agir (digitam na tela; gravam keywords da Mainframe3270 no diário):
  kw         executa uma keyword do Robot na sessão (ex.: kw "Send Enter")
  fill       escreve num campo, pela ref do fields ou por linha,coluna
  press      tecla AID (enter, clear, pf1..pf24, pa1..pa3) e espera a resposta

Gerar e diagnosticar:
  steps      passos bem-sucedidos como linhas .robot (--suite: suíte executável)
  resultado  resume um output.xml: falhas, keyword que falhou e tela (não precisa de sessão)

Segredos: use '%{VAR}' (aspas simples no PowerShell). O valor nunca aparece no steps nem no log.
"""
import argparse
import getpass
import hashlib
import os
import secrets
import subprocess
import sys
import time
from multiprocessing.connection import Client

from m3270_formato import formatar_suite, formatar_tela, linha_robot, resumir_resultado

RAIZ = os.path.dirname(os.path.abspath(__file__))
SUITE_SESSAO = os.path.join(RAIZ, "sessao", "sessao.robot")
PREFIXO_PIPE = "\\\\.\\pipe\\"


def nome_pipe(pasta):
    """Um pipe por usuário e pasta de trabalho."""
    pasta = os.path.abspath(pasta).lower().encode("utf-8")
    return "m3270-%s-%s" % (getpass.getuser(), hashlib.sha1(pasta).hexdigest()[:8])


def endereco_pipe(pasta):
    return PREFIXO_PIPE + nome_pipe(pasta)


def pasta_estado():
    return os.path.join(os.getcwd(), ".m3270")


def enviar(pedido):
    """Envia um pedido à sessão. Retorna a resposta, ou None se não houver sessão ativa."""
    try:
        with open(os.path.join(pasta_estado(), "authkey"), "rb") as f:
            authkey = f.read()
        with Client(endereco_pipe(os.getcwd()), family="AF_PIPE", authkey=authkey) as c:
            c.send(pedido)
            return c.recv()
    except (OSError, EOFError):
        return None


def tela_da_resposta(resposta):
    if resposta.get("tela") is None:
        return "(tela indisponível: %s)" % resposta.get("erro_tela", "")
    return formatar_tela(resposta["tela"], resposta["cursor"])


def sem_sessao():
    print("Nenhuma sessão ativa nesta pasta. Rode: m3270 start --host <host> [--port <porta>]")
    return 1


def cmd_start(a):
    if enviar({"cmd": "ping"}) is not None:
        print("Erro: já existe uma sessão ativa nesta pasta. Rode 'm3270 stop' antes.")
        return 1
    estado = pasta_estado()
    resultados = os.path.join(estado, "resultados")
    os.makedirs(resultados, exist_ok=True)
    for arquivo in ("log.html", "output.xml", "report.html"):
        if os.path.exists(os.path.join(resultados, arquivo)):
            os.remove(os.path.join(resultados, arquivo))
    authkey = os.path.join(estado, "authkey")
    with open(authkey, "wb") as f:
        f.write(secrets.token_bytes(32))
    variaveis = {"HOST": a.host, "PORTA": a.port, "VISIVEL": a.visible, "TIMEOUT": a.timeout,
                 "PIPE": nome_pipe(os.getcwd()), "AUTHKEY": authkey, "OCIOSO": a.ocioso,
                 "EXTRA": a.emulador}
    comando = [sys.executable, "-m", "robot", "--outputdir", resultados]
    for nome, valor in variaveis.items():
        comando += ["--variable", "%s:%s" % (nome, valor)]
    comando.append(SUITE_SESSAO)
    # O Robot trata PYTHONIOENCODING como nome de encoding puro e quebra com "utf-8:surrogateescape".
    ambiente = dict(os.environ)
    if ":" in ambiente.get("PYTHONIOENCODING", ""):
        ambiente["PYTHONIOENCODING"] = ambiente["PYTHONIOENCODING"].split(":")[0] or "utf-8"
    log_console = open(os.path.join(estado, "robot.log"), "w")
    processo = subprocess.Popen(
        comando, env=ambiente, stdout=log_console, stderr=subprocess.STDOUT, stdin=subprocess.DEVNULL,
        creationflags=subprocess.CREATE_NO_WINDOW | subprocess.CREATE_NEW_PROCESS_GROUP)
    limite = time.time() + a.timeout + 30
    while time.time() < limite:
        if processo.poll() is not None:
            break
        if enviar({"cmd": "ping"}) is not None:
            print("Sessão iniciada em %s:%s. Próximo passo: m3270 screen" % (a.host, a.port))
            return 0
        time.sleep(0.3)
    if processo.poll() is None:
        processo.kill()
    log_console.close()
    with open(os.path.join(estado, "robot.log"), errors="replace") as f:
        detalhes = f.read()[-2000:]
    print("Erro: Não foi possível iniciar a sessão em %s:%s.\n%s" % (a.host, a.port, detalhes))
    return 1


def cmd_screen(a):
    resposta = enviar({"cmd": "screen"})
    if resposta is None:
        return sem_sessao()
    print(tela_da_resposta(resposta))
    return 0 if resposta.get("tela") is not None else 1


def cmd_kw(a):
    return responder(enviar({"cmd": "kw", "nome": a.nome, "args": a.args}))


def cmd_fill(a):
    return responder(enviar({"cmd": "fill", "alvo": a.alvo, "valor": a.valor}))


def cmd_press(a):
    return responder(enviar({"cmd": "press", "tecla": a.tecla}))


def responder(resposta):
    """PASS/FAIL + tela, para kw, fill e press."""
    if resposta is None:
        return sem_sessao()
    if resposta["status"] == "PASS":
        retorno = resposta.get("retorno")
        print("PASS" + ("  retorno: %s" % retorno if retorno is not None else ""))
    else:
        print("FAIL: %s" % resposta.get("mensagem"))
    print(tela_da_resposta(resposta))
    return 0 if resposta["status"] == "PASS" else 1


def cmd_steps(a):
    resposta = enviar({"cmd": "steps"})
    if resposta is None:
        return sem_sessao()
    passos = list(enumerate(resposta["passos"], 1))
    if a.desde and not 1 <= a.desde <= len(passos):
        print("Erro: --desde %d está fora do intervalo (o diário tem %d passos)." % (
            a.desde, len(passos)))
        return 1
    passos = passos[a.desde - 1:] if a.desde else passos
    if a.suite:
        efetivacoes = [n for n, _ in passos if n in resposta["efetivacoes"]]
        print(formatar_suite(a.suite, passos, efetivacoes, resposta["host"], resposta["porta"],
                             resposta["extra"]), end="")
        return 0
    for numero, passo in passos:
        print(linha_robot(passo, numero if a.n else None))
    return 0


def cmd_fields(a):
    resposta = enviar({"cmd": "fields"})
    if resposta is None:
        return sem_sessao()
    if resposta["status"] != "PASS":
        print("FAIL: %s" % resposta["mensagem"])
        return 1
    print("%-4s %-5s %-4s %-4s %-20s %-14s %s" % (
        "ref", "linha", "col", "tam", "atributos", "rótulo", "conteúdo"))
    for c in resposta["campos"]:
        conteudo = "(oculto)" if c["conteudo"] is None else c["conteudo"]
        print(("%-4s %-5d %-4d %-4d %-20s %-14s %s" % (
            c["ref"], c["linha"], c["coluna"], c["tamanho"], ",".join(c["atributos"]),
            c["rotulo"], conteudo)).rstrip())
    if not resposta["campos"]:
        print("(nenhum campo de entrada nesta tela)")
    return 0


def cmd_status(a):
    r = enviar({"cmd": "status"})
    if r is None:
        return sem_sessao()
    print("Host: %s:%s" % (r["host"], r["porta"]))
    print("Conectado: %s" % ("sim" if r["conectado"] else "não"))
    print("Passos no diário: %d" % r["passos"])
    print("Ociosa havia %d s antes deste comando" % r["ociosa_havia"])
    print("Encerra sozinha em %d s sem comandos (limite: %d s)" % (r["ocioso"], r["ocioso"]))
    return 0


def cmd_history(a):
    resposta = enviar({"cmd": "history"})
    if resposta is None:
        return sem_sessao()
    historico = resposta["historico"]
    inicio = max(0, len(historico) - a.n) if a.n else 0
    for numero, h in enumerate(historico[inicio:], inicio + 1):
        print("%3d  %-4s  %s %s" % (numero, h["status"], h["comando"], "    ".join(h["partes"])))
        if h["mensagem"]:
            print("           %s" % h["mensagem"].replace("\n", "\n           "))
    return 0


def cmd_keywords(a):
    resposta = enviar({"cmd": "keywords", "filtro": a.filtro})
    if resposta is None:
        return sem_sessao()
    for nome, args, origem in resposta["keywords"]:
        print("%-36s %s  [%s]" % (nome, args, origem))
    return 0


def cmd_resultado(a):
    if not os.path.isfile(a.output):
        print("Erro: %s não encontrado. Rode a suíte com --outputdir ou passe o caminho do "
              "output.xml." % a.output)
        return 1
    texto, falhas = resumir_resultado(a.output)
    print(texto)
    return 1 if falhas else 0


def cmd_stop(a):
    if enviar({"cmd": "stop"}) is None:
        return sem_sessao()
    log = os.path.join(pasta_estado(), "resultados", "log.html")
    limite = time.time() + 60
    while not os.path.exists(log) and time.time() < limite:
        time.sleep(0.3)
    print("Sessão encerrada. Log da exploração: %s" % log)
    return 0


def criar_parser():
    parser = argparse.ArgumentParser(prog="m3270", description=__doc__,
                                     formatter_class=argparse.RawDescriptionHelpFormatter)
    sub = parser.add_subparsers(dest="comando", required=True)
    p = sub.add_parser("start", help="sobe a sessão e conecta ao host")
    p.add_argument("--host", default="127.0.0.1", help="host (TLS: L:host). Padrão: simulador")
    p.add_argument("--port", type=int, default=3270, help="porta (padrão: 3270)")
    p.add_argument("--visible", action="store_true", help="abre o wc3270 para acompanhar a tela")
    p.add_argument("--timeout", type=int, default=30, help="segundos para conectar (padrão: 30)")
    p.add_argument("--ocioso", type=int, default=900,
                   help="encerra após N segundos sem comandos (padrão: 900)")
    p.add_argument("--emulador", default="", metavar="ARGS",
                   help='argumentos repassados ao wc3270/ws3270, entre aspas '
                        '(ex.: "-codepage cp275"); separados por espaço')
    p.set_defaults(func=cmd_start)
    sub.add_parser("stop", help="encerra a sessão").set_defaults(func=cmd_stop)
    sub.add_parser("status", help="estado da sessão").set_defaults(func=cmd_status)
    sub.add_parser("screen", help="mostra a tela atual com régua e cursor").set_defaults(func=cmd_screen)
    sub.add_parser("fields", help="campos de entrada da tela (ref, posição, atributos, rótulo)"
                   ).set_defaults(func=cmd_fields)
    p = sub.add_parser("history", help="comandos da sessão, inclusive os que falharam")
    p.add_argument("-n", type=int, default=0, help="só os últimos N")
    p.set_defaults(func=cmd_history)
    p = sub.add_parser("keywords", help="keywords disponíveis na sessão, com argumentos")
    p.add_argument("filtro", nargs="?", default="", help="só as que contêm este texto")
    p.set_defaults(func=cmd_keywords)
    p = sub.add_parser("kw", help="executa uma keyword do Robot na sessão")
    p.add_argument("nome", help='nome da keyword, ex.: "Write Bare In Position"')
    p.add_argument("args", nargs=argparse.REMAINDER, help="argumentos da keyword (segredos como %%{VAR})")
    p.set_defaults(func=cmd_kw)
    p = sub.add_parser("fill", help="escreve num campo (ref do fields ou linha,coluna)")
    p.add_argument("alvo", help="ref do fields (c1) ou linha,coluna (10,20)")
    p.add_argument("valor", help="texto a escrever (segredos como %%{VAR})")
    p.set_defaults(func=cmd_fill)
    p = sub.add_parser("press", help="tecla AID + espera a resposta (Wait Field Detected)")
    p.add_argument("tecla", help="enter, clear, pf1..pf24, pa1..pa3")
    p.set_defaults(func=cmd_press)
    p = sub.add_parser("steps", help="passos bem-sucedidos como linhas .robot")
    p.add_argument("-n", action="store_true", help="numera os passos (comentário # N)")
    p.add_argument("--desde", type=int, default=0, metavar="N", help="só a partir do passo N")
    p.add_argument("--suite", metavar="NOME", help="imprime uma suíte .robot executável com um "
                   "caso NOME (tag altera-dados se houve PF em tela de efetivação)")
    p.set_defaults(func=cmd_steps)
    p = sub.add_parser("resultado", help="resume um output.xml: falhas, keyword e tela na falha")
    p.add_argument("output", nargs="?", default=os.path.join("results", "output.xml"),
                   help="caminho do output.xml (padrão: results/output.xml)")
    p.set_defaults(func=cmd_resultado)
    return parser


def subcomandos():
    """Nomes dos subcomandos, na ordem do help (fonte única para docs e testes)."""
    acao = next(a for a in criar_parser()._actions if isinstance(a, argparse._SubParsersAction))
    return list(acao.choices)


def main(argv=None):
    if not sys.stdout.isatty():
        sys.stdout.reconfigure(encoding="utf-8")
    a = criar_parser().parse_args(argv)
    return a.func(a)


if __name__ == "__main__":
    sys.exit(main())
