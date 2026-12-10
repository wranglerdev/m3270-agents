"""Protocolo TN3270 mínimo: negociação Telnet, escrita de telas e leitura de AID/campos.

Só protocolo. Telas e regras ficam em app.py (ADR-0005).
Escopo: TERMINAL-TYPE, BINARY e EOR, sem TN3270E; modelo 3278-2 (24x80).
"""
import socketserver

ROWS, COLS = 24, 80
CODEPAGE = "cp037"

# Telnet
IAC, DONT, DO, WONT, WILL, SB, SE, EOR = 255, 254, 253, 252, 251, 250, 240, 239
OPT_BINARY, OPT_TTYPE, OPT_EOR = 0, 24, 25
OPCOES = (OPT_BINARY, OPT_EOR)
TTYPE_IS, TTYPE_SEND = 0, 1

# 3270
CMD_ERASE_WRITE = 0xF5
WCC_RESET_E_DESBLOQUEIA = 0xC3
ORD_SF, ORD_SBA, ORD_IC = 0x1D, 0x11, 0x13
ATR_PROTEGIDO, ATR_NUMERICO, ATR_INTENSO, ATR_OCULTO = 0x20, 0x10, 0x08, 0x0C

AIDS = {0x7D: "ENTER", 0x6D: "CLEAR", 0x6C: "PA1", 0x6E: "PA2", 0x6B: "PA3"}
AIDS.update({b: "PF%d" % (i + 1) for i, b in enumerate(
    [0xF1, 0xF2, 0xF3, 0xF4, 0xF5, 0xF6, 0xF7, 0xF8, 0xF9, 0x7A, 0x7B, 0x7C,
     0xC1, 0xC2, 0xC3, 0xC4, 0xC5, 0xC6, 0xC7, 0xC8, 0xC9, 0x4A, 0x4B, 0x4C])})

# Tabela de 6 bits usada em endereços de 12 bits e em bytes de atributo.
TABELA = bytes([
    0x40, 0xC1, 0xC2, 0xC3, 0xC4, 0xC5, 0xC6, 0xC7, 0xC8, 0xC9, 0x4A, 0x4B, 0x4C, 0x4D, 0x4E, 0x4F,
    0x50, 0xD1, 0xD2, 0xD3, 0xD4, 0xD5, 0xD6, 0xD7, 0xD8, 0xD9, 0x5A, 0x5B, 0x5C, 0x5D, 0x5E, 0x5F,
    0x60, 0x61, 0xE2, 0xE3, 0xE4, 0xE5, 0xE6, 0xE7, 0xE8, 0xE9, 0x6A, 0x6B, 0x6C, 0x6D, 0x6E, 0x6F,
    0xF0, 0xF1, 0xF2, 0xF3, 0xF4, 0xF5, 0xF6, 0xF7, 0xF8, 0xF9, 0x7A, 0x7B, 0x7C, 0x7D, 0x7E, 0x7F,
])


def endereco(linha, coluna):
    """Posição 1-based → endereço do buffer (0-based)."""
    return ((linha - 1) * COLS + coluna - 1) % (ROWS * COLS)


def codificar_endereco(addr):
    return bytes([TABELA[(addr >> 6) & 0x3F], TABELA[addr & 0x3F]])


def decodificar_endereco(b1, b2):
    if b1 & 0xC0 == 0:  # 14 bits
        return ((b1 & 0x3F) << 8) | b2
    return ((b1 & 0x3F) << 6) | (b2 & 0x3F)


def montar_tela(elementos, cursor=None):
    """Monta um Erase/Write.

    elementos: tuplas (linha, coluna, texto, atributo), 1-based. O byte de atributo
    ocupa a coluna anterior; o campo termina no próximo atributo.
    cursor: (linha, coluna) para o IC.
    """
    out = bytearray([CMD_ERASE_WRITE, WCC_RESET_E_DESBLOQUEIA])
    for linha, coluna, texto, atributo in elementos:
        out += bytes([ORD_SBA]) + codificar_endereco((endereco(linha, coluna) - 1) % (ROWS * COLS))
        out += bytes([ORD_SF, TABELA[atributo & 0x3F]])
        out += texto.encode(CODEPAGE)
    if cursor:
        out += bytes([ORD_SBA]) + codificar_endereco(endereco(*cursor)) + bytes([ORD_IC])
    return bytes(out)


