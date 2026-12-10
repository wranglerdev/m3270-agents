"""Executa, dentro de uma execução Robot, os comandos que a CLI m3270 envia pelo named pipe.

Os argumentos chegam e são repassados SEM resolver (ex.: %{HML_SENHA}): o próprio Robot resolve,
e o log e o diário guardam só a referência (ADR-0004, ADR-0006).
"""
import os
import re
import threading
import time
from multiprocessing.connection import AuthenticationError, Client, Listener

from robot.libdoc import LibraryDocumentation
from robot.libraries.BuiltIn import BuiltIn

PREFIXO_PIPE = "\\\\.\\pipe\\"
PROTEGIDO, NUMERICO, EXIBICAO, OCULTO, INTENSO, MODIFICADO = 0x20, 0x10, 0x0C, 0x0C, 0x08, 0x01


class SessaoViva:
    ROBOT_LIBRARY_SCOPE = "GLOBAL"

    def aguardar_comandos(self, pipe, arquivo_authkey, ocioso=900):
        """Atende comandos até receber `stop` ou ficar `ocioso` segundos sem comandos."""
        endereco = PREFIXO_PIPE + pipe
        with open(arquivo_authkey, "rb") as f:
            authkey = f.read()
        self.diario, self.historico, self.resources, self.efetivacoes = [], [], [], []
        self.ocioso = float(ocioso)
        self.ultimo = self.anterior = time.time()
        threading.Thread(target=self._vigiar, args=(endereco, authkey), daemon=True).start()
        with Listener(endereco, family="AF_PIPE", authkey=authkey) as listener:
            while True:
                try:
                    conexao = listener.accept()
                except (AuthenticationError, EOFError, OSError):
                    continue
                with conexao:
                    pedido = conexao.recv()
                    self.anterior, self.ultimo = self.ultimo, time.time()
                    try:
                        resposta = self._tratar(pedido)
                    except Exception as erro:  # um comando com defeito não derruba a sessão
                        resposta = {"status": "FAIL", "mensagem": "Erro interno: %s" % erro}
                    conexao.send(resposta)
                if pedido.get("cmd") == "stop":
                    return

    def _vigiar(self, endereco, authkey):
        while time.time() - self.ultimo < self.ocioso:
            time.sleep(1)
        with Client(endereco, family="AF_PIPE", authkey=authkey) as c:
            c.send({"cmd": "stop", "motivo": "ociosa"})
            c.recv()

    def _tratar(self, pedido):
        cmd = pedido.get("cmd")
        if cmd == "kw":
            return self._kw(pedido["nome"], pedido.get("args", []))
        if cmd == "screen":
            return dict(status="PASS", **self._tela())
        if cmd == "steps":
            bi = BuiltIn()
            return {"status": "PASS", "passos": self.diario, "efetivacoes": self.efetivacoes,
                    "host": bi.get_variable_value("${HOST}"), "porta": bi.get_variable_value("${PORTA}"),
                    "extra": bi.get_variable_value("${EXTRA}")}
        if cmd == "fill":
            return self._fill(pedido["alvo"], pedido["valor"])
        if cmd == "press":
            return self._press(pedido["tecla"])
        if cmd == "fields":
            return self._fields()
        if cmd == "status":
            return self._status()
        if cmd == "history":
            return {"status": "PASS", "historico": self.historico}
        if cmd == "keywords":
            return self._keywords(pedido.get("filtro", ""))
        if cmd in ("ping", "stop"):
            return {"status": "PASS"}
        return {"status": "FAIL", "mensagem": "Comando desconhecido: %s" % cmd}

    # --- execução ---------------------------------------------------------------------------

    def _rodar(self, nome, args):
        """Executa uma keyword. PASS entra no diário; tudo entra no histórico (sem segredos)."""
        efetiva = _normalizar(nome) == "sendpf" and _tela_de_efetivacao()
        try:
            retorno = BuiltIn().run_keyword(nome, *args)
        except Exception as erro:
            resposta = {"status": "FAIL", "mensagem": _mascarar(str(erro), args)}
        else:
            self.diario.append([nome] + list(args))
            if efetiva:
                self.efetivacoes.append(len(self.diario))
            if _normalizar(nome) == "importresource":
                self.resources.append(BuiltIn().replace_variables(args[0]))
            resposta = {"status": "PASS", "retorno": None if retorno is None else str(retorno)}
        self._registrar("kw", [nome] + list(args), resposta)
        return resposta

    def _registrar(self, comando, partes, resposta):
        self.historico.append({"comando": comando, "partes": partes, "status": resposta["status"],
                               "mensagem": resposta.get("mensagem", "")})

    def _kw(self, nome, args):
        resposta = self._rodar(nome, args)
        resposta.update(self._tela())
        return resposta

    def _fill(self, alvo, valor):
        """Resolve ref ou linha,coluna na tela atual e grava Write Bare In Position (ADR-0011)."""
        try:
            linha, coluna, livre = _posicao(alvo, ler_campos())
            # Resolvido só para medir: o valor não é logado nem devolvido.
            if len(BuiltIn().replace_variables(valor)) > livre:
                raise ValueError("Valor maior que o campo em %s (%d posições livres)." % (alvo, livre))
        except Exception as erro:  # inclui variável não definida: a sessão não pode cair
            resposta = {"status": "FAIL", "mensagem": _mascarar(str(erro), [valor])}
            self._registrar("fill", [alvo, valor], resposta)
        else:
            resposta = self._rodar("Write Bare In Position", [valor, str(linha), str(coluna)])
        resposta.update(self._tela())
        return resposta

    def _press(self, tecla):
        """Tecla AID + Wait Field Detected, gravadas no diário como keywords (ADR-0011)."""
        passos = _passos_da_tecla(tecla.lower())
        if passos is None:
            resposta = {"status": "FAIL", "mensagem": "Tecla desconhecida: %s. Válidas: %s." % (
                tecla, ", ".join(TECLAS))}
            self._registrar("press", [tecla], resposta)
        else:
            for passo in passos + [["Wait Field Detected"]]:
                resposta = self._rodar(passo[0], passo[1:])
                if resposta["status"] != "PASS":
                    break
        resposta.update(self._tela())
        return resposta

    def _tela(self):
        try:
            bi = BuiltIn()
            return {"tela": bi.run_keyword("Read All Screen"),
                    "cursor": list(bi.run_keyword("Get Current Position"))}
        except Exception as erro:
            return {"tela": None, "erro_tela": str(erro)}

    # --- leitura ----------------------------------------------------------------------------

    def _fields(self):
        try:
            return {"status": "PASS", "campos": ler_campos()}
        except Exception as erro:
            return {"status": "FAIL", "mensagem": str(erro)}

    def _status(self):
        try:
            BuiltIn().run_keyword("Read All Screen")
            conectado = True
        except Exception:
            conectado = False
        bi = BuiltIn()
        return {"status": "PASS", "host": bi.get_variable_value("${HOST}"),
                "porta": bi.get_variable_value("${PORTA}"), "conectado": conectado,
                "passos": len(self.diario), "ocioso": int(self.ocioso),
                "ociosa_havia": int(self.ultimo - self.anterior)}

    def _keywords(self, filtro):
        lista = []
        for fonte in ["Mainframe3270", "BuiltIn"] + self.resources:
            doc = LibraryDocumentation(fonte)
            lista += [(kw.name, ", ".join(str(a) for a in kw.args), doc.name) for kw in doc.keywords
                      if filtro.lower() in kw.name.lower()]
        return {"status": "PASS", "keywords": lista}


