; ============================================================================
; MIDival - Script de Instalador Oficial de Windows (Inno Setup 6)
; Diseñado para instalación por usuario sin privilegios de administrador (UPB)
; ============================================================================

#define MyAppName "MIDival"
#define MyAppVersion "1.0.0"
#define MyAppPublisher "MIDival Dev"
#define MyAppExeName "MIDival.exe"

[Setup]
; Identificador único de aplicación para actualizaciones y desinstalación limpia
AppId={{B7E4F312-9C8A-4D5E-A2B1-7F6C4E8D9011}}
AppName={#MyAppName}
AppVersion={#MyAppVersion}
AppVerName={#MyAppName} {#MyAppVersion}
AppPublisher={#MyAppPublisher}

; Instalación sin requerir privilegios de administrador (equipos de laboratorio)
PrivilegesRequired=lowest
PrivilegesRequiredOverridesAllowed=dialog
DefaultDirName={localappdata}\Programs\{#MyAppName}
DefaultGroupName={#MyAppName}
DisableProgramGroupPage=yes

; Arquitectura 64-bit Windows
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible

; Salida y compresión máxima
OutputDir=..\dist\installer
OutputBaseFilename=MIDival_Setup
Compression=lzma2/max
SolidCompression=yes
WizardStyle=modern

; Registro de desinstalador nativo en Aplicaciones de Windows
CreateUninstallRegKey=yes
UninstallDisplayName={#MyAppName}
UninstallDisplayIcon={app}\{#MyAppExeName}

[Languages]
Name: "spanish"; MessagesFile: "compiler:Languages\Spanish.isl"
Name: "english"; MessagesFile: "compiler:Default.isl"

[Tasks]
; Marcada por defecto (sin flag "unchecked") para crear acceso directo en Escritorio
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"

[Files]
; Ejecutable autocontenido (embed_pck=true) y cualquier DLL adyacente exportada por Godot
Source: "..\dist\windows\{#MyAppExeName}"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\dist\windows\*.dll"; DestDir: "{app}"; Flags: ignoreversion skipifsourcedoesntexist

[Icons]
Name: "{autoprograms}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; WorkingDir: "{app}"
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; WorkingDir: "{app}"; Tasks: desktopicon

[Run]
Filename: "{app}\{#MyAppExeName}"; Description: "{cm:LaunchProgram,{#StringChange(MyAppName, '&', '&&')}}"; Flags: nowait postinstall skipifsilent

[UninstallDelete]
; Limpieza segura de archivos temporales residuales conservando un desinstalador limpio
Type: files; Name: "{app}\.midival_perm_check.tmp"
Type: files; Name: "{app}\*.tmp"
Type: files; Name: "{app}\*.log"
