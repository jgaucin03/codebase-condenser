<#
RepoCleanup.ps1 (fixed)
- Put code in /src
- Put setup in /setup/windows|linux|macos
- Merge all .md (except CODEBASE.md) into single root README.md
- Remove emojis from text files (PS5/.NET compatible)
- Remove legacy /os after migration
- Create install.py router and minimal platform installers if missing
- Git-safe: fallback to normal FS ops when files aren’t tracked

USAGE:
  .\RepoCleanup.ps1 -DryRun
  .\RepoCleanup.ps1
  .\RepoCleanup.ps1 -Backup

PARAMS:
  -RepoRoot : root directory (default: current)
  -DryRun   : print actions only
  -NoGit    : skip git even if available
  -Backup   : copy deleted/overwritten files to ./_backup
#>

[CmdletBinding()]
param(
  [string]$RepoRoot = (Get-Location).Path,
  [switch]$DryRun,
  [switch]$NoGit,
  [switch]$Backup
)

# ----------------- Helpers -----------------
function Write-Step { param([string]$Message) Write-Host "==> $Message" -ForegroundColor Cyan }
function Write-Do   { param([string]$Message) if($DryRun){ Write-Host "[DRYRUN] $Message" -ForegroundColor Yellow } else { Write-Host "$Message" } }

function New-DirectoryIfMissing {
  param([string]$Path)
  if(Test-Path $Path){ return }
  if($DryRun){ Write-Host "[DRYRUN] mkdir $Path" -ForegroundColor Yellow }
  else { New-Item -ItemType Directory -Force -Path $Path | Out-Null }
}

function Test-GitAvailable {
  if($NoGit){ return $false }
  $git = Get-Command git -ErrorAction SilentlyContinue
  if(-not $git){ return $false }
  try {
    git -C $RepoRoot rev-parse --is-inside-work-tree *> $null
    return ($LASTEXITCODE -eq 0)
  } catch { return $false }
}
$UseGit = Test-GitAvailable

function Test-GitTracked {
  param([string]$Path)
  if(-not $UseGit){ return $false }
  try{
    git -C $RepoRoot ls-files --error-unmatch "$Path" *> $null
    return ($LASTEXITCODE -eq 0)
  } catch { return $false }
}

