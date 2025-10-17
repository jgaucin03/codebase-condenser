# PowerShell Setup Script for Codebase Condenser
# This script adds the condensecode function to your PowerShell profile

Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "Codebase Condenser - PowerShell Setup" -ForegroundColor Cyan
Write-Host "========================================`n" -ForegroundColor Cyan

# Get the absolute path to the Python script
$scriptPath = Join-Path $PSScriptRoot "codebase_condenser.py"

# Check if Python is available
Write-Host "Checking Python installation..." -ForegroundColor Yellow
if (-not (Get-Command python -ErrorAction SilentlyContinue)) {
    Write-Host "[ERROR] Python is not installed or not in PATH!" -ForegroundColor Red
    Write-Host "Please install Python and add it to PATH, then run this script again." -ForegroundColor Red
    exit 1
}

$pythonVersion = python --version
Write-Host "[OK] $pythonVersion found" -ForegroundColor Green

# Check if the script exists
if (-not (Test-Path $scriptPath)) {
    Write-Host "[ERROR] codebase_condenser.py not found at: $scriptPath" -ForegroundColor Red
    exit 1
}

Write-Host "[OK] Found codebase_condenser.py" -ForegroundColor Green

# Create or update PowerShell profile
Write-Host "`nChecking PowerShell profile..." -ForegroundColor Yellow
if (-not (Test-Path $PROFILE)) {
    New-Item -Path $PROFILE -Type File -Force | Out-Null
    Write-Host "[OK] Created PowerShell profile at: $PROFILE" -ForegroundColor Green
} else {
    Write-Host "[OK] PowerShell profile exists at: $PROFILE" -ForegroundColor Green
}

# Function code to add
$functionCode = @"

# ================================================
# Codebase Condenser - Added by setup script
# ================================================
function condensecode {
    python "$scriptPath" `$args
}

# Shorter alias for convenience
Set-Alias -Name condense -Value condensecode -Force

# Helper functions (optional)
function cpreview { condensecode `$args --preview }
function cdefaults { condensecode --show-defaults }

"@

# Check if function already exists in profile
$profileContent = Get-Content $PROFILE -Raw -ErrorAction SilentlyContinue

if ($profileContent -like "*condensecode*") {
    Write-Host "`n[INFO] condensecode function already exists in profile." -ForegroundColor Yellow
    $response = Read-Host "Do you want to update it? (y/n)"
    
    if ($response -ne 'y') {
        Write-Host "Setup cancelled. No changes made." -ForegroundColor Yellow
        exit 0
    }
    
    # Remove old function and add new one
    $profileContent = $profileContent -replace '(?ms)# ={40,}.*?Codebase Condenser.*?# ={40,}.*?(?=\r?\n\r?\n|\Z)', ''
    Set-Content -Path $PROFILE -Value $profileContent.TrimEnd()
    Add-Content -Path $PROFILE -Value "`n$functionCode"
    Write-Host "[OK] Updated condensecode function in profile!" -ForegroundColor Green
} else {
    # Add function to profile
    Add-Content -Path $PROFILE -Value $functionCode
    Write-Host "[OK] Added condensecode function to profile!" -ForegroundColor Green
}

# Test the installation
Write-Host "`nTesting installation..." -ForegroundColor Yellow

# Source the profile in current session
. $PROFILE

# Test the function
try {
    $testOutput = condensecode --show-defaults 2>&1
    if ($LASTEXITCODE -eq 0) {
        Write-Host "[OK] condensecode function is working!" -ForegroundColor Green
    } else {
        Write-Host "[WARNING] Function exists but returned error code: $LASTEXITCODE" -ForegroundColor Yellow
    }
} catch {
    Write-Host "[ERROR] Failed to test function: $_" -ForegroundColor Red
}

# Display success message and usage
Write-Host "`n========================================" -ForegroundColor Green
Write-Host "Setup Complete!" -ForegroundColor Green
Write-Host "========================================`n" -ForegroundColor Green

Write-Host "Available commands:" -ForegroundColor Cyan
Write-Host "  condensecode <dir> [options]  - Main command" -ForegroundColor White
Write-Host "  condense <dir> [options]      - Short alias" -ForegroundColor White
Write-Host "  cpreview <dir>                - Quick preview" -ForegroundColor White
Write-Host "  cdefaults                     - Show defaults`n" -ForegroundColor White

Write-Host "Quick start:" -ForegroundColor Cyan
Write-Host "  condensecode --help           - Show help" -ForegroundColor White
Write-Host "  condensecode . --preview      - Preview current directory" -ForegroundColor White
Write-Host "  condensecode . -o output.md   - Generate output`n" -ForegroundColor White

Write-Host "Examples:" -ForegroundColor Cyan
Write-Host "  cd C:\MyProject" -ForegroundColor White
Write-Host "  condensecode . --preview      - Analyze project" -ForegroundColor White
Write-Host "  condensecode . -o code.md     - Generate code.md in current dir" -ForegroundColor White
Write-Host "  condense C:\OtherProject      - Analyze other project`n" -ForegroundColor White

Write-Host "Note: The output file is always created in your current working directory" -ForegroundColor Yellow
Write-Host "unless you specify an absolute path with -o`n" -ForegroundColor Yellow

Write-Host "Press any key to continue..." -ForegroundColor Gray
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")

