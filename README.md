# 📘 VSCodium Backup & Restore Guide (Windows 11, OneDrive)

This guide explains how to back up and restore your **VSCodium extensions, settings, keybindings, snippets, and tasks** using PowerShell scripts.
All backups are stored in **OneDrive** for safekeeping and cross-device sync.

---
## Before do anything, update PowerShell

```
winget install --id Microsoft.PowerShell --source winget
```

## 📂 What gets backed up

* **Extension list** (`extensions.txt`)
  → A list of all installed extensions.
  → Used to reinstall them later.

* **User settings** (`User` folder)

  * `settings.json` (preferences)
  * `keybindings.json` (shortcuts)
  * `snippets\` (custom snippets)
  * `tasks.json` (if any)

* **ZIP archive**
  → Everything above compressed into `backup-YYYYMMDD-HHMMSS.zip`.
  → Stored in:

  ```
  C:\Users\Cuong\OneDrive\VSCodiumBackups
  ```

---

## 🛠 Setup

1. Place both scripts in your OneDrive:

   ```
   C:\Users\Cuong\OneDrive\vscodium-scripts\
   ```

   * `backup_vscodium.ps1`
   * `restore_vscodium.ps1`

2. Scripts are **PowerShell 5.1–compatible** (Windows default).
   Run them with `powershell -ExecutionPolicy Bypass -File ...`

---

## 💾 Backup Process

**Command:**

```powershell
powershell -ExecutionPolicy Bypass -File "C:\Users\Cuong\OneDrive\vscodium-scripts\backup_vscodium.ps1"
```

**What happens:**

1. Exports extension list to `extensions.txt`.
2. Copies settings from `%APPDATA%\VSCodium\User\`.
3. Compresses everything into `backup-YYYYMMDD-HHMMSS.zip`.
4. Deletes the raw folder (only the ZIP is kept).

**Result:**

```
C:\Users\Cuong\OneDrive\VSCodiumBackups\backup-20250930-002238.zip
```

**Optional:**

* Add `-KeepFolder` if you also want the uncompressed backup folder.

---

## 🔄 Restore Process

### From a ZIP (recommended)

```powershell
powershell -ExecutionPolicy Bypass -File "C:\Users\Cuong\OneDrive\vscodium-scripts\restore_vscodium.ps1" -Source "C:\Users\Cuong\OneDrive\VSCodiumBackups\backup-20250930-002238.zip" -Force
```

### From a folder

```powershell
powershell -ExecutionPolicy Bypass -File "C:\Users\Cuong\OneDrive\vscodium-scripts\restore_vscodium.ps1" -Source "C:\Users\Cuong\OneDrive\VSCodiumBackups\backup-20250930-002238" -Force
```

### Delete folder after restore

```powershell
... -Source "...\backup-20250930-002238" -Force -Cleanup
```

**What happens:**

1. Restores `User` settings into `%APPDATA%\VSCodium\User`.
2. Reinstalls all extensions from `extensions.txt`.
3. Cleans up temporary extracted files.

---

## ⚡ Options

* `-Force` → Overwrites existing settings in `%APPDATA%\VSCodium\User`.
* `-Cleanup` → Deletes source folder after restore.
* `-KeepFolder` (backup only) → Keep both ZIP and raw folder.

---

## 🔑 Notes

* **Close VSCodium before running restore.**
* Extensions are reinstalled via CLI → requires internet connection.
* If you want faster **offline restore**, also back up:

  ```
  %USERPROFILE%\.vscode-oss\extensions
  ```

  (Can be added to backup script if needed.)
* Scripts are written in **plain ASCII** for compatibility with Windows PowerShell 5.1.

---

## 📅 Typical Workflow

1. **Backup before switching devices:**

   ```powershell
   powershell -ExecutionPolicy Bypass -File "...\backup_vscodium.ps1"
   ```

   → Creates ZIP in OneDrive.

2. **Restore on new system:**

   ```powershell
   powershell -ExecutionPolicy Bypass -File "...\restore_vscodium.ps1" -Source "...\backup-YYYYMMDD-HHMMSS.zip" -Force
   ```

3. Launch VSCodium → your extensions and settings are back. 🚀

---

✅ With this setup, you’ll never lose your VSCodium configuration again — everything is synced and restorable with a single command.