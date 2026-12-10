"""Executa, dentro de uma execução Robot, os comandos que a CLI m3270 envia pelo named pipe.

Os argumentos chegam e são repassados SEM resolver (ex.: %{HML_SENHA}): o próprio Robot resolve,
e o log e o diário guardam só a referência (ADR-0004, ADR-0006).
"""
import threading
import time
from multiprocessing.connection import AuthenticationError, Client, Listener

from robot.libraries.BuiltIn import BuiltIn

PREFIXO_PIPE = "\\\\.\\pipe\\"


class SessaoViva:
    ROBOT_LIBRARY_SCOPE = "GLOBAL"

    def aguardar_comandos(self, pipe, arquivo_authkey, ocioso=900):
        """Atende comandos até receber `stop` ou ficar `ocioso` segundos sem comandos."""
        endereco = PREFIXO_PIPE + pipe
        with open(arquivo_authkey, "rb") as f:
            authkey = f.read()
        self.diario = []
        self.ultimo = time.time()
        threading.Thread(target=self._vigiar, args=(endereco, authkey, float(ocioso)),
                         daemon=True).start()
        with Listener(endereco, family="AF_PIPE", authkey=authkey) as listener:
            while True:
                try:
                    conexao = listener.accept()
                except (AuthenticationError, EOFError, OSError):
                    continue
                with conexao:
                    pedido = conexao.recv()
                    self.ultimo = time.time()
                    conexao.send(self._tratar(pedido))
                if pedido.get("cmd") == "stop":
                    return

    def _vigiar(self, endereco, authkey, ocioso):
        while time.time() - self.ultimo < ocioso:
            time.sleep(1)
        with Client(endereco, family="AF_PIPE", authkey=authkey) as c:
            c.send({"cmd": "stop", "motivo": "ociosa"})
            c.recv()

    def _tratar(self, pedido):
        cmd = pedido.get("cmd")
        if cmd == "kw":
            return self._executar(pedido["nome"], pedido.get("args", []))
        if cmd == "screen":
            return dict(status="PASS", **self._tela())
        if cmd == "steps":
            return {"status": "PASS", "passos": self.diario}
        if cmd in ("ping", "stop"):
            return {"status": "PASS"}
        return {"status": "FAIL", "mensagem": "Comando desconhecido: %s" % cmd}

    def _executar(self, nome, args):
        try:
            retorno = BuiltIn().run_keyword(nome, *args)
        except Exception as erro:
            resposta = {"status": "FAIL", "mensagem": str(erro)}
        else:
            self.diario.append([nome] + list(args))
            resposta = {"status": "PASS", "retorno": None if retorno is None else str(retorno)}
        resposta.update(self._tela())
        return resposta

    def _tela(self):
        try:
            bi = BuiltIn()
            return {"tela": bi.run_keyword("Read All Screen"),
                    "cursor": list(bi.run_keyword("Get Current Position"))}
        except Exception as erro:
            return {"tela": None, "erro_tela": str(erro)}