def ler_entrada(registro):
    """Registro de entrada → (aid, {endereço_do_campo: texto})."""
    if not registro:
        return None, {}
    aid = AIDS.get(registro[0], "AID_%02X" % registro[0])
    campos = {}
    partes = registro[3:].split(bytes([ORD_SBA]))
    for parte in partes[1:]:
        if len(parte) >= 2:
            addr = decodificar_endereco(parte[0], parte[1])
            campos[addr] = parte[2:].replace(b"\x00", b"").decode(CODEPAGE).rstrip()
    return aid, campos


class ConexaoTelnet:
    """Lê registros 3270 (terminados por IAC EOR) e trata a negociação Telnet."""

    def __init__(self, sock):
        self.sock = sock
        self.buffer = b""
        self.ttype = None

    def enviar(self, dados):
        self.sock.sendall(dados)

    def enviar_registro(self, dados):
        self.enviar(dados.replace(bytes([IAC]), bytes([IAC, IAC])) + bytes([IAC, EOR]))

    def _byte(self):
        if not self.buffer:
            self.buffer = self.sock.recv(4096)
            if not self.buffer:
                raise ConnectionError("cliente desconectou")
        b, self.buffer = self.buffer[0], self.buffer[1:]
        return b

    def _responder(self, comando, opcao):
        if comando in (WILL, WONT, DO, DONT) and opcao not in OPCOES + (OPT_TTYPE,):
            recusa = {WILL: DONT, DO: WONT}.get(comando)
            if recusa:
                self.enviar(bytes([IAC, recusa, opcao]))

    def _subnegociacao(self):
        dados = bytearray()
        while True:
            b = self._byte()
            if b == IAC:
                b = self._byte()
                if b == SE:
                    break
            dados.append(b)
        if dados[:2] == bytes([OPT_TTYPE, TTYPE_IS]):
            self.ttype = dados[2:].decode("ascii", "replace")

    def ler_registro(self):
        """Retorna o próximo registro de dados 3270, tratando comandos Telnet no caminho."""
        registro = bytearray()
        while True:
            b = self._byte()
            if b != IAC:
                registro.append(b)
                continue
            cmd = self._byte()
            if cmd == IAC:
                registro.append(IAC)
            elif cmd == EOR:
                return bytes(registro)
            elif cmd == SB:
                self._subnegociacao()
            elif cmd in (WILL, WONT, DO, DONT):
                self._responder(cmd, self._byte())

    def negociar(self):
        self.enviar(bytes([IAC, DO, OPT_TTYPE]))
        while self.ttype is None:
            b = self._byte()
            if b != IAC:
                continue
            cmd = self._byte()
            if cmd == SB:
                self._subnegociacao()
            elif cmd in (WILL, WONT, DO, DONT):
                opcao = self._byte()
                if cmd == WILL and opcao == OPT_TTYPE:
                    self.enviar(bytes([IAC, SB, OPT_TTYPE, TTYPE_SEND, IAC, SE]))
                elif cmd == WONT and opcao == OPT_TTYPE:
                    raise ConnectionError("cliente recusou TERMINAL-TYPE")
                else:
                    self._responder(cmd, opcao)
        for opcao in OPCOES:
            self.enviar(bytes([IAC, DO, opcao, IAC, WILL, opcao]))


def servir(fabrica_app, host="127.0.0.1", porta=3270):
    """Sobe o servidor. fabrica_app() cria uma aplicação nova por conexão.

    A aplicação precisa de: tela() -> bytes (Erase/Write) e tratar(aid, campos).
    """

    class Handler(socketserver.BaseRequestHandler):
        def handle(self):
            conexao = ConexaoTelnet(self.request)
            app = fabrica_app()
            try:
                conexao.negociar()
                while True:
                    conexao.enviar_registro(app.tela())
                    aid, campos = ler_entrada(conexao.ler_registro())
                    if aid is None:
                        continue
                    if app.tratar(aid, campos) is False:
                        return
            except (ConnectionError, OSError):
                return

    class Servidor(socketserver.ThreadingTCPServer):
        allow_reuse_address = False
        daemon_threads = True

    return Servidor((host, porta), Handler)
