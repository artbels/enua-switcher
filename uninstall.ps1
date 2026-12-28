# АнУк перемикач (EnUa Switcher): видалення.
# Зупиняє програму, прибирає її з автозапуску (завдання в Планувальнику та ярлик) й видаляє файли програми.
# Ваші settings.ini, snippets.ini та exceptions.txt лишає; з параметром -All видаляє й їх разом із текою.
# AutoHotkey не чіпає: його можна прибрати окремо через «Програми та компоненти».
param(
    [string]$Dir = (Join-Path $env:LOCALAPPDATA 'EnUaSwitcher'),
    [switch]$All
)

function Uninstall-EnUaSwitcher {
    $ErrorActionPreference = 'Stop'
    $Dir = [IO.Path]::GetFullPath($Dir).TrimEnd('\')
    if (-not (Test-Path (Join-Path $Dir 'EnUaSwitcher.ahk'))) {
        Write-Host "У теці $Dir немає АнУк перемикача." -ForegroundColor Yellow
        return
    }
    $script = Join-Path $Dir 'EnUaSwitcher.ahk'

    Get-CimInstance Win32_Process -Filter "Name like 'AutoHotkey%'" |
        Where-Object { $_.CommandLine -like "*$script*" } |
        ForEach-Object { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue }

    $lnk = Join-Path ([Environment]::GetFolderPath('Startup')) 'EnUaSwitcher.lnk'
    if (Test-Path $lnk) {
        $target = (New-Object -ComObject WScript.Shell).CreateShortcut($lnk).TargetPath
        if ($target -eq $script) { Remove-Item $lnk -Force }
    }
    $task = Get-ScheduledTask -TaskName 'EnUaSwitcher' -TaskPath '\' -ErrorAction SilentlyContinue
    if ($task -and $task.Actions[0].Arguments -like "*$script*") {
        Unregister-ScheduledTask -InputObject $task -Confirm:$false
    }

    if ($All) {
        Set-Location $env:TEMP
        Remove-Item -Recurse -Force $Dir
        Write-Host "АнУк перемикач видалено разом із налаштуваннями: $Dir" -ForegroundColor Green
        return
    }
    $keep = 'settings.ini', 'snippets.ini', 'exceptions.txt'
    Get-ChildItem -Path $Dir -Force | Where-Object { $keep -notcontains $_.Name } | Remove-Item -Recurse -Force
    Write-Host "АнУк перемикач видалено. Ваші налаштування лишилися в $Dir (щоб прибрати й їх: uninstall.ps1 -All або видаліть теку)." -ForegroundColor Green
}

Uninstall-EnUaSwitcher
