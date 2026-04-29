program DelphiMakerAiFmx;

uses
  System.StartUpCopy,
  System.SysUtils,
  System.Classes,
  FMX.Forms,
  FMX.Types,
  FMX.Controls,
  FMX.StdCtrls,
  FMX.Edit,
  FMX.Layouts,
  FMX.Memo,
  FMX.Controls.Presentation,
  uMakerAi.Chat.AiConnection,
  uMakerAi.Chat.Initializations;

type
  TMainForm = class(TForm)
  private
    FConn: TAiChatConnection;
    TopLayout: TLayout;
    LDriver: TLabel;
    EDriver: TEdit;
    LModel: TLabel;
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
  Caption := 'MakerAI FMX Example';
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
  TopLayout := TLayout.Create(Self);
  TopLayout.Parent := Self;
  TopLayout.Align := TAlignLayout.Top;
  TopLayout.Height := 86;
  TopLayout.Margins.Left := 12;
  TopLayout.Margins.Top := 8;
  TopLayout.Margins.Right := 12;
  TopLayout.Margins.Bottom := 6;

  LDriver := TLabel.Create(Self);
  LDriver.Parent := TopLayout;
  LDriver.Position.X := 0;
  LDriver.Position.Y := 0;
  LDriver.Text := 'Driver';

  EDriver := TEdit.Create(Self);
  EDriver.Parent := TopLayout;
  EDriver.Position.X := 0;
  EDriver.Position.Y := 24;
  EDriver.Width := 180;

  LModel := TLabel.Create(Self);
  LModel.Parent := TopLayout;
  LModel.Position.X := 196;
  LModel.Position.Y := 0;
  LModel.Text := 'Model';

  EModel := TEdit.Create(Self);
  EModel.Parent := TopLayout;
  EModel.Position.X := 196;
  EModel.Position.Y := 24;
  EModel.Width := 300;

  BtnSend := TButton.Create(Self);
  BtnSend.Parent := TopLayout;
  BtnSend.Position.X := 512;
  BtnSend.Position.Y := 24;
  BtnSend.Width := 120;
  BtnSend.Text := 'Enviar';
  BtnSend.OnClick := SendClick;

  LPrompt := TLabel.Create(Self);
  LPrompt.Parent := Self;
  LPrompt.Align := TAlignLayout.Top;
  LPrompt.Height := 24;
  LPrompt.Margins.Left := 12;
  LPrompt.Margins.Top := 2;
  LPrompt.Text := 'Prompt';

  MPrompt := TMemo.Create(Self);
  MPrompt.Parent := Self;
  MPrompt.Align := TAlignLayout.Top;
  MPrompt.Height := 190;
  MPrompt.Margins.Left := 12;
  MPrompt.Margins.Right := 12;
  MPrompt.WordWrap := True;

  LResponse := TLabel.Create(Self);
  LResponse.Parent := Self;
  LResponse.Align := TAlignLayout.Top;
  LResponse.Height := 24;
  LResponse.Margins.Left := 12;
  LResponse.Margins.Top := 6;
  LResponse.Text := 'Resposta';

  MResponse := TMemo.Create(Self);
  MResponse.Parent := Self;
  MResponse.Align := TAlignLayout.Client;
  MResponse.Margins.Left := 12;
  MResponse.Margins.Right := 12;
  MResponse.Margins.Bottom := 12;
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
  Application.CreateForm(TMainForm, MainForm);
  Application.RealCreateForms;
  Application.Run;
end.
