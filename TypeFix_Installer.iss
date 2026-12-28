; ============================================================================
;  Typing Fixer - Unified 32/64-bit Installer  (updated for script v1.7+)
;  Built with Inno Setup 6.x
;
;  What changed compared with the old installer:
;    - Fixed AppId + admin-only install  -> a second install can no longer end
;      up in a different folder (that was the "two copies" problem).
;    - Closes a running TypeFix before copying files (upgrade over a running app).
;    - No more HKCU "Run" startup entry. The app now manages its own startup
;      shortcut (Settings -> "Run at Windows Startup"), so a leftover registry
;      entry would start the app even after the user turned that option off.
;      The old entry from previous installers is removed on install.
;    - The app is launched as the normal user after install, not as admin.
;    - Uninstall also removes the app's startup shortcut.
;    - Icons (active/paused) are packed INSIDE the exe now, nothing extra to ship.
;
;  Source folder must contain (compiled from the NEW script, with active.ico and
;  paused.ico next to the .ahk at compile time):
;        TypeFix32.exe
;        TypeFix64.exe
;        TypeFixIco2.ico      (only used for the installer's own icon)
;
;  Compile with: right-click the .iss -> Compile  (or: iscc TypeFix_Installer.iss)
; ============================================================================

#define MyAppName        "TypeFix"
#define MyAppVersion     "1.7.2"               ; bump this for every release
#define MyAppPublisher   "Your Name"
#define MyAppExeName     "TypeFix.exe"         ; same final name for both builds
#define MyAppURL         "https://example.com"

; Change this single line if you move the source files.
#define SourceDir        "C:\Users\Elite\Documents\AutoHotkey\mainscriptpack1.7\v1.7.2"

[Setup]
; Fixed ID: every future installer recognises and upgrades the same install.
; (Keep this GUID forever. The double braces are required by Inno Setup.)
AppId={{6F1D2B6E-3C0A-4B5E-9A52-7E4A1C5D8F21}
AppName={#MyAppName}
AppVersion={#MyAppVersion}
AppPublisher={#MyAppPublisher}
AppPublisherURL={#MyAppURL}
AppSupportURL={#MyAppURL}
AppUpdatesURL={#MyAppURL}
VersionInfoVersion={#MyAppVersion}
DefaultDirName={autopf}\{#MyAppName}
DefaultGroupName={#MyAppName}
DisableProgramGroupPage=yes
OutputBaseFilename=TypeFix_Setup_{#MyAppVersion}
Compression=lzma2/ultra64
SolidCompression=yes
WizardStyle=modern

; Always install for all users into Program Files (no per-user choice), so there
; can never be two separate installs on one PC.
PrivilegesRequired=admin

ArchitecturesAllowed=x86 x64 arm64
; On a 64-bit OS the installer itself runs in 64-bit mode (IsWin64 = True).
ArchitecturesInstallIn64BitMode=x64compatible

SetupIconFile={#SourceDir}\TypeFixIco2.ico
UninstallDisplayIcon={app}\{#MyAppExeName}

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"
Name: "arabic";  MessagesFile: "compiler:Languages\Arabic.isl"

[Tasks]
Name: "desktopicon"; Description: "Create a &desktop icon"; GroupDescription: "Additional icons:"; Flags: unchecked

[Files]
; Only the build that matches Windows is copied, always as TypeFix.exe
Source: "{#SourceDir}\TypeFix64.exe"; DestDir: "{app}"; DestName: "{#MyAppExeName}"; Check: IsWin64;     Flags: ignoreversion
Source: "{#SourceDir}\TypeFix32.exe"; DestDir: "{app}"; DestName: "{#MyAppExeName}"; Check: not IsWin64; Flags: ignoreversion

[Icons]
Name: "{group}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"
Name: "{group}\Uninstall {#MyAppName}"; Filename: "{uninstallexe}"
Name: "{commondesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon

[Registry]
; Remove the startup entry that OLD installers created. The app creates its own
; startup shortcut when "Run at Windows Startup" is on (it is on by default).
Root: HKCU; Subkey: "SOFTWARE\Microsoft\Windows\CurrentVersion\Run"; \
    ValueType: none; ValueName: "{#MyAppName}"; Flags: deletevalue

[Run]
; runasoriginaluser: start the app as the normal user, not elevated by the installer
Filename: "{app}\{#MyAppExeName}"; Description: "Launch {#MyAppName}"; \
    Flags: nowait postinstall skipifsilent runasoriginaluser

[UninstallRun]
Filename: "{sys}\taskkill.exe"; Parameters: "/IM {#MyAppExeName} /F"; \
    Flags: runhidden; RunOnceId: "KillApp"

[UninstallDelete]
; Startup shortcut created by the app itself
Type: files; Name: "{userstartup}\KeyboardRemapper.lnk"
; Uncomment to also delete the user's settings and mappings on uninstall:
;Type: filesandordirs; Name: "{userappdata}\KeyboardRemapper"

[Code]
// Close a running copy before files are replaced (upgrade, or reinstall).
function PrepareToInstall(var NeedsRestart: Boolean): String;
var
  ResultCode: Integer;
begin
  Exec(ExpandConstant('{sys}\taskkill.exe'), '/IM {#MyAppExeName} /F', '',
       SW_HIDE, ewWaitUntilTerminated, ResultCode);
  Sleep(700);
  Result := '';
end;

function InitializeSetup(): Boolean;
begin
  Result := True;
end;
