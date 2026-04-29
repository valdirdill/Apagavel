# Exemplos

## Exemplo Delphi + MakerAI (gustavoeenriquez)

Foram adicionados exemplos prontos em:

- `exemplos/delphi-makerai-console/DelphiMakerAiConsole.dpr`
- `exemplos/delphi-makerai-vcl/DelphiMakerAiVcl.dpr`
- `exemplos/delphi-makerai-fmx/DelphiMakerAiFmx.dpr`
- `exemplos/delphi-makerai-console/README.md`
- `exemplos/delphi-makerai-vcl/README.md`
- `exemplos/delphi-makerai-fmx/README.md`

Esses exemplos usam `TAiChatConnection` (conector universal do MakerAI) e mostram como:

- selecionar `DriverName` e `Model`;
- configurar API key via variável de ambiente (`@OPENAI_API_KEY`, `@GEMINI_API_KEY`, etc.);
- enviar prompt com `AddMessageAndRun(...)` e exibir resposta no console/GUI.
