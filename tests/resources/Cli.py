"""Apoio: a lista de subcomandos vem do próprio parser da CLI (fonte única)."""
import os
import sys

sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", ".."))
import m3270  # noqa: E402


def subcomandos_da_cli():
    return m3270.subcomandos()
