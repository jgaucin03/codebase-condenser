<#
RepoCleanup.ps1 – Restore + Layout (safe, no destructive edits)

- Restores critical files if missing/empty:
    README.md, .gitignore, .gitattributes,
    src/codebase_condenser.py,
    setup/windows/{condensecode.bat, install.bat, setup-powershell.ps1},
    setup/linux/condensecode.sh,
    setup/macos/condensecode.sh,
    install.py
- Creates src/ and setup/{windows,linux,macos}/ if missing.
- Emoji stripping is light & safe (skips null reads).
- Git-safe: uses plain FS ops unless file is tracked.

Usage:
  .\RepoCleanup.ps1
  .\RepoCleanup.ps1 -DryRun
#>

[CmdletBinding()]
param(
  [string]$RepoRoot = (Get-Location).Path,
  [switch]$DryRun,
  [switch]$NoGit
)

function Step($t){ Write-Host "==> $t" -ForegroundColor Cyan }
function Do($t){ if($DryRun){ Write-Host "[DRYRUN] $t" -ForegroundColor Yellow } else { Write-Host "$t" } }

function Ensure-Dir([string]$p){
  if(Test-Path $p){ return }
  if($DryRun){ Write-Host "[DRYRUN] mkdir $p" -ForegroundColor Yellow }
  else{ New-Item -ItemType Directory -Force -Path $p | Out-Null }
}

function Git-Available{
  if($NoGit){ return $false }
  $g = Get-Command git -ErrorAction SilentlyContinue
  if(-not $g){ return $false }
  try { git -C $RepoRoot rev-parse --is-inside-work-tree *> $null; return ($LASTEXITCODE -eq 0) } catch { return $false }
}
$UseGit = Git-Available

function Git-Tracked([string]$path){
  if(-not $UseGit){ return $false }
  try { git -C $RepoRoot ls-files --error-unmatch "$path" *> $null; return ($LASTEXITCODE -eq 0) } catch { return $false }
}

