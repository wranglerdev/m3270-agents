# Suítes de negócio

Testes das aplicações 3270, criados pelo agente (fluxo do E4) ou pelo time. `consulta_conta.robot` é a **referência**: novas suítes seguem as mesmas convenções ([E2](../specs/arquivo/v1/E2-suite-exemplo.md)).

```bash
set HML_USUARIO=...   &   set HML_SENHA=...      # o analista define; nunca em arquivo
set PATH=%CD%\tools\wc3270;%PATH%                 # ws3270/wc3270 no PATH
.venv\Scripts\python -m robot --outputdir results --exclude altera-dados suites
```

Contra o simulador (`python -m simulador`), use as credenciais fictícias `TESTE01`/`SENHA01`. Para homologação: `--variable HOST:L:<host> --variable PORTA:<porta>`. Para ver a tela: `--variable VISIVEL:True`.

Estrutura:
- `resources/ambiente.resource`: conexão, credenciais, import da Mainframe3270.
- `resources/telas/<tela>.resource`: coordenadas e keywords de negócio de **uma** tela.
- `<cenario>.robot`: só keywords de negócio; nenhuma coordenada.
