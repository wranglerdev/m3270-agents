"""python -m simulador [--port N]: sobe o simulador em 127.0.0.1 (nunca em outra interface)."""
import argparse

from simulador.app import App
from simulador.host3270 import servir


def main():
    parser = argparse.ArgumentParser(prog="python -m simulador", description=__doc__)
    parser.add_argument("--port", type=int, default=3270, help="porta TCP (padrão: 3270)")
    porta = parser.parse_args().port
    with servir(App, "127.0.0.1", porta) as servidor:
        print("Simulador 3270 em 127.0.0.1:%d (Ctrl+C para sair)" % porta, flush=True)
        try:
            servidor.serve_forever()
        except KeyboardInterrupt:
            pass


if __name__ == "__main__":
    main()
