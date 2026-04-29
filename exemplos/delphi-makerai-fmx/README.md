# Exemplo Delphi FMX + MakerAI

Este exemplo cria uma interface FMX (por código) com:

- campo de `Driver`
- campo de `Model`
- memo de prompt
- memo de resposta
- botão **Enviar**

Arquivo principal:

- `DelphiMakerAiFmx.dpr`

## Observações FMX

- O form é criado por código com `CreateNew`.
- A chamada a `Application.RealCreateForms` garante criação imediata antes do loop principal.

## Uso

1. Configure a variável de ambiente da API key (ex.: `OPENAI_API_KEY`).
2. Abra `DelphiMakerAiFmx.dpr` no Delphi.
3. Compile e execute.
4. Informe Driver/Model e clique em **Enviar**.

Exemplos de Driver/Model:

- `OpenAi` + `gpt-4o-mini`
- `Gemini` + `gemini-2.5-flash`
- `Ollama` + `gemma3:4b` (sem API key)
