; Monitor 安装程序配置
; 需要 Inno Setup 6.x

[Setup]
AppName=Monitor
AppVersion=1.0.0
AppPublisher=Monitor Team
DefaultDirName={autopf}\Monitor
DefaultGroupName=Monitor
OutputDir=.\installer
OutputBaseFilename=Monitor_Setup_v1.0.0
Compression=lzma
SolidCompression=yes
WizardStyle=modern
DisableProgramGroupPage=yes
LicenseFile=
InfoBeforeFile=
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible

[Languages]
Name: "chinesesimplified"; MessagesFile: "compiler:Languages\ChineseSimplified.isl"
Name: "english"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"; Flags: unchecked

[Files]
Source: "package\Monitor.exe"; DestDir: "{app}"; Flags: ignoreversion
Source: "package\*.dll"; DestDir: "{app}"; Flags: ignoreversion
Source: "package\platforms\*"; DestDir: "{app}\platforms"; Flags: ignoreversion recursesubdirs createallsubdirs
Source: "package\iconengines\*"; DestDir: "{app}\iconengines"; Flags: ignoreversion recursesubdirs createallsubdirs
Source: "package\imageformats\*"; DestDir: "{app}\imageformats"; Flags: ignoreversion recursesubdirs createallsubdirs
Source: "package\*.ico"; DestDir: "{app}"; Flags: ignoreversion

[Icons]
Name: "{group}\Monitor"; Filename: "{app}\Monitor.exe"
Name: "{autodesktop}\Monitor"; Filename: "{app}\Monitor.exe"; Tasks: desktopicon

[Run]
Filename: "{app}\Monitor.exe"; Description: "运行 Monitor"; Flags: nowait postinstall skipifsilent

[Code]
function InitializeSetup(): Boolean;
begin
  Result := True;
end;
