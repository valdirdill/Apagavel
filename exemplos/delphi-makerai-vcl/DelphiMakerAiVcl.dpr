program DelphiMakerAiVcl;

{$APPTYPE GUI}

uses
  Winapi.Windows,
  System.SysUtils,
  System.Classes,
  Vcl.Forms,
  Vcl.Controls,
  Vcl.StdCtrls,
  Vcl.ExtCtrls,
  uMakerAi.Chat.AiConnection,
  uMakerAi.Chat.Initializations;

type
  TMainForm = class(TForm)
  private
    FConn: TAiChatConnection;
    PTop: TPanel;
    LDriver: TLabel;
    LModel: TLabel;
    EDriver: TEdit;
    EModel: TEdit;
    BtnSend: TButton;
    LPrompt: TLabel;
    MPrompt: TMemo;
    LResponse: TLabel;
    MResponse: TMemo;

    function GetApiKeyToken(const ADriverName: string): string;
    procedure BuildUI;
    procedure SendClick(Sender: TObject);
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
  end;

{ TMainForm }

constructor TMainForm.Create(AOwner: TComponent);
begin
  inherited CreateNew(AOwner);
  Caption := 'MakerAI VCL Example';
  Position := poScreenCenter;
  Width := 980;
  Height := 680;

  BuildUI;

  FConn := TAiChatConnection.Create(Self);
  EDriver.Text := 'OpenAi';
  EModel.Text := 'gpt-4o-mini';
  MPrompt.Lines.Text := 'Explique em linguagem simples o que é RAG.';
end;

destructor TMainForm.Destroy;
begin
  inherited;
end;

procedure TMainForm.BuildUI;
begin
  Font.Name := 'Segoe UI';
  Font.Size := 10;

  PTop := TPanel.Create(Self);
  PTop.Parent := Self;
  PTop.Align := alTop;
  PTop.Height := 88;
  PTop.BevelOuter := bvNone;
  PTop.Padding.Left := 12;
  PTop.Padding.Top := 10;
  PTop.Padding.Right := 12;
  PTop.Padding.Bottom := 8;

  LDriver := TLabel.Create(Self);
  LDriver.Parent := PTop;
  LDriver.Caption := 'Driver';
  LDriver.Left := 12;
  LDriver.Top := 8;

  EDriver := TEdit.Create(Self);
  EDriver.Parent := PTop;
  EDriver.Left := 12;
  EDriver.Top := 28;
  EDriver.Width := 180;

  LModel := TLabel.Create(Self);
  LModel.Parent := PTop;
  LModel.Caption := 'Model';
  LModel.Left := 208;
  LModel.Top := 8;

  EModel := TEdit.Create(Self);
  EModel.Parent := PTop;
  EModel.Left := 208;
  EModel.Top := 28;
  EModel.Width := 280;

  BtnSend := TButton.Create(Self);
  BtnSend.Parent := PTop;
  BtnSend.Caption := 'Enviar';
  BtnSend.Left := 504;
  BtnSend.Top := 26;
  BtnSend.Width := 120;
  BtnSend.Height := 30;
  BtnSend.OnClick := SendClick;

  LPrompt := TLabel.Create(Self);
  LPrompt.Parent := Self;
  LPrompt.Align := alTop;
  LPrompt.Caption := 'Prompt';
  LPrompt.Height := 22;
  LPrompt.Margins.Left := 12;
  LPrompt.Margins.Top := 4;

  MPrompt := TMemo.Create(Self);
  MPrompt.Parent := Self;
  MPrompt.Align := alTop;
  MPrompt.Height := 190;
  MPrompt.ScrollBars := ssVertical;
  MPrompt.WordWrap := True;

  LResponse := TLabel.Create(Self);
  LResponse.Parent := Self;
  LResponse.Align := alTop;
  LResponse.Caption := 'Resposta';
  LResponse.Height := 22;
  LResponse.Margins.Left := 12;
  LResponse.Margins.Top := 8;

  MResponse := TMemo.Create(Self);
  MResponse.Parent := Self;
  MResponse.Align := alClient;
  MResponse.ScrollBars := ssVertical;
  MResponse.WordWrap := True;
  MResponse.ReadOnly := True;
end;

function TMainForm.GetApiKeyToken(const ADriverName: string): string;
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

procedure TMainForm.SendClick(Sender: TObject);
var
  DriverName: string;
  ModelName: string;
  ApiToken: string;
  ResponseText: string;
begin
  DriverName := Trim(EDriver.Text);
  ModelName := Trim(EModel.Text);

  if DriverName = '' then
    raise Exception.Create('Informe o Driver (ex.: OpenAi, Gemini, Ollama).');

  if ModelName = '' then
    raise Exception.Create('Informe o Model (ex.: gpt-4o-mini, gemini-2.5-flash).');

  BtnSend.Enabled := False;
  Screen.Cursor := crHourGlass;

  try
    FConn.DriverName := DriverName;
    FConn.Model := ModelName;
    FConn.Params.Values['Asynchronous'] := 'False';
    FConn.Params.Values['Max_Tokens'] := '1200';

    ApiToken := GetApiKeyToken(DriverName);
    if ApiToken <> '' then
      FConn.Params.Values['ApiKey'] := ApiToken;

    ResponseText := FConn.AddMessageAndRun(Trim(MPrompt.Text), 'user', []);
    MResponse.Lines.Text := ResponseText;
  except
    on E: Exception do
      MResponse.Lines.Text := 'Erro: ' + E.Message;
  end;

  Screen.Cursor := crDefault;
  BtnSend.Enabled := True;
end;

var
  MainForm: TMainForm;

begin
  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  MainForm := TMainForm.Create(nil);
  Application.MainForm := MainForm;
  Application.Run;
end.
