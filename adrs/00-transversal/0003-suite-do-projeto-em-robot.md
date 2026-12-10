# 0003: Suíte de testes do projeto em Robot Framework

**Status:** Proposto · **Data:** 2026-12-09 · **Épico:** Transversal

## Contexto
O projeto segue TDD. Precisamos testar o simulador, a CLI, a sessão e a suíte de exemplo. O público (analistas de teste do banco) já conhece Robot, e o ambiente restringe dependências.

## Decisão
**Toda** a suíte do projeto é escrita em Robot Framework, em `tests/`, contra o simulador local. A CLI é testada como caixa-preta via `Library Process`. Sem pytest.

## Alternativas consideradas
- **pytest:** ótimo para testes unitários, mas é mais uma dependência e mais uma linguagem de teste para o time manter.
- **pytest para as partes internas + Robot para aceitação:** duas ferramentas sem necessidade comprovada. Se um caso exigir teste unitário fino (ex.: parsing do protocolo TN3270), reavaliar com um ADR novo.

## Consequências
- Uma ferramenta só. Os testes do projeto também servem de exemplo de Robot para o time.
- Os critérios de aceite das histórias viram nomes de casos de teste diretamente.
- Testar detalhes internos (bytes do protocolo) fica menos ergonômico. Isso é mitigado testando pelo comportamento observável (a Mainframe3270 lendo a tela).
