<# 
Purpose: Install PowerShell functions/aliases to run codebase_condenser.py from anywhere on Windows.
Effect: Updates $PROFILE (CurrentUserCurrentHost) with a managed block that defines:
  condense, condensecode, cpreview, cdefaults
Idempotent: Yes (replaces the same managed block if present)
#>

[CmdletBinding()]
param(
  # Optional override; by default we resolve two levels up from this script (setup/windows/.. -> repo root)
  [string]$RepoRoot = $(Split-Path (Split-Path $PSScriptRoot -Parent) -Parent)
)

function Fail($msg){ Write-Error $msg; exit 1 }

# Resolve script path
$ScriptPath = Join-Path $RepoRoot 'src\codebase_condenser.py'
if (-not (Test-Path $ScriptPath)) { Fail "Missing $ScriptPath" }

# Choose Python
$Python = if ($env:PYTHON -and $env:PYTHON.Trim()) { $env:PYTHON } else { 'python' }

# Verify Python exists
$null = & $Python --version 2>$null
if ($LASTEXITCODE -ne 0) { Fail "Python not found on PATH (set $env:PYTHON or install Python)" }

# Ensure profile file exists
if (-not (Test-Path -LiteralPath $PROFILE)) {
  $dir = Split-Path -Parent -ErrorAction SilentlyContinue $PROFILE
  if ($dir) { New-Item -ItemType Directory -Force -Path $dir | Out-Null }
  New-Item -ItemType File -Force -Path $PROFILE | Out-Null
}

# Backup
$stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
Copy-Item -LiteralPath $PROFILE -Destination "$PROFILE.bak.$stamp" -Force

$begin = '# >>> codebase_condenser (managed) >>>'
$end   = '# <<< codebase_condenser (managed) <<<'

# Build managed block (literal here-string; nothing expands)
$block = @'
# >>> codebase_condenser (managed) >>>
# Functions to run the repo-local codebase_condenser.py

$script:__CBC_RepoRoot = "__REPO_ROOT__"
$script:__CBC_Script   = Join-Path $script:__CBC_RepoRoot 'src\codebase_condenser.py'
$script:__CBC_Python   = if ($env:PYTHON -and $env:PYTHON.Trim()) { $env:PYTHON } else { 'python' }

function condensecode {
  param(
    [string]$Directory = '.',
    [Parameter(ValueFromRemainingArguments = $true)][string[]]$Rest
  )
  & $script:__CBC_Python $script:__CBC_Script $Directory @Rest
}

Set-Alias -Name condense -Value condensecode -Force

function cpreview {
  param(
    [string]$Directory = '.',
    [Parameter(ValueFromRemainingArguments = $true)][string[]]$Rest
  )
  & $script:__CBC_Python $script:__CBC_Script $Directory --preview @Rest
}

function cdefaults {
  & $script:__CBC_Python $script:__CBC_Script --show-defaults
}
# <<< codebase_condenser (managed) <<<
'@

# Inject repo root
$block = $block.Replace('__REPO_ROOT__', $RepoRoot)

# Write/replace in $PROFILE
$content = Get-Content -LiteralPath $PROFILE -Raw
if ($content.Contains($begin)) {
  $regex = [regex]'(?s)# >>> codebase_condenser \(managed\) >>>.*?# <<< codebase_condenser \(managed\) <<<'
  $newContent = $regex.Replace($content, $block, 1)
} else {
  $newContent = ($content.TrimEnd() + "`r`n`r`n" + $block + "`r`n")
}
Set-Content -LiteralPath $PROFILE -Value $newContent -Encoding UTF8

Write-Host "Installed PowerShell functions to: $PROFILE"
Write-Host "Backup saved to: $PROFILE.bak.$stamp"
Write-Host 'Reload your session or run:  . $PROFILE'

