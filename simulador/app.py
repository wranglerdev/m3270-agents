"""Aplicação fake do simulador: telas e regras. Sem protocolo (ver host3270.py).

Coordenadas 1-based (linha, coluna), como aparecem para quem olha a tela.
Dados e credenciais são fictícios e públicos: só existem para testes.
"""
from collections import namedtuple

from simulador.host3270 import (ATR_INTENSO, ATR_NUMERICO, ATR_OCULTO, ATR_PROTEGIDO,
                                endereco, montar_tela)

Texto = namedtuple("Texto", "linha coluna texto")
Campo = namedtuple("Campo", "nome linha coluna tamanho oculto")

USUARIO, SENHA = "TESTE01", "SENHA01"
CONTAS = {("0001", "1234567"): ("MARIA DA SILVA TESTE", "1.234,56")}


def campo(nome, linha, coluna, tamanho, oculto=False):
    return Campo(nome, linha, coluna, tamanho, oculto)


def cabecalho(titulo):
    return [Texto(1, 2, "SIM3270"), Texto(1, 25, titulo),
            Texto(23, 2, "ENTER=CONFIRMAR  PF3=VOLTAR  CLEAR=LIMPAR")]


TELAS = {
    "LOGIN": (
        cabecalho("SISTEMA DE TESTES - LOGIN") + [
            Texto(10, 10, "USUARIO:"), Texto(11, 10, "SENHA..:")],
        [campo("usuario", 10, 20, 8), campo("senha", 11, 20, 8, oculto=True)],
    ),
    "MENU": (
        cabecalho("MENU PRINCIPAL") + [
            Texto(5, 10, "1 - CONSULTAR CONTA"), Texto(20, 2, "OPCAO ==>")],
        [campo("opcao", 20, 13, 1)],
    ),
    "CONSULTA": (
        cabecalho("CONSULTA DE CONTA") + [
            Texto(8, 10, "AGENCIA:"), Texto(9, 10, "CONTA..:")],
        [campo("agencia", 8, 20, 4), campo("conta", 9, 20, 7)],
    ),
}


class App:
    """Estado de uma conexão: tela atual, valores dos campos e mensagem da linha 24."""

    def __init__(self):
        self.ir_para("LOGIN")

    def ir_para(self, tela, mensagem="", valores=None, extras=None):
        self.estado = tela
        self.mensagem = mensagem
        self.valores = valores or {}
        self.extras = extras or []

    def tela(self):
        textos, campos = TELAS[self.estado]
        elementos = [(t.linha, t.coluna, t.texto, ATR_PROTEGIDO) for t in textos + self.extras]
        for c in campos:
            atributo = ATR_OCULTO if c.oculto else 0
            valor = "" if c.oculto else self.valores.get(c.nome, "")
            elementos.append((c.linha, c.coluna, valor, atributo))
            # Atributo de parada (protegido + numérico = autoskip) logo após o campo.
            elementos.append((c.linha, c.coluna + c.tamanho + 1, "", ATR_PROTEGIDO | ATR_NUMERICO))
        if self.mensagem:
            elementos.append((24, 2, self.mensagem, ATR_PROTEGIDO | ATR_INTENSO))
        return montar_tela(elementos, cursor=(campos[0].linha, campos[0].coluna))

    def tratar(self, aid, campos_por_endereco):
        _, campos = TELAS[self.estado]
        valores = {c.nome: campos_por_endereco.get(endereco(c.linha, c.coluna), "")
                   for c in campos}
        if aid == "CLEAR":
            self.ir_para(self.estado)
        elif aid == "PF3":
            self.ir_para({"MENU": "LOGIN", "CONSULTA": "MENU"}.get(self.estado, self.estado))
        elif aid == "ENTER":
            getattr(self, "enter_" + self.estado.lower())(valores)
        else:
            self.ir_para(self.estado, "TECLA INVALIDA", valores)

    def enter_login(self, v):
        if (v["usuario"], v["senha"]) == (USUARIO, SENHA):
            self.ir_para("MENU")
        else:
            self.ir_para("LOGIN", "USUARIO OU SENHA INVALIDOS", {"usuario": v["usuario"]})

    def enter_menu(self, v):
        destinos = {"1": "CONSULTA"}
        if v["opcao"] in destinos:
            self.ir_para(destinos[v["opcao"]])
        else:
            self.ir_para("MENU", "OPCAO INVALIDA")

    def enter_consulta(self, v):
        conta = CONTAS.get((v["agencia"], v["conta"]))
        if conta is None:
            self.ir_para("CONSULTA", "CONTA NAO ENCONTRADA", v)
        else:
            titular, saldo = conta
            self.ir_para("CONSULTA", "", v, [Texto(12, 10, "TITULAR: " + titular),
                                              Texto(13, 10, "SALDO..: " + saldo)])
