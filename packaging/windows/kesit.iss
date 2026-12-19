; Kesit Windows kurulum programi (Inno Setup 6).
; Kullanim: iscc /DAppVersion=1.2.3 /DOutputName=kesit-1.2.3-windows-x64-setup packaging\windows\kesit.iss
; Once: flutter build windows --release

#ifndef AppVersion
  #define AppVersion "0.0.0"
#endif
#ifndef OutputName
  #define OutputName "kesit-setup"
#endif
#define BuildDir "..\..\build\windows\x64\runner\Release"

[Setup]
; AppId degismemeli: guncellemeler ayni kurulumun uzerine yazilir.
AppId={{8F7F827B-338C-41A2-924A-8443B666B8C9}
AppName=Kesit
AppVersion={#AppVersion}
AppVerName=Kesit {#AppVersion}
AppPublisher=NoSub Apps
AppPublisherURL=https://github.com/nosub-apps/kesit
AppSupportURL=https://github.com/nosub-apps/kesit/issues
DefaultDirName={autopf}\Kesit
DefaultGroupName=Kesit
DisableProgramGroupPage=yes
; Yonetici izni istemeden kullanicinin kendi klasorune kurar; isteyen herkes icin kurabilir.
PrivilegesRequired=lowest
PrivilegesRequiredOverridesAllowed=dialog
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
OutputDir=..\..\dist
OutputBaseFilename={#OutputName}
SetupIconFile=..\..\windows\runner\resources\app_icon.ico
UninstallDisplayIcon={app}\kesit.exe
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
CloseApplications=yes

[Languages]
Name: "tr"; MessagesFile: "compiler:Languages\Turkish.isl"
Name: "en"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"; Flags: unchecked

[Files]
Source: "{#BuildDir}\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{autoprograms}\Kesit"; Filename: "{app}\kesit.exe"
Name: "{autodesktop}\Kesit"; Filename: "{app}\kesit.exe"; Tasks: desktopicon

[Run]
Filename: "{app}\kesit.exe"; Description: "{cm:LaunchProgram,Kesit}"; Flags: nowait postinstall skipifsilent
; Uygulama ici guncelleme kurulumu sessiz calistirir; bitince Kesit yeniden acilir.
Filename: "{app}\kesit.exe"; Flags: nowait; Check: WizardSilent
