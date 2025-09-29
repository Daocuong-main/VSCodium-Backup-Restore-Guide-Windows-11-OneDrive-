param(
  [Parameter(Mandatory=$true)]
  [string]$Source,      # Path to backup folder or .zip
  [switch]$Force,       # Overwrite existing settings
  [switch]$Cleanup      # If Source is a folder, delete it after restore
)

function Get-CodiumPath {
  $candidates = @(
    "codium"
    (Join-Path $env:LOCALAPPDATA "VSCodium\VSCodium.exe")
    (Join-Path ${env:ProgramFiles} "VSCodium\VSCodium.exe")
    (Join-Path ${env:ProgramFiles(x86)} "VSCodium\VSCodium.exe")
  )
  foreach ($c in $candidates) {
    try {
      $item = Get-Command $c -ErrorAction Stop
      return $item.Source
    } catch {}
    if (Test-Path $c) { return $c }
  }
  throw "Could not find VSCodium CLI. Ensure VSCodium is installed or 'codium' is on PATH."
}

$ErrorActionPreference = "Stop"
Write-Host "Make sure VSCodium is CLOSED before continuing..."

$srcDir = $Source
$tempDir = $null
$sourceIsFolder = $false

if (Test-Path $Source -PathType Leaf) {
  $lower = $Source.ToLower()
  if ($lower.EndsWith(".zip")) {
    $tempDir = Join-Path $env:TEMP ("vscodium-restore-" + (Get-Date -Format "yyyyMMdd-HHmmss"))
    New-Item -ItemType Directory -Path $tempDir -Force | Out-Null
    Expand-Archive -Path $Source -DestinationPath $tempDir -Force

    # If contents are directly in ZIP root, just use tempDir
    if (Test-Path (Join-Path $tempDir "extensions.txt")) {
      $srcDir = $tempDir
    } else {
      # Otherwise look for backup-* folder inside
      $inner = Get-ChildItem -Directory $tempDir | Where-Object { $_.Name -like "backup-*" } | Select-Object -First 1
      if ($inner) {
        $srcDir = $inner.FullName
      } else {
        throw "Could not find extensions.txt or a backup-* folder inside the ZIP."
      }
    }
  } else {
    throw "Source is a file but not a .zip. Provide a backup folder or .zip."
  }
}
elseif (Test-Path $Source -PathType Container) {
  $sourceIsFolder = $true
}
else {
  throw "Source path not found. Provide a valid backup folder or .zip."
}

Write-Host ("Using backup source: {0}" -f $srcDir)

$extList = Join-Path $srcDir "extensions.txt"
$userSrc = Join-Path $srcDir "User"
$userDest = Join-Path $env:APPDATA "VSCodium\User"
if (-not (Test-Path $userDest)) {
  New-Item -ItemType Directory -Path $userDest -Force | Out-Null
}

# 1) Restore settings
if (Test-Path $userSrc) {
  Write-Host ("Restoring settings to {0} ..." -f $userDest)
  Copy-Item -Path (Join-Path $userSrc "*") -Destination $userDest -Recurse -Force:$Force.IsPresent
  Write-Host "Settings restored."
} else {
  Write-Warning "User settings folder not found in backup — skipping settings restore."
}

# 2) Restore extensions
if (Test-Path $extList) {
  $codium = Get-CodiumPath
  Write-Host ("Installing extensions from {0} ..." -f $extList)
  Get-Content $extList | ForEach-Object {
    $ext = $_.Trim()
    if ($ext) {
      try {
        & $codium --install-extension $ext | Out-Null
        Write-Host ("  Installed: {0}" -f $ext)
      } catch {
        Write-Warning ("  Failed to install {0}: {1}" -f $ext, $_.Exception.Message)
      }
    }
  }
  Write-Host "Extensions processed."
} else {
  Write-Warning "extensions.txt not found — skipping extension install."
}

# 3) Cleanup
if ($tempDir) {
  Remove-Item $tempDir -Recurse -Force -ErrorAction SilentlyContinue
  Write-Host "Cleaned extracted temp."
}
if ($sourceIsFolder -and $Cleanup.IsPresent) {
  try {
    Remove-Item $Source -Recurse -Force
    Write-Host ("Deleted source folder: {0}" -f $Source)
  } catch {
    Write-Warning ("Could not delete source folder ({0}): {1}" -f $Source, $_.Exception.Message)
  }
}

Write-Host "Restore complete. Launch VSCodium to confirm."
