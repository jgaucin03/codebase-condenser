<#
RepoCleanup.ps1
- Reorganizes repo structure
- Merges extra .md into README.md
- Leaves at most 3 markdown files (default keep: README.md, CHANGELOG.md)
- Moves platform scripts to os/windows|linux|macos, python to src/
- Optionally commits via git

USAGE:
  .\RepoCleanup.ps1 -DryRun
  .\RepoCleanup.ps1
  .\RepoCleanup.ps1 -KeepMd README.md,CHANGELOG.md,EXAMPLE_OUTPUT.md

PARAMS:
  -RepoRoot   : Root folder (default = current directory)
  -KeepMd     : MD files to keep (max 3; default: README.md, CHANGELOG.md)
  -DryRun     : Show actions only
  -NoGit      : Don’t use git even if available
  -Backup     : Backup deleted/merged MDs into ./_md_backup
#>

[CmdletBinding()]
param(
  [string]$RepoRoot = (Get-Location).Path,
  [string[]]$KeepMd = @('README.md','CHANGELOG.md'),
  [switch]$DryRun,
  [switch]$NoGit,
  [switch]$Backup
)

# ---------------------------- Helpers ----------------------------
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

function Move-Safe {
  param([string]$From,[string]$ToDir)
  if(-not (Test-Path $From)){ return }
  New-DirectoryIfMissing $ToDir
  $dest = Join-Path $ToDir (Split-Path $From -Leaf)
  if($UseGit){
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
    New-DirectoryIfMissing (Join-Path $RepoRoot "_md_backup")
    $bn = Split-Path $Path -Leaf
    $bk = Join-Path $RepoRoot "_md_backup\$bn"
    if($DryRun){ Write-Host "[DRYRUN] backup $bn -> _md_backup" -ForegroundColor Yellow }
    else { Copy-Item -Force "$Path" "$bk" }
  }
  if($UseGit){
    if($DryRun){ Write-Host "[DRYRUN] git rm -f `"$Path`"" -ForegroundColor Yellow }
    else { git rm -f "$Path" | Out-Null }
  } else {
    if($DryRun){ Write-Host "[DRYRUN] Remove-Item -Force `"$Path`"" -ForegroundColor Yellow }
    else { Remove-Item -Force "$Path" }
  }
}

function Add-ToReadme {
  param([string]$Readme,[string[]]$Files)
  if(-not $Files -or $Files.Count -eq 0){ return }
  if($DryRun){
    Write-Host "[DRYRUN] Append the following files into ${Readme}:" -ForegroundColor Yellow
    $Files | ForEach-Object { Write-Host "  - $_" -ForegroundColor DarkYellow }
    return
  }
  if(-not (Test-Path $Readme)){
    Set-Content -Encoding UTF8 -Path $Readme -Value "# README`r`n"
  }
  Add-Content -Encoding UTF8 -Path $Readme -Value "`r`n`r`n<!-- ===== AUTOMERGE: START ===== -->"
  foreach($f in $Files){
    try{
      $name = Split-Path $f -Leaf
      $content = Get-Content -Raw -Encoding UTF8 $f
      Add-Content -Encoding UTF8 -Path $Readme -Value "`r`n`r`n---`r`n`r`n# From: $name`r`n"
      Add-Content -Encoding UTF8 -Path $Readme -Value $content
    } catch {
      Write-Warning "Failed to merge $f : $_"
    }
  }
  Add-Content -Encoding UTF8 -Path $Readme -Value "`r`n<!-- ===== AUTOMERGE: END ===== -->`r`n"
}

# Validate KeepMd (max 3)
$KeepMd = $KeepMd | Select-Object -Unique
if($KeepMd.Count -gt 3){
  throw "KeepMd allows at most 3 items. Provided: $($KeepMd -join ', ')"
}

$RepoRoot = (Resolve-Path $RepoRoot).Path
Set-Location $RepoRoot

Write-Step "Target repo: $RepoRoot"
# (No ternary to keep PS5.1 happy)
if($UseGit){
  Write-Host "Git integration: ON" -ForegroundColor Green
} else {
  Write-Host "Git integration: OFF" -ForegroundColor DarkYellow
}

# ---------------------------- Structure ----------------------------
Write-Step "Create professional structure"
$dirSrc   = Join-Path $RepoRoot "src"
$dirWin   = Join-Path $RepoRoot "os\windows"
$dirLin   = Join-Path $RepoRoot "os\linux"
$dirMac   = Join-Path $RepoRoot "os\macos"
$dirSetup = Join-Path $RepoRoot "setup"

New-DirectoryIfMissing $dirSrc
New-DirectoryIfMissing $dirWin
New-DirectoryIfMissing $dirLin
New-DirectoryIfMissing $dirMac
New-DirectoryIfMissing $dirSetup

# ---------------------------- Moves ----------------------------
Write-Step "Move known files into place"
Move-Safe (Join-Path $RepoRoot "codebase_condenser.py") $dirSrc

Move-Safe (Join-Path $RepoRoot "condensecode.bat")        $dirWin
Move-Safe (Join-Path $RepoRoot "install.bat")             $dirWin
Move-Safe (Join-Path $RepoRoot "setup-powershell.ps1")    $dirWin
Move-Safe (Join-Path $RepoRoot "START_HERE_WINDOWS.txt")  $dirWin

Move-Safe (Join-Path $RepoRoot "condensecode.sh")         $dirLin

# Copy Linux wrapper to macOS if available
$linWrapper = Join-Path $dirLin "condensecode.sh"
if(Test-Path $linWrapper){
  $macWrapper = Join-Path $dirMac "condensecode.sh"
  if($DryRun){ Write-Host "[DRYRUN] Copy `"$linWrapper`" -> `"$macWrapper`"" -ForegroundColor Yellow }
  else { Copy-Item -Force $linWrapper $macWrapper }
}

# ---------------------------- Merge Markdown ----------------------------
Write-Step "Merge markdowns into README.md and prune extras"

# Normalize keep list to full paths for comparison
$keepSet = @{}
foreach($k in $KeepMd){
  $full = Join-Path $RepoRoot $k
  $keepSet[$full.ToLower()] = $true
}

# Gather .md to merge/delete (exclude those to keep)
$allMd = Get-ChildItem -Path $RepoRoot -Filter *.md -Recurse -File | Sort-Object FullName
$excludeFromMergeNames = @('CODEBASE.md')  # generated artifacts: don’t pollute README
$toMerge = @()
$toDelete = @()

foreach($md in $allMd){
  $isKeep = $keepSet.ContainsKey($md.FullName.ToLower())
  if($isKeep){ continue }
  if($excludeFromMergeNames -contains $md.Name){
    $toDelete += $md.FullName
    continue
  }
  $toMerge += $md.FullName
}

# Ensure README will exist; if user didn't include it, force it
$readmeName = ($KeepMd | Where-Object { $_.ToLower() -eq 'readme.md' } | Select-Object -First 1)
if(-not $readmeName){
  $readmeName = 'README.md'
  if(-not ($KeepMd -contains 'README.md')){
    $KeepMd = @('README.md') + $KeepMd
    $keepSet[(Join-Path $RepoRoot 'README.md').ToLower()] = $true
  }
}
$readmePath = Join-Path $RepoRoot $readmeName

# Append content into README then delete merged md files
Add-ToReadme -Readme $readmePath -Files $toMerge
foreach($f in $toMerge){ Remove-Safe $f }

# Ensure at most 3 kept MDs in root
$finalKeep = @()
$ordered = @()
if($KeepMd -contains 'README.md'){ $ordered += 'README.md' }
$ordered += ($KeepMd | Where-Object { $_ -ne 'README.md' })

foreach($k in $ordered){
  if($finalKeep.Count -ge 3){ break }
  $p = Join-Path $RepoRoot $k
  if(Test-Path $p){ $finalKeep += $p }
}

# Remove any other *.md (besides finalKeep)
$leftMd = Get-ChildItem -Path $RepoRoot -Filter *.md -File
foreach($md in $leftMd){
  if($finalKeep -notcontains $md.FullName){
    Remove-Safe $md.FullName
  }
}

# ---------------------------- Commit ----------------------------
if($UseGit){
  Write-Step "Create git commit"
  if($DryRun){
    Write-Host "[DRYRUN] git add -A" -ForegroundColor Yellow
    $keptNames = ($finalKeep | ForEach-Object { Split-Path $_ -Leaf }) -join ', '
    Write-Host "[DRYRUN] git commit -m `"chore(repo): cleanup structure; merge docs into README; kept: $keptNames`"" -ForegroundColor Yellow
  } else {
    git add -A | Out-Null
    $keptNames = ($finalKeep | ForEach-Object { Split-Path $_ -Leaf }) -join ', '
    git commit -m "chore(repo): cleanup structure; merge docs into README; kept: $keptNames" | Out-Null
    Write-Host "Committed." -ForegroundColor Green
  }
} else {
  Write-Step "Skipping git commit (git not available or -NoGit)"
}

Write-Step "Done"
Write-Host "Kept markdowns:" -ForegroundColor Green
$finalKeep | ForEach-Object { Write-Host ("  - " + (Split-Path $_ -Leaf)) }
if($Backup){ Write-Host "Backups saved to _md_backup" -ForegroundColor DarkCyan }
