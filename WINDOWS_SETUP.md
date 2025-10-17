# Windows PowerShell Setup Guide

This guide will help you make `codebase_condenser.py` globally accessible from any directory in PowerShell.

## ✅ Verified Behavior

- **Input**: The script scans the directory you specify (e.g., `.` for current directory)
- **Output**: The generated `.md` file is created in your **current working directory**

Example:
```powershell
cd C:\MyProjects\ProjectA
condensecode C:\SomeOtherProject\code -o analysis.md
# Result: analysis.md is created in C:\MyProjects\ProjectA (your current directory)
```

---

## 🚀 Setup Options (Choose One)

### **Option 1: PowerShell Profile Function (RECOMMENDED)**

This is the easiest and most flexible method.

#### Step 1: Check if you have a PowerShell profile
```powershell
Test-Path $PROFILE
```

If it says `False`, create one:
```powershell
New-Item -Path $PROFILE -Type File -Force
```

#### Step 2: Edit your profile
```powershell
notepad $PROFILE
```

#### Step 3: Add this function to your profile
```powershell
# Codebase Condenser - Global function
function condensecode {
    python "C:\Users\jg03g\iCloudDrive\Documents\DevTools\codebasesummary\codebase_condenser.py" $args
}

# Optional: Shorter alias
Set-Alias -Name condense -Value condensecode
```

**Replace** `C:\Users\jg03g\iCloudDrive\Documents\DevTools\codebasesummary\` with your actual path!

#### Step 4: Reload your profile
```powershell
. $PROFILE
```

#### Step 5: Test it!
```powershell
# From any directory:
condensecode --help
condensecode . --preview
condensecode . -o CODEBASE.md

# Or use the shorter alias:
condense . --preview
```

---

### **Option 2: Add Directory to PATH**

Permanently add the script directory to your system PATH.

#### Step 1: Copy your script directory path
```
C:\Users\jg03g\iCloudDrive\Documents\DevTools\codebasesummary
```

#### Step 2: Add to PATH (GUI Method)
1. Press `Win + X` and select **System**
2. Click **Advanced system settings** (right side)
3. Click **Environment Variables** button
4. Under **User variables**, select **Path** and click **Edit**
5. Click **New**
6. Paste your script directory path
7. Click **OK** on all windows

#### Step 3: Restart PowerShell

#### Step 4: Use the batch wrapper
```powershell
# From any directory:
condensecode.bat . --preview
condensecode.bat . -o CODEBASE.md
```

**Note**: Windows will find `condensecode.bat` in your PATH automatically.

---

### **Option 3: Copy to System Directory**

Copy the script to a directory already in your PATH.

#### Step 1: Find a directory in your PATH
```powershell
$env:Path -split ';' | Select-Object -First 10
```

Common options:
- `C:\Windows\System32` (requires admin, not recommended for scripts)
- `C:\Users\YourName\AppData\Local\Programs\Python\Python313\Scripts` (Python Scripts folder)

#### Step 2: Copy the script
```powershell
# Example using Python Scripts folder:
Copy-Item codebase_condenser.py "$env:APPDATA\..\Local\Programs\Python\Python313\Scripts\"
```

#### Step 3: Create a batch wrapper in the same location
Create `condensecode.bat`:
```batch
@echo off
python "%~dp0codebase_condenser.py" %*
```

#### Step 4: Use from anywhere
```powershell
condensecode . --preview
```

---

## 🎯 Quick Setup Script (Automated Option 1)

Save this as `setup-powershell.ps1` and run it:

```powershell
# Setup script for Codebase Condenser
$scriptPath = "$PSScriptRoot\codebase_condenser.py"

# Check if Python is available
if (-not (Get-Command python -ErrorAction SilentlyContinue)) {
    Write-Error "Python is not installed or not in PATH!"
    exit 1
}

# Create or update PowerShell profile
if (-not (Test-Path $PROFILE)) {
    New-Item -Path $PROFILE -Type File -Force | Out-Null
    Write-Host "Created PowerShell profile at: $PROFILE" -ForegroundColor Green
}

# Add function to profile if not already there
$functionCode = @"

# Codebase Condenser - Added by setup script
function condensecode {
    python "$scriptPath" `$args
}
Set-Alias -Name condense -Value condensecode -Force

"@

$profileContent = Get-Content $PROFILE -Raw -ErrorAction SilentlyContinue

if ($profileContent -notlike "*condensecode*") {
    Add-Content -Path $PROFILE -Value $functionCode
    Write-Host "Added condensecode function to your PowerShell profile!" -ForegroundColor Green
    Write-Host "Reload with: . `$PROFILE" -ForegroundColor Yellow
} else {
    Write-Host "condensecode function already exists in profile." -ForegroundColor Yellow
}

