; CLANNAD 中文语音 · 重制版安装包
; 不按版本号或资源包长度拒绝安装。

#ifndef Launcher
#define Launcher "..\launcher\target\release\clannad-launcher.exe"
#endif

[Setup]
AppId={{A7C31E2B-6F4D-4C1A-9B20-4C4C414E4441}
AppName=CLANNAD 中文语音（重制版）
AppVersion=1.0.2
AppPublisher=本地语音包
DefaultDirName={autopf}\CLANNAD-remake
DisableProgramGroupPage=yes
OutputDir=Output
OutputBaseFilename=CLANNAD中文语音-重制版-安装
ExtraDiskSpaceRequired=1400000000
SetupIconFile=..\launcher\app-icon.ico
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
SetupMutex=CLANNADZhVoiceRemakeSetup

[Languages]
Name: "default"; MessagesFile: "compiler:Default.isl,zh-ui.isl"

[Messages]
WelcomeLabel2=安装程序会把旁边「语音」文件夹里的语音装进游戏。%n%n游戏内热切换需要同目录「程序」里的匹配补丁。没有补丁时，仍可通过桌面启动器在进游戏前选语言。

[Files]
Source: "{src}\语音\voice-*.ogg"; DestDir: "{app}\assets\audio"; Flags: external ignoreversion
Source: "{src}\语音\preview.json"; DestDir: "{app}\assets\audio"; Flags: external ignoreversion
Source: "{src}\语音\version.json"; DestDir: "{app}\assets\audio"; Flags: external ignoreversion
Source: "{src}\程序\clannad-remake.patched.exe"; DestDir: "{app}\zh-voice"; Flags: external ignoreversion skipifsourcedoesntexist
Source: "{#Launcher}"; DestDir: "{app}"; DestName: "CLANNAD 中文语音.exe"; Flags: ignoreversion
Source: "说明-重制版.txt"; DestDir: "{app}\zh-voice"; Flags: ignoreversion
Source: "..\LICENSE"; DestDir: "{app}\zh-voice\licenses"; DestName: "MIT-lolunsy.txt"; Flags: ignoreversion
Source: "..\THIRD_PARTY_NOTICES.md"; DestDir: "{app}\zh-voice\licenses"; Flags: ignoreversion
Source: "licenses\*.txt"; DestDir: "{app}\zh-voice\licenses"; Flags: ignoreversion

[Icons]
Name: "{autodesktop}\CLANNAD 中文语音"; Filename: "{app}\CLANNAD 中文语音.exe"

[Run]
Filename: "{app}\zh-voice\install-note.txt"; Description: "查看这次安装说明"; Flags: postinstall shellexec skipifsilent unchecked

[Code]
function InitializeSetup: Boolean;
var
  Found: TFindRec;
begin
  Result := FindFirst(ExpandConstant('{src}\语音\voice-*.ogg'), Found);
  if Result then
    FindClose(Found)
  else
    MsgBox('请把「语音」文件夹和这个安装程序放在同一个目录里再运行。不要只拷贝安装程序。', mbError, MB_OK);
end;

procedure CurStepChanged(CurStep: TSetupStep);
var
  Code: Integer;
  AppDir: String;
begin
  if CurStep <> ssPostInstall then Exit;
  AppDir := ExpandConstant('{app}');
  if (not Exec(AppDir + '\CLANNAD 中文语音.exe', '--apply-remake "' + AppDir + '"', AppDir, SW_HIDE, ewWaitUntilTerminated, Code)) or (Code <> 0) then
    SuppressibleMsgBox('语音已复制，但游戏内切换补丁未能启用。请查看 zh-voice\install-note.txt。', mbError, MB_OK, IDOK);
end;

procedure CurUninstallStepChanged(CurUninstallStep: TUninstallStep);
var
  Code: Integer;
  AppDir: String;
begin
  if CurUninstallStep <> usUninstall then Exit;
  AppDir := ExpandConstant('{app}');
  if not FileExists(AppDir + '\clannad-remake.exe.official') then Exit;
  if (not Exec(AppDir + '\CLANNAD 中文语音.exe', '--restore-remake "' + AppDir + '"', AppDir, SW_HIDE, ewWaitUntilTerminated, Code)) or (Code <> 0) then
  begin
    SuppressibleMsgBox('未能恢复原版游戏程序，卸载已停止，原程序备份仍在。请关闭游戏并查看 zh-voice\install-note.txt。', mbError, MB_OK, IDOK);
    Abort;
  end;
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
