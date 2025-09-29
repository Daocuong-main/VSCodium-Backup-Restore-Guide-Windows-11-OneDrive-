param(
  [string]$BackupRoot = "C:\Users\Cuong\OneDrive\VSCodiumBackups",
  [switch]$KeepFolder  # set this if you ALSO want to keep the raw folder
)

function Get-CodiumPath {
  $candidates = @(
    "codium"
    (Join-Path $env:LOCALAPPDATA "VSCodium\VSCodium.exe")
    (Join-Path ${env:ProgramFiles} "VSCodium\VSCodium.exe")
    (Join-Path ${env:ProgramFiles(x86)} "VSCodium\VSCodium.exe")
  )
  foreach ($c in $candidates) {
    try { $item = Get-Command $c -ErrorAction Stop; return $item.Source } catch {}
    if (Test-Path $c) { return $c }
  }
  throw "Could not find VSCodium CLI. Ensure VSCodium is installed or 'codium' is on PATH."
}

$ErrorActionPreference = "Stop"

$codium   = Get-CodiumPath
$userDir  = Join-Path $env:APPDATA "VSCodium\User"
$timestamp = Get-Date -Format "yyyyMMdd-HHmmss"

$backupDir = Join-Path $BackupRoot "backup-$timestamp"
New-Item -ItemType Directory -Path $backupDir -Force | Out-Null
Write-Host "Backing up to $backupDir"

# 1) Extensions
$extList = Join-Path $backupDir "extensions.txt"
& $codium --list-extensions | Sort-Object | Set-Content -Path $extList
Write-Host "Exported extensions."

# 2) Settings
$settingsDest = Join-Path $backupDir "User"
Copy-Item -Path $userDir -Destination $settingsDest -Recurse -Force
Write-Host "Copied settings."

# 3) Zip
$zipPath = "$backupDir.zip"
Compress-Archive -Path (Join-Path $backupDir '*') -DestinationPath $zipPath -Force
Write-Host "Created ZIP: $zipPath"

# 4) Remove raw folder unless requested to keep
if (-not $KeepFolder.IsPresent) {
  Remove-Item $backupDir -Recurse -Force
  Write-Host "Removed raw folder: $backupDir"
} else {
  Write-Host "Kept raw folder (because -KeepFolder was specified)."
}

Write-Host "`n Done! Backup saved in OneDrive as ZIP."
