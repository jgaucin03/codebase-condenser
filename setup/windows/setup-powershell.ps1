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