function Move-Safe([string]$from,[string]$toDir){
  if(-not (Test-Path $from)){ return }
  Ensure-Dir $toDir
  $dest = Join-Path $toDir (Split-Path $from -Leaf)
  $tracked = $false
  try { $tracked = Git-Tracked (Resolve-Path $from).Path } catch {}
  if($UseGit -and $tracked){
    if($DryRun){ Write-Host "[DRYRUN] git mv `"$from`" `"$dest`"" -ForegroundColor Yellow }
    else { git mv "$from" "$dest" | Out-Null }
  } else {
    if($DryRun){ Write-Host "[DRYRUN] Move-Item `"$from`" `"$dest`"" -ForegroundColor Yellow }
    else { Move-Item -Force "$from" "$dest" }
  }
}

function Write-IfMissing([string]$path,[string]$content){
  $need = $true
  if(Test-Path $path){
    try{
      $len = (Get-Item $path).Length
      if($len -gt 5){ $need = $false } # non-trivial -> keep it
    } catch {}
  }
  if($need){
    Ensure-Dir (Split-Path $path -Parent)
    if($DryRun){ Write-Host "[DRYRUN] write: $path" -ForegroundColor Yellow }
    else{ Set-Content -Path $path -Value $content -Encoding UTF8 }
  }
}

# Minimal emoji stripper (safe & optional)
$EmojiRegex = [System.Text.RegularExpressions.Regex]::new('([\uD800-\uDBFF][\uDC00-\uDFFF])|\u200D|[\uFE0E\uFE0F]','Singleline')
function Strip-Emojis([string]$path){
  try { $raw = Get-Content -Raw -Encoding UTF8 -ErrorAction Stop $path } catch { return }
  if([string]::IsNullOrEmpty($raw)){ return }
  $new = $EmojiRegex.Replace($raw,'')
  if($new -ne $raw){
    if($DryRun){ Write-Host "[DRYRUN] strip emoji: $path" -ForegroundColor Yellow }
    else{ Set-Content -Path $path -Value $new -Encoding UTF8 }
  }
}

# ---------- Begin ----------
$RepoRoot = (Resolve-Path $RepoRoot).Path
Set-Location $RepoRoot
Step "Target repo: $RepoRoot"
Write-Host ("Git integration: " + ($(if($UseGit){"ON"} else {"OFF"}))) -ForegroundColor ($(if($UseGit){"Green"} else {"DarkYellow"}))

# Layout
$dirSrc   = Join-Path $RepoRoot "src"
$dirSetup = Join-Path $RepoRoot "setup"
$dirWin   = Join-Path $dirSetup "windows"
$dirLin   = Join-Path $dirSetup "linux"
$dirMac   = Join-Path $dirSetup "macos"
Ensure-Dir $dirSrc; Ensure-Dir $dirSetup; Ensure-Dir $dirWin; Ensure-Dir $dirLin; Ensure-Dir $dirMac

# ---------- Restore essentials ----------
Step "Restore essentials if missing/empty"

$readme = @"
# Codebase Condenser

Single-source README for the project. Key commands:

- Preview: `python src/codebase_condenser.py . --preview`
- Generate: `python src/codebase_condenser.py . -o CODEBASE.md`

Wrappers:
- Windows: `setup\windows\condensecode.bat`
- Linux/Mac: `setup\linux\condensecode.sh` / `setup\macos\condensecode.sh`
"@
Write-IfMissing (Join-Path $RepoRoot "README.md") $readme

$gitattributes = @"
*           text=auto
*.sh        text eol=lf
*.py        text eol=lf
*.ps1       text eol=crlf
*.bat       text eol=crlf
*.md        text eol=lf
"@
Write-IfMissing (Join-Path $RepoRoot ".gitattributes") $gitattributes

$gitignore = @"
# Python
__pycache__/
*.py[cod]
*.pyo
*.pyd
.env
.venv/
venv/
env/
*.egg-info/

# Node / build / coverage
node_modules/
dist/
build/
coverage/
htmlcov/

# Editors/OS
.vscode/
.idea/
.DS_Store
Thumbs.db

# Logs, archives
*.log
*.zip
*.7z
*.tar
*.gz

# User-specific files
CODEBASE.md
"@
Write-IfMissing (Join-Path $RepoRoot ".gitignore") $gitignore

# ---------- Restore wrappers & installers ----------
$batWrapper = @'
@echo off
python "%~dp0..\..\src\codebase_condenser.py" %*
'@
Write-IfMissing (Join-Path $dirWin "condensecode.bat") $batWrapper

$installBat = @'
@echo off
echo Checking Python...
python --version >nul 2>&1 || (echo Python not found && exit /b 1)
echo Testing script...
python "%~dp0..\..\src\codebase_condenser.py" --show-defaults >nul 2>&1 || (echo Test failed && exit /b 1)
echo SUCCESS
'@
Write-IfMissing (Join-Path $dirWin "install.bat") $installBat

# Use single-quoted here-string so PowerShell doesn't expand $PROFILE, $PSScriptRoot, etc.
$setupPs1 = @'
param([string]$RepoRoot = (Split-Path $PSScriptRoot -Parent -Parent))
$script = Join-Path $RepoRoot 'src\codebase_condenser.py'
if(-not (Test-Path $script)){ Write-Error "Missing $script"; exit 1 }
if(-not (Get-Command python -ErrorAction SilentlyContinue)){ Write-Error "Python not found"; exit 1 }
if(-not (Test-Path $PROFILE)){ New-Item -ItemType File -Force -Path $PROFILE | Out-Null }
$block = @"
function condensecode { python `"$script`" `$args }
Set-Alias -Name condense -Value condensecode -Force
"@
if(-not ((Get-Content $PROFILE -Raw) -like "*function condensecode*")){
  Add-Content -Path $PROFILE -Value $block
  Write-Host "Profile updated. Reload with: . `$PROFILE"
} else {
  Write-Host "condensecode already present in profile."
}
'@
Write-IfMissing (Join-Path $dirWin "setup-powershell.ps1") $setupPs1

# Linux/macOS wrappers – single-quoted here-strings prevent PS parsing of $(...) && ...
$shWrapper = @'
#!/usr/bin/env bash
python3 "$(cd "$(dirname "$0")/../.." && pwd)/src/codebase_condenser.py" "$@"
'@
Write-IfMissing (Join-Path $dirLin "condensecode.sh") $shWrapper
Write-IfMissing (Join-Path $dirMac "condensecode.sh") $shWrapper

# ---------- Restore router (no interpolation while writing) ----------
$installPy = @'
#!/usr/bin/env python3
import os, platform, subprocess, shlex, pathlib, sys
ROOT = pathlib.Path(__file__).resolve().parent
SETUP = ROOT / 'setup'
def run(cmd):
    print('->', cmd); return subprocess.call(cmd if os.name=='nt' else shlex.split(cmd), shell=(os.name=='nt'))
def main():
    s = platform.system().lower()
    if s.startswith('win'):
        ps = SETUP / 'windows' / 'setup-powershell.ps1'
        return run(f'powershell -NoProfile -ExecutionPolicy Bypass -File "{ps}"')
    if s == 'linux':
        sh = SETUP / 'linux' / 'condensecode.sh'
        return run(f'/bin/bash "{sh}"')
    if s == 'darwin':
        sh = SETUP / 'macos' / 'condensecode.sh'
        return run(f'/bin/zsh "{sh}"')
    print('Unsupported OS'); return 1
if __name__ == '__main__':
    sys.exit(main())
'@
Write-IfMissing (Join-Path $RepoRoot "install.py") $installPy

# ---------- Restore main Python tool (minimal but working) ----------
$condensePy = @'
#!/usr/bin/env python3
import os, sys, argparse, pathlib

SPECIAL = {'dockerfile','makefile','jenkinsfile','vagrantfile','.gitignore','.dockerignore','.gitattributes','.editorconfig','license','readme','changelog','contributing'}
DEFAULT_INC = {'.py','.ps1','.bat','.sh','.zsh','.bash','.js','.ts','.json','.yaml','.yml','.toml','.ini','.cfg','.conf','.md','.txt','.html','.css'}
DEFAULT_EXC = {'.o','.obj','.so','.dll','.exe','.pyc','.jar','.class','.png','.jpg','.jpeg','.gif','.bmp','.ico','.svg','.zip','.tar','.gz','.bz2','.7z','.rar','.db','.sqlite','.log'}
DEFAULT_SKIP_DIRS = {'node_modules','.git','__pycache__','.pytest_cache','.mypy_cache','.tox','venv','env','.venv','dist','build','target','.idea','.vscode','coverage','htmlcov','.gradle','bin','obj'}

def parse_args():
    p = argparse.ArgumentParser(description='Condense codebase into a single markdown file.')
    p.add_argument('directory', nargs='?', help='Directory to scan')
    p.add_argument('-o','--output', default='CODEBASE.md')
    p.add_argument('--include-ext', action='append', default=[])
    p.add_argument('--exclude-ext', action='append', default=[])
    p.add_argument('--include-dir', action='append', default=[])
    p.add_argument('--exclude-dir', action='append', default=[])
    p.add_argument('--no-defaults', action='store_true')
    p.add_argument('--max-size', type=int, default=10*1024*1024)
    p.add_argument('--max-total-size', type=int, default=100*1024*1024)
    p.add_argument('--preview', action='store_true')
    p.add_argument('--verbose','-v', action='store_true')
    p.add_argument('--show-defaults', action='store_true')
    return p.parse_args()

def norm_ext(e):
    if e is None: return ''
    e = e.strip()
    if e == '(no extension)': return ''
    return e if e.startswith('.') or e=='' else '.'+e

def is_binary(path):
    try:
        with open(path,'rb') as f:
            return b'\x00' in f.read(8192)
    except: return True

def should_take(path, root, inc, exc, max_size, include_dirs, exclude_dirs):
    rel = path.relative_to(root)
    parts = rel.parts[:-1]
    if exclude_dirs and any(p in exclude_dirs for p in parts): return False
    if include_dirs and not any(str(rel).startswith(d+os.sep) or (rel.parts and rel.parts[0]==d) for d in include_dirs): return False
    ext = path.suffix.lower()
    if not ext:
        if path.name.lower() in SPECIAL: ext=''
        else: return False
    if ext in exc: return False
    if inc and ext not in inc: return False
    try:
        if path.stat().st_size > max_size: return False
    except: return False
    return True

def main():
    a = parse_args()
    if a.show_defaults:
        print('Default include:', sorted(DEFAULT_INC)); print('Default exclude:', sorted(DEFAULT_EXC)); print('Default skip dirs:', sorted(DEFAULT_SKIP_DIRS)); return 0
    if not a.directory:
        print('Error: directory argument is required', file=sys.stderr); return 1
    root = pathlib.Path(a.directory).resolve()
    if not root.exists() or not root.is_dir():
        print('Error: invalid directory', file=sys.stderr); return 1

    inc = set() if a.no_defaults else set(DEFAULT_INC)
    exc = set() if a.no_defaults else set(DEFAULT_EXC)
    for e in a.include_ext: inc.add(norm_ext(e))
    for e in a.exclude_ext: exc.add(norm_ext(e))
    exclude_dirs = set(a.exclude_dir) | (set() if a.no_defaults else set(DEFAULT_SKIP_DIRS))

    files = []
    for dp, dn, fn in os.walk(root):
        dn[:] = [d for d in dn if d not in exclude_dirs]
        for name in fn:
            p = pathlib.Path(dp) / name
            if should_take(p, root, inc, exc, a.max_size, a.include_dir, exclude_dirs):
                files.append(p)

    if a.preview:
        print(f'Files that would be included: {len(files)}')
        for p in files[:50]:
            print('  ', p.relative_to(root))
        if len(files)>50: print('  ...')
        return 0

    if not files:
        print('No files matched.', file=sys.stderr); return 1

    out = pathlib.Path(a.output)
    total = 0; took = 0; skipped_bin = 0
    with open(out,'w',encoding='utf-8') as w:
        w.write('# Codebase Summary\n\n')
        w.write(f'**Source Directory:** `{root}`\n\n')
        w.write(f'**Generated:** {out.name}\n\n')
        w.write(f'**Total Files:** {len(files)}\n\n---\n\n')
        w.write('## Table of Contents\n\n')
        for p in files:
            rel = p.relative_to(root)
            anchor = str(rel).replace("\\","/").replace("/","-").replace(".","")
            w.write(f'- [{rel}](#{anchor})\n')
        w.write('\n---\n\n')
        for p in files:
            if is_binary(p):
                skipped_bin += 1; continue
            size = p.stat().st_size
            if total + size > a.max_total_size: break
            rel = p.relative_to(root)
            w.write(f'## {rel}\n\n**Path:** `{rel}`\n\n')
            ext = p.suffix.lstrip('.') or ('dockerfile' if p.name.lower()=='dockerfile' else 'text')
            try:
                with open(p,'r',encoding='utf-8',errors='ignore') as r:
                    content = r.read()
                w.write(f'```{ext}\n{content}')
                if not content.endswith('\n'): w.write('\n')
                w.write('```\n\n---\n\n')
                total += size; took += 1
            except Exception as e:
                print('Read error:', rel, e, file=sys.stderr)
    print('[SUCCESS] Successfully condensed codebase!')
    print('  Files processed:', took)
    if skipped_bin: print('  Binary files skipped:', skipped_bin)
    print('  Output file:', str(out.resolve()))
    return 0

if __name__ == '__main__':
    sys.exit(main())
'@
Write-IfMissing (Join-Path $dirSrc "codebase_condenser.py") $condensePy

# ---------- Light emoji strip on text files (safe) ----------
Step "Light emoji strip (safe)"
$TextExt = @('.md','.txt','.ps1','.psm1','.bat','.cmd','.sh','.zsh','.bash','.py','.js','.ts','.json','.yaml','.yml','.ini','.cfg','.conf','.toml','.gitattributes','.gitignore','.editorconfig')
Get-ChildItem -Path $RepoRoot -Recurse -File | ForEach-Object {
  if($TextExt -contains $_.Extension.ToLower() -or @('.gitattributes','.gitignore') -contains $_.Name){
    Strip-Emojis $_.FullName
  }
}

Step "Done. If you want wrappers on PATH:"
Write-Host "  Windows: run setup\windows\setup-powershell.ps1, then . `$PROFILE" -ForegroundColor DarkCyan
Write-Host "  Linux  : add alias or symlink to setup/linux/condensecode.sh" -ForegroundColor DarkCyan
Write-Host "  macOS  : add alias to setup/macos/condensecode.sh" -ForegroundColor DarkCyan
