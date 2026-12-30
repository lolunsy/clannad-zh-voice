; CLANNAD 中文语音 · 重制版安装包
; 不按版本号或资源包长度拒绝安装。

#ifndef Launcher
#define Launcher "..\launcher\target\release\clannad-launcher.exe"
#endif

[Setup]
AppId={{A7C31E2B-6F4D-4C1A-9B20-4C4C414E4441}
AppName=CLANNAD 中文语音（重制版）
AppVersion=1.0.4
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
CloseApplicationsFilter=clannad-remake.exe,clannad-remake-zh-2.2.2.exe,CLANNAD 中文语音.exe
SetupMutex=CLANNADZhVoiceRemakeSetup

[Languages]
Name: "default"; MessagesFile: "compiler:Default.isl,zh-ui.isl"

[Messages]
WelcomeLabel2=安装程序会把旁边「语音」文件夹里的语音装进游戏。%n%n重制版 2.2.2 安装后默认中文。可用桌面启动器在进游戏前选日语。游戏内切换需另行构建匹配程序。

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

procedure RetireVoice(const Id, Digest: String);
var
  Name, FromFile, Backup, Dest: String;
begin
  Name := 'voice-' + Id + '.ogg';
  if FileExists(ExpandConstant('{src}\语音\') + Name) then Exit;
  FromFile := ExpandConstant('{app}\assets\audio\') + Name;
  if not FileExists(FromFile) then Exit;
  if CompareText(GetSHA256OfFile(FromFile), Digest) <> 0 then
  begin
    Log('Custom file kept: ' + Name);
    Exit;
  end;
  Backup := ExpandConstant('{app}\zh-voice\backup-v7.5-r1');
  Dest := Backup + '\' + Name;
  if FileExists(Dest) then Dest := Backup + '\' + GetDateTimeString('yyyymmdd-hhnnss', '-', ':') + '-' + Name;
  if (not ForceDirectories(Backup)) or FileExists(Dest) or (not RenameFile(FromFile, Dest)) then
    RaiseException('无法备份旧版语音，请关闭游戏后再试。' + Name);
end;

procedure RetireOld;
begin
  if not FileExists(ExpandConstant('{src}\语音\version.json')) then Exit;
  if not FileExists(ExpandConstant('{src}\v7.6-撤回旧语音.txt')) then Exit;
  RetireVoice('041500420', '9f65f81add8f6b625c389577246903a2c1a667b5ab5beeccf94c8775b44ec5f0');
  RetireVoice('041502310', 'f37a3d697be480cc4b89b36140590b465239dbd4098e2ee69bec85bf54cc1045');
  RetireVoice('041506060', 'a71a1fc21cc4f43fc930ea93fbdce3735f9838f9f7010c2348fbd4cee99b9f74');
  RetireVoice('041507800', 'cf0cdbfcc1acc63f9c15057fe98ea1328967736765efadfc0bf70327cef5b28a');
  RetireVoice('042100000', '11c7a5429629428e3cef906a94192daece91b44fae5418bfe1979162a7f11491');
  RetireVoice('042200400', 'cc762aa0f08e836a487806945cc025c04f17a17a7cdbe35d578c53710487c895');
  RetireVoice('042202220', '86a3d6fdf8dc02a12fe60f22c1d202f90ae2affb9e0b0c7b14c748a152303c34');
  RetireVoice('042400900', '5b40badf5c62ee5ca8382405788e0d96f9a2b49a289d0b826dab96cc69febbe5');
  RetireVoice('042401500', '774821cb2286decf4c4fb0779981fb00e5a4b7a9150f6584f0a033618d4b7d2c');
  RetireVoice('042502060', 'd1fbca05936313398c13d01a4217c0ed7790e6279f744c606a43b3436f213a46');
  RetireVoice('042911380', '8d866b23dbd2d94e7ff472e58b0a99082efb5746e4e8b76c0a73a6a3e160de6e');
  RetireVoice('241801020', '579093cb14ce4057545ca56fe5b7b8c699b18cfe7bb52e7da567bf2cfdf7636d');
  RetireVoice('242205540', '0b533737e4a54a876f33c17def276c43ff27dcae7048b10ec2368b3f672c49b0');
  RetireVoice('242303040', '4509b3907e4df5a80b58348c59ed81b725df57b5f50517cc93842758f7010ccf');
  RetireVoice('242502760', '8220811cd5e89429a9607bc72b543a27589847c23e8e06f4543b18ce7bb3dca3');
  RetireVoice('250100900', 'fe9ea3a935bafd7118c4fb5983c7d78cf022250a9450278375fb6055065e8cdf');
  RetireVoice('341500160', '9c5a891e8a9c757b3147bdb08077fb0ab3432c5aaaaab98d73fd6ea2edf70ef2');
  RetireVoice('341801480', 'dea6779de95eb23c5fe2cc4bc5de20dc3e011a47937aca01cafce2f10a14aff1');
  RetireVoice('341804100', '81d4590913502229a2212cf272321f062691855bec8f75e091080cfae19b0e08');
  RetireVoice('341900320', 'c546d5d30f3c83d1f189dab14d7214942a5488a574b46007df81937ec53b3975');
  RetireVoice('341900380', '9fecbf035e4974ecd7d14551821ba2aed426f80924731d5fa3fa9b467e4d70ed');
  RetireVoice('342100000', '1f1058b719435cdd1683e21a4f353d87c71950121f0b29de6a049e5ce173cdf1');
  RetireVoice('342400660', '8cd262340d7374729cb8e0b362824d61e3f573f4b11ad0120d2dbec12bc3d62c');
  RetireVoice('342401820', '4bcdbfb5574d57cccc4152dc691039b88b0913a414835e3f3cacac65a46f92a9');
  RetireVoice('342403160', '715d62102eddc3896bc62c7aa7476128bc5d4ccbc342b4b93738d87e0da13c57');
  RetireVoice('342404600', 'ce9ed5917e75db430d7416187689ca14a07ef454a35791501c9908c70a409b8b');
  RetireVoice('342404640', 'f4bfe15c4aea8b8f69537bf4e82ce604d63b4ea55e61263510eebf2378be42d7');
  RetireVoice('342500580', '53ca44d6aae9e2e6fc67e40b1ae77de0681df59e90585f37491437a24ab507f2');
  RetireVoice('342503660', '2908c6faa3360ecd480c677472acb06ba526254adcd626e413d52c800e28b9cc');
  RetireVoice('342504360', '9ba6c630bef66efbe297c95de2079074145b7eb2452cc40161c14d3c0277f72f');
  RetireVoice('342602980', 'f57feb130f390e54b5de5df073e48505d44af99f701f9ed20a49d87dfa95accf');
  RetireVoice('342802020', '15c183434474bc99b14c394c322d27b11cd1c5fe80248d5761993937d297144f');
  RetireVoice('342902680', 'db06d5ad19d216eca3f82e8e75581fb8953cc748b0703015ea85062389f9e943');
  RetireVoice('350100020', '5cbfd4e6676b13c037e9b814aee5975742324f164f124eb1042c34604769a162');
  RetireVoice('350202020', '05239fb2077a9fcc305e3d68389fe7db16da431c478358ff1513bdb4f88d2f04');
  RetireVoice('350202140', 'f3acfd5adfcd5c55be6e8916341ee88077be52aa9188b83cd989a02999fb1f00');
  RetireVoice('350501700', '5eb71bafcdbb5a6e4d4123b716ff3c3307bf10944cb9b962b06352b735b16ef4');
  RetireVoice('350603420', 'fec4a375b48d3a795f568e122bf3b56d3409f71275fe19f09831ad04b533c5e8');
  RetireVoice('350701740', '4487425e300dcf60bf38d2b45cfd9355a808079799b82f1cdbee127f212c1b28');
  RetireVoice('350701800', '77eca82fd54804391f2c206c71f2874aaad712f1d0c27c34c7e3478142f4c3a7');
  RetireVoice('351101440', '19dd613d3400a00e4a7484a47a2e61de16382f0e7c2dfd8bd8682df623a9a27a');
  RetireVoice('351300960', 'bdbf28e378f415412d173b95f2ff3f232882db38b9199846a9d281b8195f4c0c');
  RetireVoice('351302800', '88c18cfa6520ef5538b73d914e80443ab39e74016c0603b007efd128cee8291a');
  RetireVoice('351303880', 'eb54cd7b4e5975dc39f2d4c5b025c2f65e04a6e5b70e95c6908b4d31784f01e4');
  RetireVoice('351402040', 'dea456d7efc36ff23074774a942e8c1f868dc62344cb0aea4f1b42b2c8db074a');
  RetireVoice('442502380', '662c8039f0a923430f18fda5b793e04766135dca2cb573067f8b555ec2130813');
  RetireVoice('442502440', 'e6cb1fb416daf138c9d4bd17471c91a85906244f8650f1975ef6a1bfb5b5e18e');
  RetireVoice('450202000', 'eb33888ebd9a26e646d5facb2331580f7626d198b5ec4d1523e1ff379adc6bb7');
  RetireVoice('450401640', '0472f4d82ce90982a69ecc74ae698626114aed89aa4871346f69d963755c4aee');
  RetireVoice('450402140', '5c735e94ff8d860a5b16643858281cb6a502b2fdd409ab072cb12a28ceb2d5a7');
  RetireVoice('450701360', '3701f5f08a56b1ef7c663270dede2419fd3a0aa7c08d5d72386102f33f765568');
  RetireVoice('450701380', 'abc24bf0d2ac669e3e42ce28196421ca5fcd7fed581301c5bc6962705b73ac9a');
  RetireVoice('542201980', '9e3ed5a3ba57875a1a709ab597d3913b2e6a6ad687401e9b36ff0de9ad3552b3');
  RetireVoice('542601600', 'e3c22452ef2f1100ef19e882b5aa465bfd28e34f98f7df2e3c0ebf16773e9950');
  RetireVoice('542602280', '4f611feee849442a0a80da2f7d98eba7d5ecb635fe12f9c042636014f22a559c');
  RetireVoice('642807800', 'df146365f78c94599b3d9c9cf72f4491da9b29fcd4fb2bd3282e016e96823341');
  RetireVoice('643010220', '65c5675fdd8a17e3114a87a68852635f27b311af66760ffc6b1aedf5dff68df2');
  RetireVoice('650500280', '3a2eb48a5e72c360eee7caf63fced53e75fc0a2eefc403f947de97b1625a0765');
  RetireVoice('651101140', 'd044afe9d5f45793d8576a111b112b07407a6cba6a337ac5c036d562d22fee9a');
  RetireVoice('651101460', '439fba889771a1b2a53777f08afb573e92a9a75583a6c845ce5f56b479a736f4');
  RetireVoice('680049900', '483e7e80c0141ef4ef45128a597322386c70e709165273aee5390059b3713160');
  RetireVoice('680049920', '2e6576a74ff6bdabb55baf7a46327c48ef1ebed75b3af107f9378b9ad4ba874b');
  RetireVoice('680050160', '6bb013435cb49014296e93c33354c64353450eef83462f9329f8b79d9347786c');
  RetireVoice('680050180', 'cb8d5ff7735214c274eaf977ab0671ad0910b3a750882f8bafcce7dafd278b55');
  RetireVoice('680050320', '25fd7200b9f7fe29567d812f7d7f4c261436ab6ae4a9150d5e13862eb957843c');
  RetireVoice('680204540', '67a32faef6796fe403c82fb860071e841cf41893e2ebd332472cab8fd585c35d');
  RetireVoice('680215720', '9210de211fbda82cf226728cce77beb8bbf431fa6af96aea2023112ad1b88593');
  RetireVoice('740000060', '73629490a457f214ca67c9cbe702f9026ab9103d29dcec5c5c86fb54f4ef6900');
  RetireVoice('740000900', 'bcba3b7e7ae5e37fbd97da0badc6bba2640f5eaff1c62b9a92e0dfdf7e298c9d');
  RetireVoice('740006720', 'ddf07add7f5b56425035000ac6cd194e95c19269eb23783fda384e74d713b1f5');
  RetireVoice('740007180', 'fcf800c6eb93f4640de3eed9dd2f04a36352146721c3775575f6b815cc67de27');
  RetireVoice('740008340', '44dbd27f4eabe1ae8ba82879a0c50046580fe168d2b45c7db395e0412c753462');
  RetireVoice('740009860', '922d5cb06f5261860577247c46ccf021dcfa15a7e3cb71aea2a37ded40208a16');
  RetireVoice('740026700', '13c6491d820b5aec60196f3c321220d50f287159e5f370ebcae05ce16bf2e6d5');
  RetireVoice('740029840', '70fb1307f9d80378356b88dfc48c80a74f6c5d0e65598a2f07d25a77c13e716a');
  RetireVoice('750000780', '023cb0d6d4f29e6aad69b50ef135468a36a9ef4b4d2e87890d138a2ac0eb9abd');
  RetireVoice('760007320', 'e6cfceac5698d9a19d8f6f0470105c4dd5e4bc94d5a80ffecebfa12cbd18228b');
  RetireVoice('760021360', '8f45cce7936a1ca389174b5e1a763376c184962d00f63a913033bb0c5c532c26');
  RetireVoice('760021400', '09ec19208deba2418ce0197bae4901800feedaab2ece49ce03ff038df4c920a9');
  RetireVoice('760027080', '280cfa2b67dc76e42ee26a2ed53f25d80787464121c3ebdf13b02a46feea6f23');
  RetireVoice('760029540', '328c5e06f5a140624b78097a37efff0513aafac88dff5d572b1ceaf2dddaee41');
end;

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
  RetireOld;
  AppDir := ExpandConstant('{app}');
  if FileExists(AppDir + '\standard.pak') and
     (CompareText(GetSHA256OfFile(AppDir + '\standard.pak'), '53b72173e90933a155fe0680c9dc5bd0d7425f3aafd97ccd47f5f945f3d5620f') = 0) then
  begin
    CopyFile(AppDir + '\zh-voice\说明-重制版.txt', AppDir + '\zh-voice\install-note.txt', False);
    Exit;
  end;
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
