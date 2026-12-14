; Inno Setup 6 Template for Resolume Arena FFGL Plugin Auto-Installer (.exe)
#define MyAppName "Syntetika Plugin Name"
#define MyPluginDll "MyPlugin.dll"
#define MyPluginSlug "my_plugin"
#define MyAppVersion "1.0.0"
#define MyAppPublisher "Syntetika"
#define MyAppURL "https://github.com/danartriyudistira"

[Setup]
AppId={{A1B2C3D4-E5F6-4789-9012-3456789ABCDE}
AppName={#MyAppName}
AppVersion={#MyAppVersion}
AppVerName={#MyAppName} v{#MyAppVersion}
AppPublisher={#MyAppPublisher}
AppPublisherURL={#MyAppURL}
DefaultDirName={userdocs}\Resolume Arena\Extra Effects
DisableProgramGroupPage=yes
PrivilegesRequired=lowest
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
OutputDir=..\dist
OutputBaseFilename=Syntetika-Plugin-Setup-v{#MyAppVersion}
Compression=lzma2/ultra64
SolidCompression=yes
WizardStyle=modern
CloseApplications=yes
CloseApplicationsFilter=*.dll,Arena.exe,Avenue.exe
RestartApplications=no
UninstallDisplayName={#MyAppName} (Resolume FFGL Plugin)
UninstallFilesDir={app}\_uninstall_{#MyPluginSlug}

[Dirs]
Name: "{app}"
Name: "{app}\_uninstall_{#MyPluginSlug}"; Attribs: hidden

[Files]
Source: "..\bin\{#MyPluginDll}"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\README.md"; DestDir: "{app}\_uninstall_{#MyPluginSlug}"; Flags: ignoreversion

[Run]
Filename: "{autopf64}\Resolume Arena\Arena.exe"; Description: "Launch Resolume Arena"; Flags: postinstall nowait skipifsilent unchecked; Check: FileExists(ExpandConstant('{autopf64}\Resolume Arena\Arena.exe'))

[UninstallDelete]
Type: dirifempty; Name: "{app}\_uninstall_{#MyPluginSlug}"
