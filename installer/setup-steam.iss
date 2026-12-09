; CLANNAD 中文语音 · Steam 原版安装包
; 不删除 koe。安装程序把原目录改名为 koe.ja，再用联接切换。

#ifndef Launcher
#define Launcher "..\launcher\target\release\clannad-launcher.exe"
#endif
#ifndef Vendor
#define Vendor "vendor"
#endif

[Setup]
AppId={{B8D42F3C-7A5E-4D2B-8C31-535445414D31}
AppName=CLANNAD 中文语音（Steam 原版）
AppVersion=1.0.2
AppPublisher=本地语音包
DefaultDirName={autopf}\Steam\steamapps\common\CLANNAD
DisableProgramGroupPage=yes
OutputDir=Output
OutputBaseFilename=CLANNAD中文语音-原版-安装
ExtraDiskSpaceRequired=2684354560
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
CloseApplicationsFilter=SiglusEngine_Steam.exe,CLANNAD 中文语音.exe
SetupMutex=CLANNADZhVoiceSteamSetup

[Languages]
Name: "default"; MessagesFile: "compiler:Default.isl,zh-ui.isl"

[Messages]
WelcomeLabel2=原版和重制版共用旁边的「语音」文件夹。%n%n安装器调用你电脑上的 FFmpeg，从本机的 koe 生成中文语音库。首次安装请先准备支持 libvorbis 的 FFmpeg。

[Files]
Source: "pack_ovk.py"; DestDir: "{app}\zh-voice"; Flags: ignoreversion
Source: "{#Vendor}\python\*"; DestDir: "{app}\zh-voice\python"; Flags: recursesubdirs ignoreversion
Source: "{#Launcher}"; DestDir: "{app}"; DestName: "CLANNAD 中文语音.exe"; Flags: ignoreversion
Source: "说明-原版.txt"; DestDir: "{app}\zh-voice"; Flags: ignoreversion
Source: "..\LICENSE"; DestDir: "{app}\zh-voice\licenses"; DestName: "MIT-lolunsy.txt"; Flags: ignoreversion
Source: "..\THIRD_PARTY_NOTICES.md"; DestDir: "{app}\zh-voice\licenses"; Flags: ignoreversion
Source: "licenses\*.txt"; DestDir: "{app}\zh-voice\licenses"; Flags: ignoreversion

[Icons]
Name: "{autodesktop}\CLANNAD 中文语音"; Filename: "{app}\CLANNAD 中文语音.exe"

[Run]
Filename: "{app}\zh-voice\install-note.txt"; Description: "查看这次安装说明"; Flags: postinstall shellexec skipifsilent unchecked skipifdoesntexist

[Code]
var
  VoiceInstallFailed: Boolean;
  FfmpegPath: String;

function GetCustomSetupExitCode: Integer;
begin
  if VoiceInstallFailed then Result := 1 else Result := 0;
end;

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

function PrepareToInstall(var NeedsRestart: Boolean): String;
begin
  FfmpegPath := RemoveQuotes(Trim(GetEnv('FFMPEG')));
  if not FileExists(FfmpegPath) then FfmpegPath := ExpandConstant('{src}\ffmpeg.exe');
  if not FileExists(FfmpegPath) then FfmpegPath := FileSearch('ffmpeg.exe', GetEnv('PATH'));
  if not FileExists(FfmpegPath) then FfmpegPath := ExpandConstant('{app}\zh-voice\ffmpeg.exe');
  Result := '';
  if FileExists(FfmpegPath) then
    FfmpegPath := ExpandFileName(FfmpegPath)
  else
    Result := '请先安装支持 libvorbis 的 FFmpeg，将 ffmpeg.exe 放到安装器同目录，或加入 PATH，然后重试。下载指引：https://ffmpeg.org/download.html';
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
    '" --out "' + AppDir + '\zh-voice\koe.pending" --cache "' + AppDir + '\zh-voice\ogg48" --ffmpeg "' + FfmpegPath + '" --pending --workers 4';
  if (not Exec(Py, Args, AppDir + '\zh-voice', SW_SHOWNORMAL, ewWaitUntilTerminated, Code)) or (Code <> 0) then
  begin
    VoiceInstallFailed := True;
    SuppressibleMsgBox('生成或校验语音库失败，游戏仍使用原来的语音目录。', mbError, MB_OK, IDOK);
    Exit;
  end;
  if (not Exec(AppDir + '\CLANNAD 中文语音.exe', '--apply-steam "' + AppDir + '"', '', SW_HIDE, ewWaitUntilTerminated, Code)) or (Code <> 0) then
  begin
    VoiceInstallFailed := True;
    SuppressibleMsgBox('语音库已生成，但启用失败。请关闭游戏并查看 zh-voice\install-note.txt。', mbError, MB_OK, IDOK);
  end;
end;

procedure CurUninstallStepChanged(CurUninstallStep: TUninstallStep);
var
  Code: Integer;
  AppDir: String;
begin
  if CurUninstallStep <> usUninstall then Exit;
  AppDir := ExpandConstant('{app}');
  if (not Exec(AppDir + '\CLANNAD 中文语音.exe', '--restore-steam "' + AppDir + '"', AppDir, SW_HIDE, ewWaitUntilTerminated, Code)) or (Code <> 0) then
  begin
    SuppressibleMsgBox('未能恢复 Steam 原版语音，卸载已停止。请关闭游戏并查看 zh-voice\install-note.txt。', mbError, MB_OK, IDOK);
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
