; -- bip-openssl.iss --
; installs a windows compiled openssl in non admin mode
; todo:
;   select if it can/should be installed as admin
;   select if you want to add path
;   remove env/reg at uninstall
;   sign installer ?
; system icons are there : C:\Users\SP000113\bip\rep\shell\.rsrc\ICON
;

#define MyAppName "bip-openssl"
#define MyAppVersion "4.1.0"
#define MyAppPublisher "Laurent Magan"

[Setup]
;AppName=bip-openssl
;AppVersion=4.0.3
AppName={#MyAppName}
AppVersion={#MyAppVersion}
AppPublisher={#MyAppPublisher}
WizardStyle=modern dynamic
DefaultDirName={autopf}\bip-openssl
DefaultGroupName=bip
Compression=lzma2
SolidCompression=yes
ChangesEnvironment=yes
PrivilegesRequired=lowest
;DisableWelcomePage=no
OutputBaseFilename={#MyAppName}-{#MyAppVersion}
SetupIconFile=SetupClassicIcon.ico
UninstallDisplayName=BIP OpenSSL
UninstallDisplayIcon={app}\Shadok.ico

[Files]
Source: "openssl-{#MyAppVersion}\*"; DestDir: "{app}"; Flags: recursesubdirs

[Registry]
Root: HKCU; Subkey: "Environment"; ValueType:string; ValueName: "OPENSSL_CONF"; ValueData: "{app}\ssl"; Flags: preservestringtype
Root: HKCU; Subkey: "Environment"; ValueType:string; ValueName: "OPENSSL_CONF_INCLUDE"; ValueData: "{app}\include"; Flags: preservestringtype
Root: HKCU; Subkey: "Environment"; ValueType:string; ValueName: "OPENSSL_MODULES"; ValueData: "{app}\lib64\ossl-modules"; Flags: preservestringtype
Root: HKCU; Subkey: "Environment"; ValueType:string; ValueName: "OPENSSL"; ValueData: "{app}\bin\openssl.exe"; Flags: preservestringtype
;Root: "HKLM"; Subkey: "SYSTEM\CurrentControlSet\Control\Session Manager\Environment"; ValueType: expandsz; ValueName: "Path"; ValueData: "{olddata};{app}"; Check: NeedsAddPathHKLM(ExpandConstant('{app}'))
Root: "HKCU"; Subkey: "Environment"; ValueType: expandsz; ValueName: "Path"; ValueData: "{olddata};{app}{\}bin"; Check: NeedsAddPathHKCU(ExpandConstant('{app}'))

[Code]
function NeedsAddPathHKLM(Param: string): boolean;
var
OrigPath: string;
begin
if not RegQueryStringValue(HKEY_LOCAL_MACHINE,
'SYSTEM\CurrentControlSet\Control\Session Manager\Environment',
'Path', OrigPath)
then begin
Result := True;
exit;
end;
// look for the path with leading and trailing semicolon
// Pos() returns 0 if not found
Result := Pos(';' + Param + ';', ';' + OrigPath + ';') = 0;
end;

function NeedsAddPathHKCU(Param: string): boolean;
var
OrigPath: string;
begin
if not RegQueryStringValue(HKEY_CURRENT_USER,
'Environment',
'Path', OrigPath)
then begin
Result := True;
exit;
end;
// look for the path with leading and trailing semicolon
// Pos() returns 0 if not found
Result := Pos(';' + Param + '\bin;', ';' + OrigPath + ';') = 0;
end;