Write-Host "`nSetup complete! Run these commands:" -ForegroundColor Cyan
Write-Host "  . `$PROFILE              # Reload profile" -ForegroundColor White
Write-Host "  condensecode --help     # Test the command" -ForegroundColor White
Write-Host "  condense . --preview    # Use the short alias" -ForegroundColor White
```

**To run:**
```powershell
# Navigate to the script directory
cd C:\Users\jg03g\iCloudDrive\Documents\DevTools\codebasesummary

# Run the setup script
.\setup-powershell.ps1

# Reload your profile
. $PROFILE

# Test it!
condensecode --help
```

---

## 📝 Usage Examples

Once set up, you can use it from **any directory**:

```powershell
# Preview any project
cd C:\MyProjects\WebApp
condensecode . --preview

# Condense current directory
condensecode . -o webapp_code.md

# Condense a different directory, output to current location
cd C:\Documents
condensecode C:\Projects\MyAPI -o api_analysis.md
# api_analysis.md will be created in C:\Documents

# Use full path for output in a different location
condensecode . -o C:\Reports\codebase_$(Get-Date -Format 'yyyy-MM-dd').md

# Combine with other PowerShell features
Get-ChildItem C:\Projects -Directory | ForEach-Object {
    condensecode $_.FullName -o "analysis_$($_.Name).md"
}
```

---

## 🔍 Verification

Test that everything works:

```powershell
# 1. Check the function exists
Get-Command condensecode

# 2. Check it's accessible
condensecode --version  # (or --help)

# 3. Test from different directory
cd $HOME
condensecode --show-defaults

# 4. Test output location
cd C:\Temp
condensecode C:\Users\jg03g\iCloudDrive\Documents\DevTools\codebasesummary --preview
# Should analyze the codebasesummary directory but work from C:\Temp
```

---

## 🛠️ Troubleshooting

### "condensecode is not recognized..."
- **If using Option 1**: Make sure you reloaded your profile with `. $PROFILE`
- **If using Option 2**: Make sure you restarted PowerShell after editing PATH
- Check that Python is in your PATH: `python --version`

### "The term '.' is not recognized..."
- Use `. $PROFILE` (with space) not `.$PROFILE`

### Output file created in wrong location
- The output is **always** created relative to your **current working directory**
- Use `Get-Location` to check where you are
- Use absolute paths for `-o` if you want output elsewhere

### Profile doesn't persist
- Make sure you're editing the right profile: `echo $PROFILE`
- Common profile location: `C:\Users\YourName\Documents\PowerShell\Microsoft.PowerShell_profile.ps1`

### PowerShell execution policy prevents profile
```powershell
# Check current policy
Get-ExecutionPolicy

# If it's Restricted, change it (run as Administrator)
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
```

---

## 🎨 Advanced PowerShell Integration

### Auto-completion
Add to your profile for tab completion:
```powershell
Register-ArgumentCompleter -CommandName condensecode -ParameterName ScriptBlock {
    param($commandName, $parameterName, $wordToComplete, $commandAst, $fakeBoundParameters)
    
    $options = @('--preview', '--show-defaults', '--verbose', '-o', '--include-ext', '--exclude-ext', '--include-dir', '--exclude-dir', '--no-defaults', '--max-size', '--max-total-size')
    
    $options | Where-Object { $_ -like "$wordToComplete*" } | ForEach-Object {
        [System.Management.Automation.CompletionResult]::new($_, $_, 'ParameterValue', $_)
    }
}
```

### Helper functions
```powershell
# Quick preview function
function cpreview { condensecode $args --preview }

# Generate with timestamp
function cgen { 
    $timestamp = Get-Date -Format 'yyyy-MM-dd_HHmmss'
    condensecode $args -o "codebase_$timestamp.md"
}

# Preview and generate if user confirms
function ccheck {
    condensecode $args --preview
    $response = Read-Host "Generate output? (y/n)"
    if ($response -eq 'y') {
        condensecode $args
    }
}
```

---

## 📚 Next Steps

1. Choose your preferred setup option (Option 1 recommended)
2. Follow the setup steps
3. Test with `condensecode --help`
4. Try `condensecode . --preview` in a project directory
5. Start condensing codebases!

**Happy coding!** 🚀

