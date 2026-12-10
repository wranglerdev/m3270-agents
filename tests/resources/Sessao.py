"""Apoio para testes de segurança da sessão: fala com o pipe usando uma authkey errada."""
import os
import sys
from multiprocessing.connection import AuthenticationError, Client

sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", ".."))
import m3270  # noqa: E402


def cliente_com_authkey_errada_deve_ser_recusado(pasta):
    try:
        with Client(m3270.endereco_pipe(pasta), family="AF_PIPE", authkey=b"errada") as c:
            c.send({"cmd": "steps"})
            c.recv()
    except (AuthenticationError, EOFError, OSError):
        return
    raise AssertionError("Cliente com authkey errada foi aceito")
