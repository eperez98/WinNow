Unicode true
RequestExecutionLevel admin
SetCompressor /SOLID lzma

!include "MUI2.nsh"
!include "x64.nsh"
!include "LogicLib.nsh"

!define APP_UNINSTALL_KEY "Software\Microsoft\Windows\CurrentVersion\Uninstall\WinNow"
Name "WinNow 1.7.6B"
OutFile "${SETUP_OUTPUT}"
InstallDir "$PROGRAMFILES64\WinNow"
InstallDirRegKey HKLM "${APP_UNINSTALL_KEY}" "InstallLocation"
ShowInstDetails show
ShowUninstDetails show

VIProductVersion "1.7.6.2"
VIAddVersionKey /LANG=1033 "CompanyName" "Eperez98"
VIAddVersionKey /LANG=1033 "FileDescription" "WinNow 1.7.6B Setup"
VIAddVersionKey /LANG=1033 "FileVersion" "1.7.6.2"
VIAddVersionKey /LANG=1033 "ProductName" "WinNow"
VIAddVersionKey /LANG=1033 "ProductVersion" "1.7.6B"
VIAddVersionKey /LANG=1033 "LegalCopyright" "Eperez98"

!define MUI_ICON "${PAYLOAD_DIR}\app\LOGO\Winnow.ico"
!define MUI_UNICON "${PAYLOAD_DIR}\app\LOGO\Winnow.ico"
!define MUI_WELCOMEFINISHPAGE_BITMAP "welcome.bmp"
!define MUI_ABORTWARNING
!insertmacro MUI_PAGE_WELCOME
!insertmacro MUI_PAGE_DIRECTORY
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_PAGE_FINISH
!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES
!insertmacro MUI_LANGUAGE "English"
!insertmacro MUI_LANGUAGE "Spanish"

LangString IncompatiblePlatform ${LANG_ENGLISH} "WinNow requires 64-bit Windows 10 build 19041 or later."
LangString IncompatiblePlatform ${LANG_SPANISH} "WinNow requiere Windows de 64 bits, a partir de Windows 10 compilacion 19041."

Function .onInit
  ${IfNot} ${RunningX64}
    MessageBox MB_ICONSTOP "$(IncompatiblePlatform)" /SD IDOK
    SetErrorLevel 1
    Abort
  ${EndIf}
  SetRegView 64
  SetShellVarContext all
  ReadRegStr $0 HKLM "Software\Microsoft\Windows NT\CurrentVersion" "CurrentBuildNumber"
  ${If} $0 < 19041
    MessageBox MB_ICONSTOP "$(IncompatiblePlatform)" /SD IDOK
    SetErrorLevel 1
    Abort
  ${EndIf}
FunctionEnd

Section "WinNow"
  SetOutPath "$INSTDIR"
  File /r "${PAYLOAD_DIR}\*"
  WriteUninstaller "$INSTDIR\Uninstall.exe"

  CreateDirectory "$SMPROGRAMS\WinNow"
  CreateShortcut "$SMPROGRAMS\WinNow\WinNow.lnk" "$INSTDIR\WinNow.exe"
  CreateShortcut "$DESKTOP\WinNow (Installed).lnk" "$INSTDIR\WinNow.exe"
  WriteRegStr HKLM "${APP_UNINSTALL_KEY}" "DisplayName" "WinNow"
  WriteRegStr HKLM "${APP_UNINSTALL_KEY}" "DisplayVersion" "1.7.6B"
  WriteRegStr HKLM "${APP_UNINSTALL_KEY}" "Publisher" "Eperez98"
  WriteRegStr HKLM "${APP_UNINSTALL_KEY}" "URLInfoAbout" "https://github.com/eperez98/WinNow"
  WriteRegStr HKLM "${APP_UNINSTALL_KEY}" "InstallLocation" "$INSTDIR"
  WriteRegStr HKLM "${APP_UNINSTALL_KEY}" "DisplayIcon" '"$INSTDIR\WinNow.exe",0'
  WriteRegStr HKLM "${APP_UNINSTALL_KEY}" "UninstallString" '"$INSTDIR\Uninstall.exe"'
  WriteRegStr HKLM "${APP_UNINSTALL_KEY}" "QuietUninstallString" '"$INSTDIR\Uninstall.exe" /S'
  WriteRegDWORD HKLM "${APP_UNINSTALL_KEY}" "NoModify" 1
  WriteRegDWORD HKLM "${APP_UNINSTALL_KEY}" "NoRepair" 1
SectionEnd

Section "Uninstall"
  SetRegView 64
  SetShellVarContext all
  Delete "$SMPROGRAMS\WinNow\WinNow.lnk"
  Delete "$DESKTOP\WinNow (Installed).lnk"
  RMDir "$SMPROGRAMS\WinNow"
  !include "${UNINSTALL_FILES}"
  Delete "$INSTDIR\Uninstall.exe"
  RMDir "$INSTDIR"
  DeleteRegKey HKLM "${APP_UNINSTALL_KEY}"
SectionEnd
