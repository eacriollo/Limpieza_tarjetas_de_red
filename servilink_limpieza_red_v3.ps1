<# 
.SYNOPSIS
  Herramienta ServiLink para limpiar perfiles de red y dejar la PC lista para pruebas técnicas.

.DESCRIPTION
  Automatiza tareas comunes de diagnóstico/preparación:
  - elimina perfiles WiFi guardados
  - limpia perfiles de red numerados de Windows (Red 1, Red 2, etc.)
  - limpia caché DNS, ARP y NetBIOS
  - resetea Winsock e IP
  - opcionalmente deshabilita/habilita adaptadores
  - opcionalmente ejecuta limpieza profunda con netcfg -d

.NOTES
  Ejecutar como Administrador.
  Algunas acciones requieren reinicio para completarse.
#>

[CmdletBinding()]
param(
    [switch]$DeepClean,
    [switch]$RestartAtEnd,
    [string]$OutputFolder = "$env:USERPROFILE\Desktop\ServiLink_Reportes"
)

$ErrorActionPreference = "Continue"

function Write-Section {
    param([string]$Text)
    Write-Host ""
    Write-Host ("=" * 72) -ForegroundColor DarkCyan
    Write-Host $Text -ForegroundColor Cyan
    Write-Host ("=" * 72) -ForegroundColor DarkCyan
}

function Write-Ok { param([string]$Text) Write-Host "[OK] $Text" -ForegroundColor Green }
function Write-Warn2 { param([string]$Text) Write-Host "[WARN] $Text" -ForegroundColor Yellow }
function Write-Err2 { param([string]$Text) Write-Host "[ERROR] $Text" -ForegroundColor Red }

