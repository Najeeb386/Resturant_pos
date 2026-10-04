[Setup]
AppId={{8F546A1B-39E4-42D6-B44E-2917C030F55A}
AppName=DineDesk Offline
AppVersion=1.0.0
AppPublisher=DineDesk
AppPublisherURL=https://dinedesk.com
DefaultDirName={autopf}\DineDesk Offline
DisableProgramGroupPage=yes
OutputDir=.
OutputBaseFilename=DineDesk_Offline_Setup
SetupIconFile=windows\runner\resources\app_icon.ico
Compression=lzma2/ultra64
SolidCompression=yes
WizardStyle=modern
UninstallDisplayIcon={app}\dinedesk_app.exe

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"

[Files]
Source: "build\windows\x64\runner\Release\dinedesk_app.exe"; DestDir: "{app}"; Flags: ignoreversion
Source: "build\windows\x64\runner\Release\*.dll"; DestDir: "{app}"; Flags: ignoreversion
Source: "build\windows\x64\runner\Release\data\*"; DestDir: "{app}\data"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{autoprograms}\DineDesk Offline"; Filename: "{app}\dinedesk_app.exe"
Name: "{autodesktop}\DineDesk Offline"; Filename: "{app}\dinedesk_app.exe"; Tasks: desktopicon

[Run]
Filename: "{app}\dinedesk_app.exe"; Description: "{cm:LaunchProgram,DineDesk Offline}"; Flags: nowait postinstall skipifsilent
