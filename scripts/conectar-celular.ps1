# Connects the phone over Wi-Fi and lets it reach the local POS (port 3000).
#   -Preparar   Android 10 or older: run once with the USB cable plugged in.
param(
    [Parameter(Mandatory = $true)][string]$Ip,
    [int]$Puerto = 5555,
    [switch]$Preparar
)

$adb = Join-Path $env:LOCALAPPDATA 'Android\Sdk\platform-tools\adb.exe'
if (-not (Test-Path $adb)) { Write-Host "No se encuentra ADB en $adb"; exit 1 }
$device = "${Ip}:$Puerto"

if ($Preparar) {
    & $adb -d tcpip $Puerto
    if ($LASTEXITCODE -ne 0) {
        Write-Host 'No se detecta el celular por cable. Revisa el cable y acepta el permiso en la pantalla.'
        exit 1
    }
    Start-Sleep -Seconds 3
}

# The phone's Wi-Fi may be asleep and miss the first tries.
# "adb connect" can answer 0 even when it fails: ask the phone itself.
$state = $null
for ($try = 1; $try -le 4 -and $state -ne 'device'; $try++) {
    ping.exe -n 1 -w 1000 $Ip | Out-Null
    & $adb connect $device
    $state = & $adb -s $device get-state
    if ($state -ne 'device') { Start-Sleep -Seconds 1 }
}
if ($state -ne 'device') {
    Write-Host "No se pudo conectar con $device. Enciende la pantalla del celular y revisa la IP y que ambos usen la misma red Wi-Fi."
    exit 1
}

& $adb -s $device reverse tcp:3000 tcp:3000
if ($LASTEXITCODE -ne 0) {
    Write-Host 'Celular conectado, pero no se pudo abrir el paso hacia el POS (adb reverse).'
    exit 1
}
Write-Host 'Listo: celular conectado por Wi-Fi. Ya puedes quitar el cable.'
