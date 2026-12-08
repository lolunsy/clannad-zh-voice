; CLANNAD 中文语音 · 重制版安装包
; 不按版本号或资源包长度拒绝安装。

#define AppRoot "F:\CLANNAD-中文语音"
#define Launcher "F:\clannd\target\zh-launcher\release\clannad-launcher.exe"

[Setup]
AppId={{A7C31E2B-6F4D-4C1A-9B20-4C4C414E4441}
AppName=CLANNAD 中文语音（重制版）
AppVersion=1.0
AppPublisher=本地语音包
DefaultDirName={#AppRoot}
DisableProgramGroupPage=yes
OutputDir={#AppRoot}\安装包\重制版
OutputBaseFilename=CLANNAD中文语音-重制版-安装
ExtraDiskSpaceRequired=1400000000
SetupIconFile=F:\clannd\tools\zh-launcher\app-icon.ico
UninstallDisplayIcon={app}\CLANNAD 中文语音.exe
Compression=none
SolidCompression=no
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
PrivilegesRequired=lowest
PrivilegesRequiredOverridesAllowed=dialog
WizardStyle=modern
CloseApplications=yes
CloseApplicationsFilter=clannad-remake.exe,CLANNAD 中文语音.exe

[Languages]
Name: "default"; MessagesFile: "compiler:Default.isl,F:\clannd\tools\zh-mod\zh-ui.isl"

[Messages]
WelcomeLabel2=安装程序会把旁边「语音」文件夹里的语音装进游戏。%n%n请把整个文件夹一起拷贝。只换安装程序时，语音文件夹不用动。

[Files]
Source: "{src}\语音\voice-*.ogg"; DestDir: "{app}\assets\audio"; Flags: external onlyifdoesntexist
Source: "{src}\语音\preview.json"; DestDir: "{app}\assets\audio"; Flags: external ignoreversion
Source: "{src}\语音\version.json"; DestDir: "{app}\assets\audio"; Flags: external ignoreversion
Source: "{src}\程序\clannad-remake.patched.exe"; DestDir: "{app}\zh-voice"; Flags: external ignoreversion skipifsourcedoesntexist
Source: "{#Launcher}"; DestDir: "{app}"; DestName: "CLANNAD 中文语音.exe"; Flags: ignoreversion
Source: "说明-重制版.txt"; DestDir: "{app}\zh-voice"; Flags: ignoreversion

[Icons]
Name: "{autodesktop}\CLANNAD 中文语音"; Filename: "{app}\CLANNAD 中文语音.exe"

[Run]
Filename: "{app}\CLANNAD 中文语音.exe"; Parameters: "--apply-remake ""{app}"""; Flags: runhidden waituntilterminated
Filename: "{app}\zh-voice\install-note.txt"; Description: "查看这次安装说明"; Flags: postinstall shellexec skipifsilent unchecked

[UninstallRun]
Filename: "{app}\CLANNAD 中文语音.exe"; Parameters: "--restore-remake ""{app}"""; Flags: runhidden waituntilterminated; RunOnceId: "restore-remake"

[Code]
function InitializeSetup: Boolean;
begin
  Result := DirExists(ExpandConstant('{src}\语音'));
  if not Result then
    MsgBox('请把「语音」文件夹和这个安装程序放在同一个目录里再运行。不要只拷贝安装程序。', mbError, MB_OK);
end;

function NextButtonClick(CurPageID: Integer): Boolean;
var
  Dir: String;
begin
  Result := True;
  if CurPageID <> wpSelectDir then Exit;
  Dir := WizardForm.DirEdit.Text;
  if FileExists(AddBackslash(Dir) + 'SiglusEngine_Steam.exe') then
  begin
    MsgBox('这是 Steam 原版目录。请改用「CLANNAD中文语音-原版-安装」。', mbError, MB_OK);
    Result := False;
    Exit;
  end;
  if not FileExists(AddBackslash(Dir) + 'clannad-remake.exe') then
  begin
    MsgBox('这个目录里没有 clannad-remake.exe。请选择重制版所在的文件夹。', mbError, MB_OK);
    Result := False;
  end;
end;
