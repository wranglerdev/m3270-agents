"""Gera os dados da referência do site: keywords da Mainframe3270 (libdoc) e help da CLI m3270.

Uso: python docs/scripts/gerar_referencia.py [pasta_de_saida]   (padrão: docs/src/data)
Falha (código != 0) se qualquer geração falhar: o build da documentação não pode seguir sem ela.
"""
import json
import os
import subprocess
import sys

RAIZ = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
sys.path.insert(0, RAIZ)
import m3270  # noqa: E402  (só stdlib; a lista de subcomandos vem do parser)


def ajuda(*args):
    ambiente = dict(os.environ, PYTHONIOENCODING="utf-8")
    r = subprocess.run([sys.executable, os.path.join(RAIZ, "m3270.py")] + list(args) + ["--help"],
                       check=True, capture_output=True, encoding="utf-8", env=ambiente)
    return r.stdout


def main(saida):
    os.makedirs(saida, exist_ok=True)
    subprocess.run([sys.executable, "-m", "robot.libdoc", "--specdocformat", "HTML", "Mainframe3270",
                    os.path.join(saida, "mainframe3270.json")], check=True)
    cli = {"m3270": ajuda()}
    cli.update({cmd: ajuda(cmd) for cmd in m3270.subcomandos()})
    with open(os.path.join(saida, "cli.json"), "w", encoding="utf-8") as f:
        json.dump(cli, f, ensure_ascii=False, indent=2)


if __name__ == "__main__":
    main(sys.argv[1] if len(sys.argv) > 1 else os.path.join(RAIZ, "docs", "src", "data"))
