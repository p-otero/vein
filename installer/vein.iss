; Per-user installer for Vein.
;
; User state (clipboard history, app index, icons) lives in
; %LOCALAPPDATA%\Vein and is intentionally never removed here, so upgrades
; and reinstalls preserve history. The install directory is separate:
; %LOCALAPPDATA%\Programs\Vein.

#ifndef AppVersion
  #define AppVersion "0.2.2"
#endif

#ifndef SourceExe
  #define SourceExe "..\dist\vein.exe"
#endif

#ifndef OutputDir
  #define OutputDir "..\dist"
#endif

[Setup]
AppId={{A9E4C217-5D83-4F0B-9A61-3C8E2F41B705}
AppName=Vein
AppVersion={#AppVersion}
AppVerName=Vein {#AppVersion}
AppPublisher=p-otero
AppPublisherURL=https://github.com/p-otero/vein
DefaultDirName={localappdata}\Programs\Vein
DefaultGroupName=Vein
DisableProgramGroupPage=yes
DisableDirPage=no
PrivilegesRequired=lowest
MinVersion=10.0.17763
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
UninstallDisplayName=Vein
UninstallDisplayIcon={app}\vein.exe
OutputDir={#OutputDir}
OutputBaseFilename=Vein-{#AppVersion}-setup
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
SetupIconFile=..\assets\vein.ico
CloseApplications=yes

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"
Name: "spanish"; MessagesFile: "compiler:Languages\Spanish.isl"

[Tasks]
Name: "startup"; Description: "Start Vein when I sign in"; GroupDescription: "Startup:"; Flags: unchecked
Name: "desktopicon"; Description: "Create a desktop shortcut"; GroupDescription: "Additional icons:"; Flags: unchecked

[Files]
Source: "{#SourceExe}"; DestDir: "{app}"; DestName: "vein.exe"; Flags: ignoreversion
Source: "..\LICENSE"; DestDir: "{app}\licenses"; DestName: "LICENSE.txt"; Flags: ignoreversion
Source: "..\OFL.txt"; DestDir: "{app}\licenses"; DestName: "Geist-OFL.txt"; Flags: ignoreversion
Source: "..\LUCIDE-LICENSE.txt"; DestDir: "{app}\licenses"; DestName: "LUCIDE-LICENSE.txt"; Flags: ignoreversion

[Icons]
Name: "{group}\Vein"; Filename: "{app}\vein.exe"
Name: "{group}\Uninstall Vein"; Filename: "{uninstallexe}"
Name: "{userdesktop}\Vein"; Filename: "{app}\vein.exe"; Tasks: desktopicon

[Registry]
Root: HKCU; Subkey: "Software\Microsoft\Windows\CurrentVersion\Run"; ValueType: string; ValueName: "Vein"; ValueData: """{app}\vein.exe"" --startup"; Flags: uninsdeletevalue; Tasks: startup

[Run]
Filename: "{app}\vein.exe"; Description: "Launch Vein"; Flags: nowait postinstall skipifsilent

[Code]
procedure CurUninstallStepChanged(CurUninstallStep: TUninstallStep);
begin
  if CurUninstallStep = usUninstall then
    RegDeleteValue(
      HKEY_CURRENT_USER,
      'Software\Microsoft\Windows\CurrentVersion\Run',
      'Vein');
end;
