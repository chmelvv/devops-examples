#Requires -RunAsAdministrator
# powershell -ExecutionPolicy Bypass -File .\helm_setup.ps1
$ErrorActionPreference = "Stop"

# 1. Define paths (update $zipPath if the archive is located elsewhere, e.g., "$HOME\Downloads\helm-v4.3.2-windows-amd64.zip")
$zipPath    = "C:\PATH TO HELM ZIP\helm-v4.3.2-windows-amd64.zip"
$installDir = "C:\Program Files\helm"
$tempDir    = Join-Path $env:TEMP "helm-extract-$(Get-Random)"

if (-not (Test-Path $zipPath)) {
    Write-Error "Archive not found at path: $zipPath"
}

try {
    # 2. Extract the archive to a temporary folder and locate helm.exe
    Write-Host "Extracting $zipPath..." -ForegroundColor Cyan
    Expand-Archive -Path $zipPath -DestinationPath $tempDir -Force

    $helmExe = Get-ChildItem -Path $tempDir -Filter "helm.exe" -Recurse | Select-Object -First 1
    if (-not $helmExe) {
        Write-Error "helm.exe was not found inside the archive."
    }

    # 3. Create the target directory and copy helm.exe
    if (-not (Test-Path $installDir)) {
        New-Item -ItemType Directory -Path $installDir -Force | Out-Null
    }
    Copy-Item -Path $helmExe.FullName -Destination (Join-Path $installDir "helm.exe") -Force
    Write-Host "Copied to $installDir\helm.exe" -ForegroundColor Green

    # 4. Add C:\Program Files\helm to the system Path variable (avoiding duplicates)
    $currentPath = [Environment]::GetEnvironmentVariable("Path", "Machine")
    $pathEntries = $currentPath -split ";" | Where-Object { $_ -ne "" }

    if ($pathEntries -notcontains $installDir) {
        $newPath = ($pathEntries + $installDir) -join ";"
        [Environment]::SetEnvironmentVariable("Path", $newPath, "Machine")
        Write-Host "Added '$installDir' to the system Path." -ForegroundColor Green
    } else {
        Write-Host "'$installDir' is already present in the system Path." -ForegroundColor Yellow
    }
}
finally {
    # 5. Clean up the temporary extraction directory
    if (Test-Path $tempDir) {
        Remove-Item -Path $tempDir -Recurse -Force
    }
}

Write-Host "`nDone! Restart your terminal (cmd or PowerShell) and run: helm version" -ForegroundColor Cyan