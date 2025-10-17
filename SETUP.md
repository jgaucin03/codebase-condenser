# Setup Guide - Codebase Condenser

## Prerequisites

This tool requires Python 3.6 or higher. Here's how to install Python if you don't have it:

### Windows

1. **Download Python:**
   - Go to https://www.python.org/downloads/
   - Download the latest Python 3.x installer
   - **IMPORTANT**: During installation, check "Add Python to PATH"

2. **Verify Installation:**
   ```powershell
   python --version
   # or
   py --version
   ```

### Linux

```bash
# Ubuntu/Debian
sudo apt update
sudo apt install python3 python3-pip

# Fedora/RHEL
sudo dnf install python3 python3-pip

# Arch
sudo pacman -S python python-pip
```

### macOS

```bash
# Using Homebrew
brew install python3

# Or download from python.org
```

## Making the Tool Globally Available

### Option 1: Add to PATH (Windows - Recommended)

1. **Find your current directory path:**
   ```powershell
   Get-Location
   ```

2. **Add to User PATH:**
   - Press `Win + X` and select "System"
   - Click "Advanced system settings"
   - Click "Environment Variables"
   - Under "User variables", select "Path" and click "Edit"
   - Click "New" and paste your directory path
   - Click "OK" on all windows
   - **Restart PowerShell/Command Prompt**

3. **Use the tool:**
   ```powershell
   condensecode.bat --help
   # Or just:
   condensecode --help
   ```

### Option 2: Alias (Windows PowerShell)

Add to your PowerShell profile (`$PROFILE`):

```powershell
# Open profile
notepad $PROFILE

# Add this line (replace with your actual path):
function condensecode { python "C:\path\to\codebasesummary\codebase_condenser.py" $args }
```

Reload:
```powershell
. $PROFILE
```

### Option 3: Symbolic Link (Linux/macOS)

```bash
# Make script executable
chmod +x codebase_condenser.py

# Create symlink
sudo ln -s $(pwd)/codebase_condenser.py /usr/local/bin/condensecode

# Or use the shell wrapper
chmod +x condensecode.sh
sudo ln -s $(pwd)/condensecode.sh /usr/local/bin/condensecode
```

### Option 4: Run Directly (Any OS)

```bash
# Always works if Python is installed
python codebase_condenser.py [arguments]

# Or on Unix systems
./codebase_condenser.py [arguments]
```

## Quick Start

Once setup, try these commands:

```bash
# Show help
python codebase_condenser.py --help

# Show defaults
python codebase_condenser.py --show-defaults

# Condense current directory
python codebase_condenser.py .

# Condense with verbose output
python codebase_condenser.py . --verbose
```

## Troubleshooting

### "Python was not found"
- Install Python from python.org
- Make sure "Add to PATH" was checked during installation
- Restart your terminal after installation

### "Permission denied" (Linux/macOS)
- Make script executable: `chmod +x codebase_condenser.py`
- Use sudo for system-wide installation

### "Command not found" after adding to PATH
- Restart your terminal/command prompt
- Verify the directory is in PATH: `echo $env:PATH` (PowerShell) or `echo $PATH` (bash)

### Large output file
- Use `--max-total-size` to limit output
- Exclude directories: `--exclude-dir tests --exclude-dir docs`
- Exclude file types: `--exclude-ext .json --exclude-ext .md`

## Testing the Installation

Run this command to test:

```bash
python codebase_condenser.py --show-defaults
```

You should see a list of default include/exclude extensions and directories.

## Updating

To update the tool, simply replace `codebase_condenser.py` with the new version. No other changes needed if you're using PATH or symlinks.

