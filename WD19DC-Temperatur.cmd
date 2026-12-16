@echo off
setlocal
set "WD19_LAUNCHER=%~f0"
powershell.exe -NoLogo -NoProfile -Command "$ErrorActionPreference='Stop'; $p=(Get-Command pwsh.exe -ErrorAction Stop).Source; $s=[IO.File]::ReadAllText($env:WD19_LAUNCHER); $m=[regex]::Match($s,'(?m)^:WD19_SCRIPT\r?$'); if(-not $m.Success){throw 'Messskript fehlt'}; $code=$s.Substring($m.Index+$m.Length); $enc=[Convert]::ToBase64String([Text.Encoding]::Unicode.GetBytes($code)); Start-Process -FilePath $p -Verb RunAs -ArgumentList @('-NoLogo','-NoProfile','-NoExit','-EncodedCommand',$enc)"
if errorlevel 1 pause
exit /b
:WD19_SCRIPT
$Host.UI.RawUI.WindowTitle = 'WD19DC - Temperaturmessung (10 Sekunden)'
Write-Host 'WD19DC - Temperaturmessung | Kanal 6 | alle 10 Sekunden'
Write-Host 'Strg+C beendet die Messung. Fenster schliessen beendet PowerShell.'
Write-Host ''
try {
    $ns = 'root\dcim\sysman\diagnostics'
    $d = Get-CimInstance -Namespace $ns -ClassName LegacyDiags -ErrorAction Stop |
        Where-Object Active | Select-Object -First 1
    if (-not $d) { throw 'Keine aktive LegacyDiags-Instanz' }
    while ($true) {
        $r = Invoke-CimMethod -InputObject $d -MethodName Execute -Arguments @{
            EaxLen = [uint32]4
            EaxVal = [byte[]](0xA3,0x10,0,0)
            EbxLen = [uint32]4
            EbxVal = [byte[]](6,0,0,0)
            EcxLen = [uint32]4
            EcxVal = [byte[]](0,0,0,0)
            EdxLen = [uint32]4
            EdxVal = [byte[]](0,0,0,0)
        } -ErrorAction Stop
        $raw = [BitConverter]::ToUInt32($r.EaxVal,0)
        $time = Get-Date -Format 'HH:mm:ss'
        if ($raw -eq 0) {
            "$time | WD19DC | Kein Messwert"
        } elseif ($raw -lt 128) {
            "$time | WD19DC | $raw $([char]0x00B0)C"
        } else {
            "$time | WD19DC | Ungueltiger Messwert"
        }
        Start-Sleep -Seconds 10
    }
} catch {
    Write-Host 'Temperaturabfrage fehlgeschlagen. Messung beendet.' -ForegroundColor Red
}
