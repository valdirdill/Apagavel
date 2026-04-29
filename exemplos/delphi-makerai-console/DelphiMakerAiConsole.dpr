program DelphiMakerAiConsole;

{$APPTYPE CONSOLE}

uses
  System.SysUtils,
  uMakerAi.Chat.AiConnection,
  uMakerAi.Chat.Initializations;

function GetApiKeyToken(const ADriverName: string): string;
begin
  if SameText(ADriverName, 'OpenAi') then
    Result := '@OPENAI_API_KEY'
  else if SameText(ADriverName, 'Gemini') then
    Result := '@GEMINI_API_KEY'
  else if SameText(ADriverName, 'Claude') then
    Result := '@CLAUDE_API_KEY'
  else if SameText(ADriverName, 'Groq') then
    Result := '@GROQ_API_KEY'
  else if SameText(ADriverName, 'DeepSeek') then
    Result := '@DEEPSEEK_API_KEY'
  else if SameText(ADriverName, 'Kimi') then
    Result := '@KIMI_API_KEY'
  else if SameText(ADriverName, 'Grok') then
    Result := '@GROK_API_KEY'
  else if SameText(ADriverName, 'Mistral') then
    Result := '@MISTRAL_API_KEY'
  else if SameText(ADriverName, 'Cohere') then
    Result := '@COHERE_API_KEY'
  else
    Result := '';
end;

function GetPrompt(const AStartIndex: Integer): string;
var
  I: Integer;
begin
  Result := '';
  for I := AStartIndex to ParamCount do
  begin
    if Result <> '' then
      Result := Result + ' ';
    Result := Result + ParamStr(I);
  end;

  if Trim(Result) = '' then
    Result := 'Explique em 3 linhas o que é o MakerAI para Delphi.';
end;

function BuildProviderHint(const ADriverName: string): string;
begin
  if SameText(ADriverName, 'OpenAi') then
    Result := 'Configure OPENAI_API_KEY no ambiente.'
  else if SameText(ADriverName, 'Gemini') then
    Result := 'Configure GEMINI_API_KEY no ambiente.'
  else if SameText(ADriverName, 'Claude') then
    Result := 'Configure CLAUDE_API_KEY no ambiente.'
  else if SameText(ADriverName, 'Ollama') then
    Result := 'Certifique-se de que o Ollama local está ativo (ex.: http://localhost:11434).'
  else
    Result := 'Verifique API key e parâmetros do driver selecionado.';
end;

function RunPrompt(const ADriverName, AModel, APrompt: string): string;
var
  Conn: TAiChatConnection;
  ApiToken: string;
begin
  Conn := TAiChatConnection.Create(nil);
  try
    Conn.DriverName := ADriverName;
    Conn.Model := AModel;

    ApiToken := GetApiKeyToken(ADriverName);
    if ApiToken <> '' then
      Conn.Params.Values['ApiKey'] := ApiToken;

    Conn.Params.Values['Asynchronous'] := 'False';
    Conn.Params.Values['Max_Tokens'] := '1200';

    Result := Conn.AddMessageAndRun(APrompt, 'user', []);
  finally
    Conn.Free;
  end;
end;

var
  Prompt: string;
  DriverName: string;
  ModelName: string;
  Response: string;

begin
  try
    if ParamCount >= 1 then
      DriverName := ParamStr(1)
    else
      DriverName := 'OpenAi';

    if ParamCount >= 2 then
      ModelName := ParamStr(2)
    else if SameText(DriverName, 'OpenAi') then
      ModelName := 'gpt-4o-mini'
    else if SameText(DriverName, 'Gemini') then
      ModelName := 'gemini-2.5-flash'
    else if SameText(DriverName, 'Claude') then
      ModelName := 'claude-sonnet-4-6'
    else if SameText(DriverName, 'Ollama') then
      ModelName := 'gemma3:4b'
    else
      ModelName := 'gpt-4o-mini';

    Prompt := GetPrompt(3);

    Writeln('MakerAI Delphi Console Example');
    Writeln('Driver: ', DriverName);
    Writeln('Model : ', ModelName);
    Writeln;

    Response := RunPrompt(DriverName, ModelName, Prompt);

    Writeln('Pergunta:');
    Writeln(Prompt);
    Writeln;
    Writeln('Resposta:');
    Writeln(Response);
  except
    on E: Exception do
    begin
      Writeln('Erro ao executar o exemplo: ', E.Message);
      Writeln(BuildProviderHint(DriverName));
      Halt(1);
    end;
  end;
end.
