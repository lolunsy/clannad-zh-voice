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
WelcomeLabel2=原版和重制版共用旁边的「语音」文件夹。%n%n安装时用你电脑上的 koe 生成中文语音库，不会把日语原声发出去，也不会删除它。这一步需要一段时间。

[Files]
Source: "pack_ovk.py"; DestDir: "{app}\zh-voice"; Flags: ignoreversion
Source: "vendor\ffmpeg.exe"; DestDir: "{app}\zh-voice"; Flags: ignoreversion
Source: "vendor\python\*"; DestDir: "{app}\zh-voice\python"; Flags: recursesubdirs ignoreversion
Source: "{#Launcher}"; DestDir: "{app}"; DestName: "CLANNAD 中文语音.exe"; Flags: ignoreversion
Source: "说明-原版.txt"; DestDir: "{app}\zh-voice"; Flags: ignoreversion

[Icons]
Name: "{autodesktop}\CLANNAD 中文语音"; Filename: "{app}\CLANNAD 中文语音.exe"

[Run]
Filename: "{app}\zh-voice\install-note.txt"; Description: "查看这次安装说明"; Flags: postinstall shellexec skipifsilent unchecked skipifdoesntexist

[UninstallRun]
Filename: "{app}\CLANNAD 中文语音.exe"; Parameters: "--restore-steam ""{app}"""; Flags: runhidden waituntilterminated; RunOnceId: "restore-steam"

[Code]
function InitializeSetup: Boolean;
var
  Found: TFindRec;
begin
  Result := FindFirst(ExpandConstant('{src}\语音\voice-*.ogg'), Found);
  if Result then
    FindClose(Found)
  else
    MsgBox('请把这个安装程序和重制版放在同一份「语音」文件夹旁边。不要只拷贝安装程序。', mbError, MB_OK);
end;

procedure CurStepChanged(CurStep: TSetupStep);
var
  Code: Integer;
  AppDir, Koe, Voices, Py, Args: String;
begin
  if CurStep <> ssPostInstall then
    Exit;
  AppDir := ExpandConstant('{app}');
  if DirExists(AppDir + '\koe.ja') then
    Koe := AppDir + '\koe.ja'
  else
    Koe := AppDir + '\koe';
  Voices := ExpandConstant('{src}\语音');
  Py := AppDir + '\zh-voice\python\python.exe';
  Args :=
    '"' + AppDir + '\zh-voice\pack_ovk.py" --koe "' + Koe + '" --voices "' + Voices +
    '" --out "' + AppDir + '\koe.zh" --cache "' + AppDir + '\zh-voice\ogg48" --workers 4';
  if (not Exec(Py, Args, AppDir + '\zh-voice', SW_SHOWNORMAL, ewWaitUntilTerminated, Code)) or (Code <> 0) then
  begin
    MsgBox('没能从共用语音包生成原版语音库，游戏目录没有改。', mbError, MB_OK);
    Exit;
  end;
  if (not Exec(AppDir + '\CLANNAD 中文语音.exe', '--apply-steam "' + AppDir + '"', '', SW_HIDE, ewWaitUntilTerminated, Code)) or (Code <> 0) then
    MsgBox('语音库已生成，但没有接上 koe。请关闭游戏后重新运行安装程序。', mbError, MB_OK);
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
