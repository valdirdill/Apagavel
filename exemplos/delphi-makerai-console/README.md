# Exemplo Delphi (Console) usando MakerAI

Este exemplo mostra como usar o **MakerAI** do repositório `gustavoeenriquez/MakerAi` em um app Delphi de console com `TAiChatConnection`.

## Arquivo principal

- `DelphiMakerAiConsole.dpr`

## Pré-requisitos

1. Clonar e instalar o MakerAI:
   - https://github.com/gustavoeenriquez/MakerAi
2. Compilar os pacotes na ordem indicada no README oficial do MakerAI.
3. Adicionar os paths `Source/*` do MakerAI em **Tools > Options > Language > Delphi > Library**.

## Como funciona

O exemplo usa:

- `uMakerAi.Chat.AiConnection`
- `uMakerAi.Chat.Initializations`

Fluxo:

1. Define `DriverName` (ex.: `OpenAi`, `Gemini`, `Ollama`).
2. Define `Model`.
3. Injeta `ApiKey` via `Conn.Params.Values['ApiKey'] := '@VARIAVEL'` quando necessário.
4. Executa `Conn.AddMessageAndRun(Prompt, 'user', [])`.

## API Keys

Exemplo para OpenAI (Linux/macOS):

```bash
export OPENAI_API_KEY="sua_chave"
```

Exemplo para OpenAI (Windows PowerShell):

```powershell
$env:OPENAI_API_KEY="sua_chave"
```

## Execução

Sintaxe:

```text
DelphiMakerAiConsole.exe [Driver] [Modelo] [Prompt...]
```

Exemplos:

```text
DelphiMakerAiConsole.exe OpenAi gpt-4o-mini "Explique o que é RAG em 5 linhas."
DelphiMakerAiConsole.exe Gemini gemini-2.5-flash "Crie um resumo sobre Delphi e IA."
DelphiMakerAiConsole.exe Ollama gemma3:4b "Liste 3 usos de IA local."
```

Se nenhum parâmetro for informado, o exemplo usa:

- Driver: `OpenAi`
- Modelo: `gpt-4o-mini`
- Prompt padrão em português
