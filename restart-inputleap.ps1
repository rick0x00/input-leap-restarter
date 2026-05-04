# Restart Input Leap service and open the GUI

$serviceName = "InputLeap"
$appPath = "C:\Program Files\InputLeap\input-leap.exe"

# Check admin permission
$currentUser = [Security.Principal.WindowsIdentity]::GetCurrent()
$principal = New-Object Security.Principal.WindowsPrincipal($currentUser)
$isAdmin = $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)

# Relaunch as administrator if needed
if (-not $isAdmin) {
    Start-Process powershell.exe -Verb RunAs -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File `"$PSCommandPath`""
    exit
}

Write-Host "Stopping Input Leap processes..."

Get-Process | Where-Object {
    $_.ProcessName -match "^input-leap"
} | Stop-Process -Force -ErrorAction SilentlyContinue

Start-Sleep -Seconds 2

Write-Host "Restarting Input Leap service..."

$service = Get-Service -Name $serviceName -ErrorAction SilentlyContinue

if (-not $service) {
    Write-Host "Service '$serviceName' not found."
    exit 1
}

if ($service.Status -eq "Running") {
    Restart-Service -Name $serviceName -Force
} else {
    Start-Service -Name $serviceName
}

Start-Sleep -Seconds 2

$service = Get-Service -Name $serviceName

if ($service.Status -ne "Running") {
    Write-Host "Service failed to start. Current status: $($service.Status)"
    exit 1
}

Write-Host "Service is running."

if (-not (Test-Path $appPath)) {
    Write-Host "Input Leap GUI not found at: $appPath"
    exit 1
}

Write-Host "Opening Input Leap..."

Start-Process -FilePath $appPath

Write-Host "Done."
