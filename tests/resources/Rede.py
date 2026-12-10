"""Keywords de apoio para checar sockets nos testes do projeto."""
import socket


def porta_deve_aceitar_conexao(host, porta):
    socket.create_connection((host, int(porta)), timeout=1).close()


def porta_nao_deve_aceitar_conexao(host, porta):
    try:
        socket.create_connection((host, int(porta)), timeout=1).close()
    except OSError:
        return
    raise AssertionError("%s:%s aceitou conexão, mas não deveria" % (host, porta))


def ip_local_fora_do_loopback():
    """Retorna o IP da interface de rede principal, ou '' se só houver loopback."""
    with socket.socket(socket.AF_INET, socket.SOCK_DGRAM) as s:
        try:
            s.connect(("10.255.255.255", 1))  # UDP: não envia pacote
            ip = s.getsockname()[0]
        except OSError:
            return ""
    return "" if ip.startswith("127.") else ip
