; CLANNAD 中文语音 · Steam 原版安装包
; 不删除 koe。安装程序把原目录改名为 koe.ja，再用联接切换。

#define AppRoot "F:\CLANNAD-中文语音"
#define Launcher "F:\clannd\target\zh-launcher\release\clannad-launcher.exe"

[Setup]
AppId={{B8D42F3C-7A5E-4D2B-8C31-535445414D31}
AppName=CLANNAD 中文语音（Steam 原版）
AppVersion=1.0
AppPublisher=本地语音包
DefaultDirName=J:\SteamLibrary\steamapps\common\CLANNAD
DisableProgramGroupPage=yes
OutputDir={#AppRoot}\安装包\原版
OutputBaseFilename=CLANNAD中文语音-原版-安装
ExtraDiskSpaceRequired=1100000000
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
CloseApplicationsFilter=SiglusEngine_Steam.exe,CLANNAD 中文语音.exe

[Languages]
Name: "default"; MessagesFile: "compiler:Default.isl,F:\clannd\tools\zh-mod\zh-ui.isl"

[Messages]
WelcomeLabel2=安装程序会把旁边「语音」文件夹装进游戏，并把 koe 改名为 koe.ja。原声不会删除。%n%n请把整个文件夹一起拷贝。只换安装程序时，语音文件夹不用动。

[Files]
Source: "{src}\语音\*.ovk"; DestDir: "{app}\koe.zh"; Flags: external ignoreversion
Source: "{#Launcher}"; DestDir: "{app}"; DestName: "CLANNAD 中文语音.exe"; Flags: ignoreversion
Source: "说明-原版.txt"; DestDir: "{app}\zh-voice"; Flags: ignoreversion

[Icons]
Name: "{autodesktop}\CLANNAD 中文语音"; Filename: "{app}\CLANNAD 中文语音.exe"

[Run]
Filename: "{app}\CLANNAD 中文语音.exe"; Parameters: "--apply-steam ""{app}"""; Flags: runhidden waituntilterminated
Filename: "{app}\zh-voice\install-note.txt"; Description: "查看这次安装说明"; Flags: postinstall shellexec skipifsilent unchecked

[UninstallRun]
Filename: "{app}\CLANNAD 中文语音.exe"; Parameters: "--restore-steam ""{app}"""; Flags: runhidden waituntilterminated; RunOnceId: "restore-steam"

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
  if not FileExists(AddBackslash(Dir) + 'SiglusEngine_Steam.exe') then
  begin
    MsgBox('这个目录里没有 SiglusEngine_Steam.exe。请选择 Steam 版 CLANNAD 的安装目录。', mbError, MB_OK);
    Result := False;
    Exit;
  end;
  if not DirExists(AddBackslash(Dir) + 'koe') and not DirExists(AddBackslash(Dir) + 'koe.ja') then
  begin
    MsgBox('没有找到 koe 或 koe.ja，不像完整的原版目录。', mbError, MB_OK);
    Result := False;
  end;
end;
