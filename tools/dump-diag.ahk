; Просить запущений EnUa Switcher зберегти діагностику в diag.txt (без перезапуску скрипта).
; Запуск: AutoHotkey64.exe dump-diag.ahk
#Requires AutoHotkey v2.0
#NoTrayIcon
DetectHiddenWindows(true)
SetTitleMatchMode(2)
main := WinExist("EnUaSwitcher.ahk ahk_class AutoHotkey")
if !main
    ExitApp(2)
PostMessage(0x8001, 0, 0, , "ahk_id " main)
ExitApp(0)
