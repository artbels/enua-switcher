; Установник АнУк перемикача (Inno Setup 6). Збирає його GitHub Actions: .github/workflows/release.yml.
; Ставить у теку користувача, без прав адміністратора. AutoHotkey кладе поруч (офіційний AutoHotkey64.exe під назвою
; EnUaSwitcher.exe), тому окремо його встановлювати не треба.
; Теку build готує робочий процес: AutoHotkey64.exe і license.txt з офіційного архіву AutoHotkey.
#ifndef AppVer
  #define AppVer "0.0.0"
#endif

[Setup]
AppId={{7C0E3E0B-5B0C-4B0B-9C53-3B7B1C6C9A51}
AppName={cm:Name}
AppVerName={cm:Name} {#AppVer}
AppVersion={#AppVer}
AppPublisher=Artem Bilodid
AppPublisherURL=https://github.com/artbels/enua-switcher
AppSupportURL=https://github.com/artbels/enua-switcher/issues
AppUpdatesURL=https://github.com/artbels/enua-switcher/releases
VersionInfoVersion={#AppVer}
VersionInfoDescription=EnUa Switcher Setup
DefaultDirName={localappdata}\EnUaSwitcher
DisableDirPage=yes
DisableProgramGroupPage=yes
DisableReadyPage=yes
PrivilegesRequired=lowest
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
MinVersion=10.0
OutputDir=..\build
OutputBaseFilename=EnUaSwitcher-Setup
SetupIconFile=..\icon.ico
UninstallDisplayIcon={app}\icon.ico
UninstallDisplayName={cm:Name}
WizardStyle=modern
Compression=lzma2/max
SolidCompression=yes
CloseApplications=no

[Languages]
Name: "uk"; MessagesFile: "compiler:Languages\Ukrainian.isl"
Name: "en"; MessagesFile: "compiler:Default.isl"

[CustomMessages]
uk.Name=АнУк перемикач
en.Name=EnUa Switcher
uk.Autostart=Запускати разом із Windows
en.Autostart=Start with Windows
uk.Launch=Запустити АнУк перемикач (значок «H» біля годинника)
en.Launch=Start EnUa Switcher (the "H" icon near the clock)
uk.RemoveData=Видалити також ваші налаштування, фрагменти тексту й винятки?
en.RemoveData=Also delete your settings, snippets and exceptions?

[Tasks]
Name: "autostart"; Description: "{cm:Autostart}"

[InstallDelete]
; сліди встановлення через PowerShell: тепер видаляти треба звичайним способом, через «Установлені програми»
Type: files; Name: "{app}\uninstall.ps1"
Type: files; Name: "{app}\uninstall.cmd"

[Files]
Source: "..\build\AutoHotkey64.exe"; DestDir: "{app}"; DestName: "EnUaSwitcher.exe"; Flags: ignoreversion
Source: "..\build\license.txt"; DestDir: "{app}"; DestName: "AutoHotkey-license.txt"; Flags: ignoreversion
Source: "..\EnUaSwitcher.ahk"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\model\*"; DestDir: "{app}\model"; Flags: ignoreversion
Source: "..\settings.default.ini"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\snippets.default.ini"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\icon.ico"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\LICENSE"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\README.md"; DestDir: "{app}"; Flags: ignoreversion

[Icons]
Name: "{autoprograms}\{cm:Name}"; Filename: "{app}\EnUaSwitcher.exe"; Parameters: """{app}\EnUaSwitcher.ahk"""; WorkingDir: "{app}"; IconFilename: "{app}\icon.ico"

[Run]
Filename: "{app}\EnUaSwitcher.exe"; Parameters: """{app}\EnUaSwitcher.ahk"" /autostart on"; Tasks: autostart
Filename: "{app}\EnUaSwitcher.exe"; Parameters: """{app}\EnUaSwitcher.ahk"" /autostart off"; Tasks: not autostart
Filename: "{app}\EnUaSwitcher.exe"; Parameters: """{app}\EnUaSwitcher.ahk"""; WorkingDir: "{app}"; Description: "{cm:Launch}"; Flags: nowait postinstall

[UninstallRun]
Filename: "{app}\EnUaSwitcher.exe"; Parameters: """{app}\EnUaSwitcher.ahk"" /autostart off"; RunOnceId: "autostart"
Filename: "{app}\EnUaSwitcher.exe"; Parameters: """{app}\EnUaSwitcher.ahk"" /quit"; RunOnceId: "quit"

[UninstallDelete]
Type: files; Name: "{app}\diag.txt"
Type: files; Name: "{app}\error.log"

[Code]
{ Оновлення: запущена програма тримає EnUaSwitcher.exe, тому спершу просимо її завершитися. }
function PrepareToInstall(var NeedsRestart: Boolean): String;
var
  Code: Integer;
begin
  Result := '';
  if FileExists(ExpandConstant('{app}\EnUaSwitcher.exe')) then
    Exec(ExpandConstant('{app}\EnUaSwitcher.exe'), ExpandConstant('"{app}\EnUaSwitcher.ahk" /quit'), '', SW_HIDE, ewWaitUntilTerminated, Code);
end;

{ Налаштування належать користувачеві: без його згоди лишаємо. }
procedure CurUninstallStepChanged(CurUninstallStep: TUninstallStep);
begin
  if CurUninstallStep <> usPostUninstall then
    exit;
  if FileExists(ExpandConstant('{app}\settings.ini')) or FileExists(ExpandConstant('{app}\exceptions.txt')) then
    if SuppressibleMsgBox(CustomMessage('RemoveData'), mbConfirmation, MB_YESNO or MB_DEFBUTTON2, IDNO) = IDYES then
    begin
      DeleteFile(ExpandConstant('{app}\settings.ini'));
      DeleteFile(ExpandConstant('{app}\snippets.ini'));
      DeleteFile(ExpandConstant('{app}\exceptions.txt'));
    end;
  RemoveDir(ExpandConstant('{app}'));
end;
