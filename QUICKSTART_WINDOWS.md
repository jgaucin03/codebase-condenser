# Windows PowerShell - Quick Start Guide

## 🚀 Setup in 3 Steps (5 minutes)

### Step 1: Run the Automated Setup

Open PowerShell in the codebasesummary directory and run:

```powershell
.\setup-powershell.ps1
```

If you get an execution policy error:
```powershell
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
.\setup-powershell.ps1
```

The script will:
- ✅ Check Python installation
- ✅ Create/update your PowerShell profile
- ✅ Add the `condensecode` function
- ✅ Add helpful aliases
- ✅ Test everything works

### Step 2: Reload Your Profile

The setup script does this automatically, but if needed:
```powershell
. $PROFILE
```

### Step 3: Test It!

```powershell
# Test from current directory
condensecode --help

# Go to any project and use it
cd C:\MyProjects\SomeProject
condensecode . --preview
condensecode . -o codebase.md
```

---

## ✅ What You Get

After setup, these commands work from **any directory**:

### Main Command
```powershell
condensecode <directory> [options]
```

### Short Alias
```powershell
condense <directory> [options]
```

### Helper Commands
```powershell
cpreview <directory>    # Quick preview
cdefaults               # Show default configuration
```

---

## 📝 Usage Examples

### Analyze Current Directory
```powershell
cd C:\MyProjects\WebApp
condensecode . --preview
```

### Generate Output in Current Location
```powershell
cd C:\Documents
condensecode C:\Projects\MyAPI -o api_code.md
# api_code.md is created in C:\Documents (your current directory)
```

### Generate with Timestamp
```powershell
condensecode . -o "codebase_$(Get-Date -Format 'yyyy-MM-dd_HHmmss').md"
```

### Batch Process Multiple Projects
```powershell
cd C:\Reports
Get-ChildItem C:\Projects -Directory | ForEach-Object {
    condensecode $_.FullName -o "$($_.Name)_analysis.md"
}
# All .md files are created in C:\Reports
```

---

## 🎯 Key Points

### Output Location
**The output file is ALWAYS created in your current working directory** unless you specify an absolute path:

```powershell
# Current directory (where you are)
condensecode /some/project -o output.md

# Specific location (absolute path)
condensecode /some/project -o C:\Reports\output.md
```

### Input vs Output
- **Input (directory to scan)**: Can be anywhere (relative or absolute)
- **Output (.md file)**: Created in your current directory (or absolute path)

### Example Workflow
```powershell
# Step 1: Go where you want the output
cd C:\Analysis

# Step 2: Preview any project
condensecode C:\Projects\App1 --preview

# Step 3: Generate (output goes to C:\Analysis)
condensecode C:\Projects\App1 -o app1_code.md
condensecode C:\Projects\App2 -o app2_code.md
condensecode C:\Projects\App3 -o app3_code.md

# Now all .md files are in C:\Analysis
```

---

## 🛠️ Manual Setup (Alternative)

If you prefer to set it up manually:

### 1. Edit Your Profile
```powershell
notepad $PROFILE
```

### 2. Add This Code
```powershell
function condensecode {
    python "C:\Users\jg03g\iCloudDrive\Documents\DevTools\codebasesummary\codebase_condenser.py" $args
}
Set-Alias -Name condense -Value condensecode
```

**Update the path** to match your actual location!

### 3. Reload
```powershell
. $PROFILE
```

---

## 🔍 Verification Commands

Check everything is working:

```powershell
# Check function exists
Get-Command condensecode

# Check it works
condensecode --show-defaults

# Test from different directory
cd $HOME
condensecode --help

# Test output location
cd C:\Temp
Get-Location  # Shows C:\Temp
condensecode $HOME\Documents --preview -o test.md
Get-ChildItem test.md  # Should show test.md in C:\Temp
```

---

## 🆘 Troubleshooting

### "condensecode is not recognized"
```powershell
# Reload profile
. $PROFILE

# Check profile exists
Test-Path $PROFILE

# Check function in profile
Get-Content $PROFILE | Select-String "condensecode"
```

### "Execution Policy Error"
```powershell
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
```

### "Python not found"
```powershell
# Check Python
python --version

# If not found, ensure Python is in PATH
$env:Path -split ';' | Select-String "Python"
```

### Output Goes to Wrong Place
```powershell
# Check where you are
Get-Location

# Use absolute path for output
condensecode . -o C:\SpecificLocation\output.md
```

---

## 🎨 Pro Tips

### Create a Project Analysis Workflow
```powershell
# Add to your profile:
function Analyze-Project {
    param([string]$ProjectPath, [string]$OutputDir = "C:\CodeAnalysis")
    
    $projectName = Split-Path $ProjectPath -Leaf
    $timestamp = Get-Date -Format 'yyyy-MM-dd'
    $outputFile = Join-Path $OutputDir "${projectName}_${timestamp}.md"
    
    Write-Host "Analyzing: $projectName" -ForegroundColor Cyan
    condensecode $ProjectPath --preview
    
    $confirm = Read-Host "`nGenerate full analysis? (y/n)"
    if ($confirm -eq 'y') {
        condensecode $ProjectPath -o $outputFile --verbose
        Write-Host "`nOutput: $outputFile" -ForegroundColor Green
    }
}
```

Usage:
```powershell
Analyze-Project C:\Projects\MyApp
```

### Compare Before/After
```powershell
# Before changes
condensecode . -o before.md

# ... make changes ...

# After changes  
condensecode . -o after.md

# Compare
code --diff before.md after.md  # If using VS Code
```

---

## 📚 Next Steps

1. ✅ Run `.\setup-powershell.ps1`
2. ✅ Test with `condensecode --help`
3. ✅ Try `condensecode . --preview`
4. ✅ Generate your first codebase analysis!

**You're all set!** 🎉

For more options, see:
- `WINDOWS_SETUP.md` - Detailed setup options
- `README.md` - Complete documentation
- `QUICKSTART.md` - General quick start guide