function Move-Safe {
  param([string]$From,[string]$ToDir)
  if(-not (Test-Path $From)){ return }
  New-DirectoryIfMissing $ToDir
  $dest = Join-Path $ToDir (Split-Path $From -Leaf)
  $tracked = Test-GitTracked -Path (Resolve-Path $From).Path
  if($UseGit -and $tracked){
    if($DryRun){ Write-Host "[DRYRUN] git mv `"$From`" `"$dest`"" -ForegroundColor Yellow }
    else { git mv "$From" "$dest" | Out-Null }
  } else {
    if($DryRun){ Write-Host "[DRYRUN] Move-Item `"$From`" `"$dest`"" -ForegroundColor Yellow }
    else { Move-Item -Force "$From" "$dest" }
  }
}

function Remove-Safe {
  param([string]$Path)
  if(-not (Test-Path $Path)){ return }
  if($Backup){
    $backupDir = Join-Path $RepoRoot "_backup"
    New-DirectoryIfMissing $backupDir
    $bn = Split-Path $Path -Leaf
    $bk = Join-Path $backupDir $bn
    if($DryRun){ Write-Host "[DRYRUN] backup $bn -> _backup" -ForegroundColor Yellow }
    else {
      if(Test-Path $Path -PathType Container){ Copy-Item -Recurse -Force "$Path" "$bk" }
      else { Copy-Item -Force "$Path" "$bk" }
    }
  }
  $tracked = Test-GitTracked -Path (Resolve-Path $Path).Path
  if(Test-Path $Path -PathType Container){
    if($DryRun){ Write-Host "[DRYRUN] Remove-Item -Recurse -Force `"$Path`"" -ForegroundColor Yellow }
    else { Remove-Item -Recurse -Force "$Path" }
    return
  }
  if($UseGit -and $tracked){
    if($DryRun){ Write-Host "[DRYRUN] git rm -f `"$Path`"" -ForegroundColor Yellow }
    else { git rm -f "$Path" | Out-Null }
  } else {
    if($DryRun){ Write-Host "[DRYRUN] Remove-Item -Force `"$Path`"" -ForegroundColor Yellow }
    else { Remove-Item -Force "$Path" }
  }
}

function Write-File {
  param([string]$Path,[string]$Content,[switch]$OnlyIfMissing)
  if($OnlyIfMissing -and (Test-Path $Path)){ return }
  $dir = Split-Path $Path -Parent
  New-DirectoryIfMissing $dir
  if($DryRun){ Write-Host "[DRYRUN] write file: $Path" -ForegroundColor Yellow }
  else { Set-Content -Path $Path -Value $Content -Encoding UTF8 }
}

function Append-ToFile {
  param([string]$Path,[string]$Content)
  $dir = Split-Path $Path -Parent
  New-DirectoryIfMissing $dir
  if($DryRun){ Write-Host "[DRYRUN] append to: $Path" -ForegroundColor Yellow }
  else { Add-Content -Path $Path -Value $Content -Encoding UTF8 }
}

function Add-ToReadme {
  param([string]$Readme,[string[]]$Files)
  if(-not $Files -or $Files.Count -eq 0){ return }
  if($DryRun){
    Write-Host "[DRYRUN] merge into ${Readme}:" -ForegroundColor Yellow
    $Files | ForEach-Object { Write-Host "  - $_" -ForegroundColor DarkYellow }
    return
  }
  if(-not (Test-Path $Readme)){ Set-Content -Encoding UTF8 -Path $Readme -Value "# README`r`n" }
  Add-Content -Encoding UTF8 -Path $Readme -Value "`r`n<!-- ===== AUTOMERGE: START ===== -->"
  foreach($f in $Files){
    try{
      $name = Split-Path $f -Leaf
      $content = Get-Content -Raw -Encoding UTF8 $f
      Add-Content -Encoding UTF8 -Path $Readme -Value "`r`n`r`n---`r`n`r`n# From: ${name}`r`n"
      Add-Content -Encoding UTF8 -Path $Readme -Value $content
    } catch {
      Write-Warning "Failed to merge ${f} : ${_}"
    }
  }
  Add-Content -Encoding UTF8 -Path $Readme -Value "`r`n<!-- ===== AUTOMERGE: END ===== -->`r`n"
}

# Emoji stripper – PS5/.NET safe:
# Removes surrogate-pair emoji blocks + ZWJ + variation selectors
# Pattern parts:
#   [\uD800-\uDBFF][\uDC00-\uDFFF]  -> any surrogate pair (covers most emoji)
#   \u200D                          -> zero-width joiner
#   [\uFE0E\uFE0F]                  -> text/emoji variation selectors
$EmojiRegex = [System.Text.RegularExpressions.Regex]::new('([\uD800-\uDBFF][\uDC00-\uDFFF])|\u200D|[\uFE0E\uFE0F]', 'Singleline')

function Strip-Emojis-InFile {
  param([string]$Path)
  try{
    $raw = Get-Content -Raw -Encoding UTF8 -ErrorAction Stop $Path
  } catch { return }
  $new = $EmojiRegex.Replace($raw, '')
  if($new -ne $raw){
    if($DryRun){ Write-Host "[DRYRUN] strip emoji: $Path" -ForegroundColor Yellow }
    else { Set-Content -Path $Path -Value $new -Encoding UTF8 }
  }
}

# Detect "text-like" by extension
$textExt = @(
  '.md','.txt','.ps1','.psm1','.bat','.cmd','.sh','.zsh','.bash',
  '.py','.js','.ts','.json','.yaml','.yml','.ini','.cfg','.conf','.toml',
  '.gitattributes','.gitignore','.editorconfig'
)

# ----------------- Begin -----------------
$RepoRoot = (Resolve-Path $RepoRoot).Path
Set-Location $RepoRoot

Write-Step "Target repo: $RepoRoot"
if($UseGit){ Write-Host "Git integration: ON" -ForegroundColor Green } else { Write-Host "Git integration: OFF" -ForegroundColor DarkYellow }

# Structure
$dirSrc     = Join-Path $RepoRoot "src"
$dirSetup   = Join-Path $RepoRoot "setup"
$dirWin     = Join-Path $dirSetup "windows"
$dirLin     = Join-Path $dirSetup "linux"
$dirMac     = Join-Path $dirSetup "macos"
New-DirectoryIfMissing $dirSrc
New-DirectoryIfMissing $dirSetup
New-DirectoryIfMissing $dirWin
New-DirectoryIfMissing $dirLin
New-DirectoryIfMissing $dirMac

# ----------------- Move code to src -----------------
Write-Step "Move code files to src"
# Explicit known code
Move-Safe (Join-Path $RepoRoot "codebase_condenser.py") $dirSrc

# Any top-level .py except install.py
Get-ChildItem -Path $RepoRoot -File -Filter *.py | Where-Object { $_.Name -ne 'install.py' } | ForEach-Object {
  Move-Safe $_.FullName $dirSrc
}

# ----------------- Move setup/install assets -----------------
Write-Step "Move setup & installers to setup/<platform>"
# Windows
Move-Safe (Join-Path $RepoRoot "install.bat")            $dirWin
Move-Safe (Join-Path $RepoRoot "condensecode.bat")       $dirWin
Move-Safe (Join-Path $RepoRoot "setup-powershell.ps1")   $dirWin
Move-Safe (Join-Path $RepoRoot "START_HERE_WINDOWS.txt") $dirWin
# Linux wrapper
Move-Safe (Join-Path $RepoRoot "condensecode.sh")        $dirLin

# Migrate legacy os/ tree then remove it
if(Test-Path (Join-Path $RepoRoot "os")){
  Write-Do "Relocating legacy 'os' directory content into setup/"
  foreach($pair in @(@{From='os\windows'; To=$dirWin}, @{From='os\linux'; To=$dirLin}, @{From='os\macos'; To=$dirMac})){
    $fromDir = Join-Path $RepoRoot $pair.From
    if(Test-Path $fromDir){
      Get-ChildItem -Recurse -File $fromDir | ForEach-Object {
        Move-Safe $_.FullName $pair.To
      }
    }
  }
  Remove-Safe (Join-Path $RepoRoot "os")
}

# ----------------- Single README: merge all markdown -----------------
Write-Step "Merge all markdown into root README.md"
$readmePath = Join-Path $RepoRoot "README.md"
$allMd = Get-ChildItem -Path $RepoRoot -Recurse -File -Include *.md | Where-Object { $_.FullName -ne $readmePath }
$mergeList = $allMd | Where-Object { $_.Name -ne 'CODEBASE.md' } | Sort-Object FullName
Add-ToReadme -Readme $readmePath -Files ($mergeList | ForEach-Object { $_.FullName })
foreach($f in $mergeList){ Remove-Safe $f.FullName }

# ----------------- Ensure platform installers exist -----------------
Write-Step "Ensure platform installers exist"
$winInstaller = Join-Path $dirWin "install.ps1"
$linInstaller = Join-Path $dirLin "install.sh"
$macInstaller = Join-Path $dirMac "install.sh"

$winContent = @'
param([string]$RepoRoot = (Split-Path $PSScriptRoot -Parent))
$script = Join-Path $RepoRoot "src\codebase_condenser.py"
if(-not (Test-Path $script)){ Write-Error "Missing $script"; exit 1 }
if(-not (Get-Command python -ErrorAction SilentlyContinue)){ Write-Error "Python not found in PATH"; exit 1 }
if(-not (Test-Path $PROFILE)){ New-Item -ItemType File -Force -Path $PROFILE | Out-Null }
$block = @"
# Added by installer
function condensecode { python `"$script`" `$args }
Set-Alias -Name condense -Value condensecode -Force
"@
if(-not ((Get-Content $PROFILE -Raw) -like "*function condensecode*")){
  Add-Content -Path $PROFILE -Value $block
}
'@

$linContent = @'
#!/usr/bin/env bash
set -e
REPO_ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
SCRIPT="$REPO_ROOT/src/codebase_condenser.py"
[ -f "$SCRIPT" ] || { echo "Missing $SCRIPT"; exit 1; }
command -v python3 >/dev/null 2>&1 || { echo "python3 not found"; exit 1; }
PROFILE="$HOME/.bashrc"
LINE="alias condensecode='python3 \"$SCRIPT\"'"
grep -q "condensecode" "$PROFILE" 2>/dev/null || echo "$LINE" >> "$PROFILE"
'@

$macContent = @'
#!/usr/bin/env bash
set -e
REPO_ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
SCRIPT="$REPO_ROOT/src/codebase_condenser.py"
[ -f "$SCRIPT" ] || { echo "Missing $SCRIPT"; exit 1; }
command -v python3 >/dev/null 2>&1 || { echo "python3 not found"; exit 1; }
PROFILE="$HOME/.zshrc"
LINE="alias condensecode='python3 \"$SCRIPT\"'"
grep -q "condensecode" "$PROFILE" 2>/dev/null || echo "$LINE" >> "$PROFILE"
'@

Write-File -Path $winInstaller -Content $winContent -OnlyIfMissing
Write-File -Path $linInstaller -Content $linContent -OnlyIfMissing
Write-File -Path $macInstaller -Content $macContent -OnlyIfMissing

if(-not $DryRun){
  try{
    if($IsWindows -ne $true){
      & chmod +x "$linInstaller" 2>$null
      & chmod +x "$macInstaller" 2>$null
    }
  } catch { }
}

# ----------------- install.py router -----------------
Write-Step "Write install.py router"
$installPy = @'
#!/usr/bin/env python3
import os, sys, platform, subprocess, shlex, pathlib
ROOT = pathlib.Path(__file__).resolve().parent
SETUP = ROOT / "setup"
def run(cmd, shell=False):
    try:
        print("->", cmd)
        return subprocess.call(cmd if shell else shlex.split(cmd), shell=shell)
    except Exception as e:
        print("Error:", e); return 1
def main():
    system = platform.system().lower()
    if system.startswith("win"):
        ps = SETUP / "windows" / "install.ps1"
        return run(f'powershell -NoProfile -ExecutionPolicy Bypass -File "{ps}"', shell=True)
    if system == "linux":
        sh = SETUP / "linux" / "install.sh"
        return run(f'/bin/bash "{sh}"', shell=True)
    if system == "darwin":
        sh = SETUP / "macos" / "install.sh"
        return run(f'/bin/zsh "{sh}"', shell=True)
    print("Unsupported OS"); return 1
if __name__ == "__main__":
    sys.exit(main())
'@
Write-File -Path (Join-Path $RepoRoot "install.py") -Content $installPy -OnlyIfMissing

# ----------------- Strip emojis from text files -----------------
Write-Step "Remove emojis from text files"
Get-ChildItem -Path $RepoRoot -Recurse -File | ForEach-Object {
  $ext = $_.Extension.ToLower()
  if($textExt -contains $ext){ Strip-Emojis-InFile $_.FullName }
}

# ----------------- Prune root (soft rules) -----------------
Write-Step "Prune root: keep README.md, LICENSE, .git*, src/, setup/, RepoCleanup.ps1, install.py"
$keepNames = @('README.md','LICENSE','RepoCleanup.ps1','install.py','.gitignore','.gitattributes')
$keepDirs  = @('src','setup','.git')

Get-ChildItem -Path $RepoRoot -Force | ForEach-Object {
  if($_.PSIsContainer){
    if($keepDirs -contains $_.Name){ return }
    if($_.Name -eq '_backup'){ return }
    return
  } else {
    if($keepNames -contains $_.Name){ return }
    if($_.Extension.ToLower() -eq '.md' -and $_.Name -ne 'README.md'){
      Remove-Safe $_.FullName
      return
    }
    if($_.Extension -in @('.bat','.cmd') -and $_.Name -match 'install|condense'){
      Move-Safe $_.FullName $dirWin
      return
    }
    if($_.Extension -in @('.sh','.zsh','.bash') -and $_.Name -match 'install|condense'){
      Move-Safe $_.FullName $dirLin
      return
    }
  }
}

# ----------------- Git commit -----------------
if($UseGit){
  Write-Step "Create git commit"
  if($DryRun){
    Write-Host "[DRYRUN] git add -A" -ForegroundColor Yellow
    Write-Host "[DRYRUN] git commit -m `"chore(repo): restructure to src/setup; single README; strip emojis; add install.py router`"" -ForegroundColor Yellow
  } else {
    git add -A | Out-Null
    git commit -m "chore(repo): restructure to src/setup; single README; strip emojis; add install.py router" | Out-Null
    Write-Host "Committed." -ForegroundColor Green
  }
} else {
  Write-Step "Skipping git commit (git not available or -NoGit)"
}

Write-Step "Done"
Write-Host "Final layout target:" -ForegroundColor Green
Write-Host "  /src"
Write-Host "  /setup/windows | /setup/linux | /setup/macos"
Write-Host "  README.md, LICENSE, .git*, RepoCleanup.ps1, install.py"
if($Backup){ Write-Host "Backups saved to _backup" -ForegroundColor DarkCyan }