TECLAS = ["enter", "clear", "pf1..pf24", "pa1..pa3"]


def _passos_da_tecla(tecla):
    if tecla == "enter":
        return [["Send Enter"]]
    if tecla == "clear":
        return [["Execute Command", "Clear"]]
    numero = re.match(r"(pf|pa)(\d+)$", tecla)
    if numero and numero.group(1) == "pf" and 1 <= int(numero.group(2)) <= 24:
        return [["Send PF", numero.group(2)]]
    if numero and numero.group(1) == "pa" and 1 <= int(numero.group(2)) <= 3:
        return [["Execute Command", "PA(%s)" % numero.group(2)]]
    return None


def _posicao(alvo, campos):
    """ref (c1) ou "linha,coluna" → (linha, coluna, posições livres até o fim do campo)."""
    if re.match(r"c\d+$", alvo):
        for c in campos:
            if c["ref"] == alvo:
                return c["linha"], c["coluna"], c["tamanho"]
        raise ValueError("Campo %s não existe nesta tela. Rode 'm3270 fields'." % alvo)
    posicao = re.match(r"(\d+),(\d+)$", alvo)
    if not posicao:
        raise ValueError("Alvo inválido: %s. Use uma ref (c1) ou linha,coluna (10,20)." % alvo)
    linha, coluna = int(posicao.group(1)), int(posicao.group(2))
    for c in campos:
        deslocamento = (linha - c["linha"]) * 80 + coluna - c["coluna"]
        if 0 <= deslocamento < c["tamanho"]:
            return linha, coluna, c["tamanho"] - deslocamento
    raise ValueError("Posição %s está fora de campo de entrada. Rode 'm3270 fields'." % alvo)