function Test-IsAdmin {
    $currentIdentity = [Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = New-Object Security.Principal.WindowsPrincipal($currentIdentity)
    return $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}

function Safe-Run {
    param(
        [Parameter(Mandatory=$true)][string]$Description,
        [Parameter(Mandatory=$true)][scriptblock]$Action
    )
    try {
        & $Action
        Write-Ok $Description
        return $true
    }
    catch {
        Write-Err2 "$Description -> $($_.Exception.Message)"
        return $false
    }
}

if (-not (Test-IsAdmin)) {
    Write-Host ""
    Write-Err2 "Este script debe ejecutarse como Administrador."
    Write-Host "Abre PowerShell como administrador y vuelve a ejecutar el script."
    exit 1
}

$timestamp = Get-Date -Format "yyyy-MM-dd_HH-mm-ss"
New-Item -ItemType Directory -Path $OutputFolder -Force | Out-Null
$reportPath = Join-Path $OutputFolder "ServiLink_Limpieza_Red_$timestamp.txt"

Start-Transcript -Path $reportPath -Force | Out-Null

Write-Section "SERVILINK - LIMPIEZA Y PREPARACION DE RED"
Write-Host "Equipo: $env:COMPUTERNAME"
Write-Host "Usuario: $env:USERNAME"
Write-Host "Fecha: $(Get-Date)"
Write-Host "DeepClean: $DeepClean"
Write-Host "RestartAtEnd: $RestartAtEnd"
Write-Host "Reporte: $reportPath"

Write-Section "ESTADO INICIAL DE ADAPTADORES"
try {
    Get-NetAdapter | Sort-Object Status, Name | Format-Table -Auto Name, InterfaceDescription, Status, LinkSpeed, MacAddress
}
catch {
    Write-Warn2 "No se pudo leer Get-NetAdapter."
}

Write-Section "1) ELIMINANDO PERFILES WIFI"
try {
    $wifiProfilesRaw = netsh wlan show profiles 2>&1
    $wifiProfileLines = $wifiProfilesRaw | Select-String ":\s"
    $wifiNames = @()

    foreach ($line in $wifiProfileLines) {
        $name = ($line.ToString() -split ":", 2)[1].Trim()
        if ($name) { $wifiNames += $name }
    }

    $wifiNames = $wifiNames | Sort-Object -Unique

    if ($wifiNames.Count -eq 0) {
        Write-Warn2 "No se encontraron perfiles WiFi guardados."
    } else {
        foreach ($profile in $wifiNames) {
            try {
                netsh wlan delete profile name="$profile" | Out-Null
                Write-Ok "Perfil WiFi eliminado: $profile"
            }
            catch {
                Write-Warn2 "No se pudo eliminar el perfil WiFi: $profile"
            }
        }
    }
}
catch {
    Write-Warn2 "No se pudo consultar/eliminar perfiles WiFi."
}

Write-Section "2) LIMPIANDO PERFILES DE RED NUMERADOS DE WINDOWS"
Safe-Run -Description "Eliminando NetworkList\\Profiles" -Action {
    if (Test-Path 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\NetworkList\Profiles') {
        Remove-Item 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\NetworkList\Profiles' -Recurse -Force
    }
}
Safe-Run -Description "Eliminando NetworkList\\Signatures" -Action {
    if (Test-Path 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\NetworkList\Signatures') {
        Remove-Item 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\NetworkList\Signatures' -Recurse -Force
    }
}

Write-Section "3) LIMPIANDO CACHE DE RED"
Safe-Run -Description "Limpieza DNS" -Action { ipconfig /flushdns | Out-Null }
Safe-Run -Description "Limpieza ARP" -Action { arp -d * | Out-Null }
Safe-Run -Description "Recarga nombres NetBIOS" -Action { nbtstat -R | Out-Null }
Safe-Run -Description "Reanuncio nombres NetBIOS" -Action { nbtstat -RR | Out-Null }

Write-Section "4) RESETEANDO STACK DE RED"
Safe-Run -Description "Reset Winsock" -Action { netsh winsock reset | Out-Null }
Safe-Run -Description "Reset IP" -Action { netsh int ip reset | Out-Null }

Write-Section "5) DESHABILITAR / HABILITAR ADAPTADORES FISICOS"
try {
    $physicalAdapters = Get-NetAdapter -Physical | Where-Object { $_.Name -notmatch 'Bluetooth|Virtual|VPN|Loopback|Hyper-V|VMware|VirtualBox|vEthernet' }
    if ($physicalAdapters) {
        foreach ($adapter in $physicalAdapters) {
            try {
                Disable-NetAdapter -Name $adapter.Name -Confirm:$false -ErrorAction Stop
                Start-Sleep -Seconds 2
                Enable-NetAdapter -Name $adapter.Name -Confirm:$false -ErrorAction Stop
                Write-Ok "Adaptador reiniciado: $($adapter.Name)"
            }
            catch {
                Write-Warn2 "No se pudo reiniciar el adaptador: $($adapter.Name)"
            }
        }
    } else {
        Write-Warn2 "No se encontraron adaptadores fisicos para reiniciar."
    }
}
catch {
    Write-Warn2 "No se pudo enumerar adaptadores fisicos."
}

if ($DeepClean) {
    Write-Section "6) LIMPIEZA PROFUNDA (NETCFG -D)"
    Write-Warn2 "Se ejecutara netcfg -d. Esto reinstala adaptadores y puede quitar virtuales/VPN."
    Safe-Run -Description "Limpieza profunda netcfg -d" -Action { netcfg -d | Out-Null }
} else {
    Write-Host "DeepClean no fue solicitado. Se omitio netcfg -d." -ForegroundColor DarkGray
}

Write-Section "7) VALIDACION FINAL"
try {
    Write-Host "Adaptadores:"
    Get-NetAdapter | Sort-Object Status, Name | Format-Table -Auto Name, Status, LinkSpeed, MacAddress

    Write-Host ""
    Write-Host "Perfiles WiFi restantes:"
    netsh wlan show profiles

    Write-Host ""
    Write-Host "IP actual:"
    ipconfig
}
catch {
    Write-Warn2 "No se pudo mostrar toda la validacion final."
}

Write-Section "RESUMEN TECNICO"
Write-Host "La PC quedo preparada para pruebas de instalacion/reparacion."
Write-Host "Se recomienda reiniciar el equipo antes de empezar pruebas con un ONT/router nuevo."
Write-Host ""
Write-Host "ServiLink"
Write-Host '  Tel: 0979079074'



Stop-Transcript | Out-Null

Write-Host ""
Write-Ok "Reporte guardado en: $reportPath"

if ($RestartAtEnd) {
    Write-Warn2 "El equipo se reiniciara en 10 segundos..."
    shutdown /r /t 10
} else {
    Write-Warn2 "Reinicia el equipo manualmente para completar la limpieza."
}
