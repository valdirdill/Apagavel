# Exemplo Delphi VCL + MakerAI

Exemplo visual com **VCL** (form criado por código, sem `.dfm`) para usar MakerAI com `TAiChatConnection`.

## Arquivo

- `DelphiMakerAiVcl.dpr`

## O que a tela possui

- Campo `Driver` (ex.: `OpenAi`, `Gemini`, `Ollama`)
- Campo `Model` (ex.: `gpt-4o-mini`, `gemini-2.5-flash`, `gemma3:4b`)
- Memo de prompt
- Memo de resposta
- Botão **Enviar**

## Fluxo do exemplo

1. Configura `FConn.DriverName` e `FConn.Model`.
2. Define `FConn.Params.Values['ApiKey']` automaticamente para drivers com chave.
3. Chama `FConn.AddMessageAndRun(Trim(MPrompt.Text), 'user', [])`.
4. Mostra a resposta no memo.

## API keys por variável de ambiente

Exemplo no Windows PowerShell:

```powershell
$env:OPENAI_API_KEY="sua_chave"
$env:GEMINI_API_KEY="sua_chave"
```

## Observação

Para `Ollama`, não é necessário API key, mas o serviço local deve estar ativo.
