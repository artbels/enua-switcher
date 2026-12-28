# Перевіряє зібраний установник: встановлення, запуск, автозапуск, оновлення поверх запущеної програми, видалення.
# Працює в GitHub Actions на чистій машині. На своєму комп'ютері не запускайте: він замінить ваш автозапуск.
param([Parameter(Mandatory)][string]$Setup)
$ErrorActionPreference = 'Stop'
$app = Join-Path $env:LOCALAPPDATA 'EnUaSwitcher'
$fails = 0

function Check([string]$what, [bool]$ok) {
    if ($ok) { Write-Host "PASS  $what" } else { Write-Host "FAIL  $what"; $script:fails++ }
}
function Running { @(Get-CimInstance Win32_Process -Filter "Name='EnUaSwitcher.exe'" | Where-Object { $_.CommandLine -like '*EnUaSwitcher.ahk*' }) }
function Task { Get-ScheduledTask -TaskName 'EnUaSwitcher' -ErrorAction SilentlyContinue }
function Run-Setup([string]$file, [string[]]$more) {
    $p = Start-Process -FilePath $file -ArgumentList (@('/VERYSILENT', '/SUPPRESSMSGBOXES', '/NORESTART') + $more) -PassThru
    if (-not $p.WaitForExit(120000)) { $p.Kill(); throw "$file не завершився за 2 хвилини" }
    Start-Sleep -Seconds 4
    return $p.ExitCode
}

Check 'встановлення завершилося без помилки' ((Run-Setup $Setup @("/LOG=$env:TEMP\setup1.log")) -eq 0)
foreach ($f in 'EnUaSwitcher.exe', 'EnUaSwitcher.ahk', 'AutoHotkey-license.txt', 'model\words-uk.txt', 'model\start-uk.txt', 'icon.ico') {
    Check "файл $f на місці" (Test-Path (Join-Path $app $f))
}
$first = Running
Check 'програма запущена, одна копія' ($first.Count -eq 1)
Check 'налаштування створено зі зразка' (Test-Path (Join-Path $app 'settings.ini'))
$t = Task
Check 'завдання автозапуску є' ($null -ne $t)
Check 'завдання веде на встановлену програму' ($t -and $t.Actions[0].Execute -eq (Join-Path $app 'EnUaSwitcher.exe') -and $t.Actions[0].Arguments -like "*$app\EnUaSwitcher.ahk*")

Add-Content -Path (Join-Path $app 'settings.ini') -Value '; my note' -Encoding UTF8
Check 'оновлення поверх запущеної програми' ((Run-Setup $Setup @("/LOG=$env:TEMP\setup2.log")) -eq 0)
$second = Running
Check 'після оновлення працює нова копія, одна' ($second.Count -eq 1 -and $second[0].ProcessId -ne $first[0].ProcessId)
Check 'оновлення не зачепило налаштування' ((Get-Content (Join-Path $app 'settings.ini') -Raw) -like '*my note*')

Check 'встановлення без автозапуску' ((Run-Setup $Setup @('/TASKS=""')) -eq 0)
Check 'завдання автозапуску прибрано' ($null -eq (Task))
Check 'автозапуск знову увімкнено' ((Run-Setup $Setup @('/TASKS="autostart"')) -eq 0 -and $null -ne (Task))

$un = Get-ChildItem $app -Filter 'unins*.exe' | Select-Object -First 1
Check 'видалення завершилося без помилки' ((Run-Setup $un.FullName @()) -eq 0)
Check 'програму зупинено' ((Running).Count -eq 0)
Check 'завдання автозапуску видалено' ($null -eq (Task))
Check 'файли програми видалено' (-not (Test-Path (Join-Path $app 'EnUaSwitcher.exe')) -and -not (Test-Path (Join-Path $app 'model')))
Check 'налаштування користувача лишилися' (Test-Path (Join-Path $app 'settings.ini'))

if (Test-Path (Join-Path $app 'error.log')) { Get-Content (Join-Path $app 'error.log') }
if ($fails) { Write-Host "Не пройдено: $fails"; exit 1 }
Write-Host 'Усі перевірки пройдено'