def _tela_de_efetivacao():
    """Heurística para a tag altera-dados do steps --suite: PF numa tela que fala em efetivar."""
    try:
        tela = BuiltIn().run_keyword("Read All Screen").upper()
    except Exception:
        return False
    return "EFETIV" in tela or "CONFIRMA" in tela


def _normalizar(nome):
    return nome.lower().replace(" ", "").replace("_", "")


def _mascarar(texto, args):
    """Troca o valor de cada %{VAR} usado nos argumentos pela própria referência."""
    for arg in args:
        for nome in re.findall(r"%\{([^}=]+)", str(arg)):
            valor = os.environ.get(nome)
            if valor:
                texto = texto.replace(valor, "%{" + nome + "}")
    return texto


def ler_campos():
    """Campos de entrada da tela, via ReadBuffer da conexão da Mainframe3270 (ADR-0012).

    O ReadBuffer devolve o que foi digitado em campo oculto: o conteúdo desses campos é
    descartado aqui, antes de qualquer resposta ou log.
    """
    mf = BuiltIn().get_library_instance("Mainframe3270").mf
    linhas = [l.decode("ascii").split() for l in mf.exec_command(b"ReadBuffer(Ascii)").data]
    colunas = len(linhas[0])
    celulas = []  # (atributo ou None, caractere)
    for token in (t for linha in linhas for t in linha):
        sf = re.match(r"SF\(.*c0=([0-9a-fA-F]{2})", token)
        if sf:
            celulas.append((int(sf.group(1), 16), " "))
        else:
            codigo = re.sub(r"^[A-Z]+\(|\)$", "", token)
            celulas.append((None, bytes.fromhex(codigo).decode("utf-8", "replace").replace("\0", " ")))
    total = len(celulas)
    inicios = [i for i, (atributo, _) in enumerate(celulas) if atributo is not None]
    campos = []
    for k, i in enumerate(inicios):
        atributo = celulas[i][0]
        if atributo & PROTEGIDO:
            continue
        tamanho = (inicios[(k + 1) % len(inicios)] - i - 1) % total
        oculto = atributo & EXIBICAO == OCULTO
        inicio = (i + 1) % total
        conteudo = None if oculto else "".join(
            celulas[(inicio + j) % total][1] for j in range(tamanho)).rstrip()
        linha_texto = "".join(c for _, c in celulas[i - i % colunas:i]).strip()
        atributos = [nome for nome, ativo in (
            ("oculto", oculto), ("intenso", atributo & EXIBICAO == INTENSO),
            ("numerico", atributo & NUMERICO), ("modificado", atributo & MODIFICADO)) if ativo]
        campos.append({"ref": "c%d" % (len(campos) + 1), "linha": inicio // colunas + 1,
                       "coluna": inicio % colunas + 1, "tamanho": tamanho, "atributos": atributos,
                       "rotulo": re.split(r"\s{2,}", linha_texto)[-1] if linha_texto else "",
                       "conteudo": conteudo})
    return campos
