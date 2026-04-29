# Exemplos

## Exemplo Delphi + MakerAI (gustavoeenriquez)

Foi adicionado um exemplo pronto em:

- `exemplos/delphi-makerai-console/DelphiMakerAiConsole.dpr`
- `exemplos/delphi-makerai-console/README.md`

Esse exemplo usa `TAiChatConnection` (conector universal do MakerAI) e mostra como:

- selecionar `DriverName` e `Model`;
- configurar API key via variável de ambiente (`@OPENAI_API_KEY`, `@GEMINI_API_KEY`, etc.);
- enviar prompt com `AddMessageAndRun(...)` e imprimir a resposta no console.
