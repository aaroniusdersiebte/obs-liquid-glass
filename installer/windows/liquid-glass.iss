; Inno Setup script for Liquid Glass (obs-liquid-glass).
; Not part of the upstream obs-plugintemplate scaffold -- the template only
; zips the Windows build. This adds a real installer on top, invoked from
; the windows-build job in .github/workflows/build-project.yaml via ISCC.exe
; with /DMyAppVersion=<version> /DSourceDir=<release/<Config> path>.
;
; OBS 34 laedt aus dem OBS-Programmordner keine Fremd-Plugins mehr. Installiert wird daher
; nach %ProgramData%\obs-studio\plugins\obs-liquid-glass\{bin\64bit,data}. Portables OBS
; ignoriert ProgramData: Zeigt der Nutzer auf einen Ordner mit bin\64bit\obs64.exe, wird wie
; frueher in obs-plugins\64bit + data\obs-plugins\ installiert. Eine alte Kopie im
; Programmordner (HKLM-Pfad) wird beim Installieren entfernt.

#ifndef MyAppVersion
  #define MyAppVersion "0.0.0"
#endif
#ifndef SourceDir
  #define SourceDir "..\..\release\RelWithDebInfo"
#endif

#define MyAppName "Liquid Glass for OBS"
#define MyAppPublisher "Aaronius"
#define MyAppURL "https://aaronius.com"

[Setup]
AppId={{6C4B9E2A-2E0C-4B7B-8C1E-6D6C7B9E2A6C}
AppName={#MyAppName}
AppVersion={#MyAppVersion}
AppPublisher={#MyAppPublisher}
AppPublisherURL={#MyAppURL}
AppSupportURL={#MyAppURL}
DefaultDirName={commonappdata}\obs-studio\plugins\obs-liquid-glass
DisableDirPage=no
DisableProgramGroupPage=yes
DisableReadyPage=yes
DirExistsWarning=no
UsePreviousAppDir=no
OutputDir=.
OutputBaseFilename=obs-liquid-glass-{#MyAppVersion}-windows-x64-setup
Compression=lzma2
SolidCompression=yes
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
PrivilegesRequired=admin
WizardStyle=modern
UninstallDisplayName={#MyAppName}

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"
Name: "german"; MessagesFile: "compiler:Languages\German.isl"

[Files]
Source: "{#SourceDir}\obs-liquid-glass\bin\64bit\obs-liquid-glass.dll"; DestDir: "{code:BinDir}"; Flags: ignoreversion
Source: "{#SourceDir}\obs-liquid-glass\data\*"; DestDir: "{code:DataDir}"; Flags: ignoreversion recursesubdirs createallsubdirs

[InstallDelete]
; Alte Kopie im OBS-Programmordner (vor OBS 34)
Type: files; Name: "{code:OldObsDir}\obs-plugins\64bit\obs-liquid-glass.dll"; Check: CleanOld
Type: filesandordirs; Name: "{code:OldObsDir}\data\obs-plugins\obs-liquid-glass"; Check: CleanOld

[Code]
function IsPortableDir(Dir: string): Boolean;
begin
  Result := FileExists(Dir + '\bin\64bit\obs64.exe');
end;

function BinDir(Param: string): string;
begin
  if IsPortableDir(ExpandConstant('{app}')) then
    Result := ExpandConstant('{app}\obs-plugins\64bit')
  else
    Result := ExpandConstant('{app}\bin\64bit');
end;

function DataDir(Param: string): string;
begin
  if IsPortableDir(ExpandConstant('{app}')) then
    Result := ExpandConstant('{app}\data\obs-plugins\obs-liquid-glass')
  else
    Result := ExpandConstant('{app}\data');
end;

function OldObsDir(Param: string): string;
var
  InstallDir: string;
begin
  Result := ExpandConstant('{autopf}\obs-studio');
  if RegQueryStringValue(HKLM, 'SOFTWARE\OBS Studio', '', InstallDir) then
    if DirExists(InstallDir) then
      Result := InstallDir;
end;

{ Alte Kopie nur entfernen, wenn wir nicht selbst (portabel) dorthin installieren. }
function CleanOld: Boolean;
begin
  Result := not IsPortableDir(ExpandConstant('{app}'));
end;
