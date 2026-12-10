# 0007: Named pipe entre CLI e sessão

**Status:** Proposto · **Data:** 2026-12-09 · **Épico:** E3 · **Validação:** E0-H4

## Contexto
A CLI `m3270` (processo curto, um por comando) precisa falar com a sessão Robot viva (processo longo). Estações de banco costumam alertar ou bloquear processos que abrem portas TCP, mesmo locais.

## Decisão
Usar `multiprocessing.connection` (stdlib) sobre **named pipe do Windows**: `\\.\pipe\m3270-<usuário>`. A `authkey` é aleatória, gerada no `start` e gravada em `.m3270/` (fora do git). Uma sessão por usuário.

## Alternativas consideradas
- **Socket TCP em `127.0.0.1`:** simples, mas é porta aberta, com risco de firewall/EDR.
- **Arquivos de comando/resposta numa pasta (polling):** sem rede, mas com problemas de concorrência e latência, e mais código.
- **stdin/stdout de um processo filho:** a CLI é efêmera e não consegue manter o processo filho entre chamadas.

## Consequências
- Sem porta de rede. Autenticação embutida via `authkey`.
- Só Windows, o que está alinhado com o escopo (Linux descartado).
- Uma sessão por usuário por vez, por design (KISS).
