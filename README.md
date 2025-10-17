# Codebase Condenser

A powerful CLI tool to condense any codebase into a single, copy-pastable markdown file for easy analysis by LLMs.

## Features

- 📦 **Smart Defaults**: Includes common code file types (Python, JavaScript, C/C++, etc.)
- 🎯 **Flexible Filtering**: Include/exclude file extensions and directories
- 🔍 **Preview Mode**: Analyze codebase and get intelligent recommendations before generating output
- 📊 **Size Controls**: Set max file size and total output size limits
- 🔍 **Binary Detection**: Automatically skips binary files
- 📝 **Markdown Output**: Beautiful, syntax-highlighted code blocks
- 🚀 **Easy to Use**: Simple CLI interface with sensible defaults

## Installation

### Quick Setup (Make it globally available)

#### On Windows:
```powershell
# Add the script directory to your PATH (run as administrator or add permanently via System Properties)
$scriptPath = (Get-Location).Path
[Environment]::SetEnvironmentVariable("Path", $env:Path + ";$scriptPath", "User")

# Or create a batch wrapper in a directory that's already in PATH
# Create condensecode.bat with: python "C:\path\to\codebase_condenser.py" %*
```

#### On Linux/Mac:
```bash
# Make the script executable
chmod +x codebase_condenser.py

# Option 1: Create a symbolic link in a directory in your PATH
sudo ln -s $(pwd)/codebase_condenser.py /usr/local/bin/condensecode

# Option 2: Add an alias to your shell profile (~/.bashrc, ~/.zshrc, etc.)
echo "alias condensecode='python3 $(pwd)/codebase_condenser.py'" >> ~/.bashrc
source ~/.bashrc
```

### Requirements

- Python 3.6 or higher (no external dependencies!)

## Usage

### Basic Usage

```bash
# Preview codebase statistics and get recommendations
python codebase_condenser.py . --preview

# Condense current directory
python codebase_condenser.py .

# Condense a specific directory
python codebase_condenser.py /path/to/project

# Specify output file
python codebase_condenser.py . -o my_codebase.md
```

### Preview Mode (NEW!)

The `--preview` flag analyzes your codebase and provides intelligent recommendations without generating output:

```bash
# Preview with statistics and recommendations
python codebase_condenser.py . --preview
```

**Preview shows:**
- Total files and directories found
- File type distribution with sizes
- Which extensions are included/excluded
- Directory breakdown
- Intelligent recommendations for:
  - Common directories to exclude (node_modules, __pycache__, etc.)
  - File extensions with many files not currently included
  - Size warnings for large outputs
  - Suggestions for focusing on specific directories

### Advanced Options

```bash
# Add additional file extensions to include
python codebase_condenser.py . --include-ext .proto --include-ext .graphql

# Exclude specific file extensions
python codebase_condenser.py . --exclude-ext .json --exclude-ext .md

# Exclude specific directories
python codebase_condenser.py . --exclude-dir tests --exclude-dir docs

# Include only specific directories
python codebase_condenser.py . --include-dir src --include-dir lib

# Set maximum file size (in bytes)
python codebase_condenser.py . --max-size 500000  # 500KB max per file

# Set maximum total output size
python codebase_condenser.py . --max-total-size 50000000  # 50MB total

# Verbose output (see what's happening)
python codebase_condenser.py . --verbose

# Start from scratch (no default includes/excludes)
python codebase_condenser.py . --no-defaults --include-ext .py --include-ext .js

# Show default configuration
python codebase_condenser.py --show-defaults
```

### Examples

```bash
# Python project only
python codebase_condenser.py ~/my-python-app --include-ext .py -o python_code.md

# Web project (HTML, CSS, JS)
python codebase_condenser.py ./website --include-ext .html --include-ext .css --include-ext .js

# C/C++ project excluding build artifacts
python codebase_condenser.py . --exclude-ext .o --exclude-ext .a --exclude-dir build

# Full stack project, excluding tests and node_modules
python codebase_condenser.py . --exclude-dir tests --exclude-dir node_modules
```

## Default Configuration

### Included File Extensions
- **C/C++**: `.c`, `.cpp`, `.cc`, `.cxx`, `.h`, `.hpp`, `.hxx`
- **Python**: `.py`, `.pyw`
- **JavaScript/TypeScript**: `.js`, `.jsx`, `.ts`, `.tsx`, `.mjs`, `.cjs`
- **Web**: `.html`, `.htm`, `.css`, `.scss`, `.sass`, `.less`
- **Java**: `.java`
- **C#**: `.cs`
- **Go**: `.go`
- **Rust**: `.rs`
- **Ruby**: `.rb`
- **PHP**: `.php`
- **Shell**: `.sh`, `.bash`, `.zsh`, `.fish`
- **Config**: `.json`, `.yaml`, `.yml`, `.toml`, `.ini`, `.cfg`, `.conf`
- **Docs**: `.md`, `.rst`, `.txt`
- **Special files**: `Dockerfile`, `Makefile`, `Jenkinsfile`, `Vagrantfile`

### Excluded File Extensions
- **Compiled/Binary**: `.o`, `.obj`, `.a`, `.so`, `.dylib`, `.dll`, `.exe`, `.pyc`, `.class`, `.jar`
- **Assembly**: `.s`, `.ii`, `.asm`
- **Images**: `.png`, `.jpg`, `.gif`, `.bmp`, `.ico`, `.svg`
- **Archives**: `.zip`, `.tar`, `.gz`, `.bz2`, `.7z`, `.rar`
- **Other**: `.db`, `.sqlite`, `.log`, `.pdf`

### Excluded Directories
`node_modules`, `.git`, `__pycache__`, `.pytest_cache`, `venv`, `env`, `dist`, `build`, `target`, `.idea`, `.vscode`, `coverage`, and more.

Run `python codebase_condenser.py --show-defaults` to see the complete list.

## Output Format

The generated markdown file includes:
- **Header**: Source directory and metadata
- **Table of Contents**: Quick navigation to all files
- **File Contents**: Each file with syntax highlighting
- **Relative Paths**: Easy to understand file structure

Example output structure:
```markdown
# Codebase Summary

**Source Directory:** `/path/to/project`
**Total Files:** 42

## Table of Contents
- [src/main.py](#srcmainpy)
- [src/utils.py](#srcutilspy)
...

---

## src/main.py

**Path:** `src/main.py`

```python
# File contents here...
```

---
```

## Tips

1. **For Large Codebases**: Use `--verbose` to monitor progress and `--max-total-size` to limit output
2. **For Specific Analysis**: Use `--include-dir` to focus on specific modules
3. **Clean Output**: Exclude test files, documentation, and config files if not needed
4. **LLM Token Limits**: Be mindful of the total output size for your LLM's context window

## Troubleshooting

**Issue**: Script not found when running globally
- **Solution**: Ensure the script directory is in your PATH or use the full path

**Issue**: Binary files included
- **Solution**: The script auto-detects binary files, but you can add extensions to `--exclude-ext`

**Issue**: Output too large
- **Solution**: Use `--max-total-size` or exclude directories/extensions

## License

This tool is free to use and modify as needed.



<!-- ===== AUTOMERGE: START ===== -->


---

# From: EXAMPLE_OUTPUT.md

# Example Output

This is what the generated `CODEBASE.md` file will look like:

---

# Codebase Summary

**Source Directory:** `/home/user/my-project`

**Generated:** CODEBASE.md

**Total Files:** 3

---

## Table of Contents

- [src/main.py](#srcmainpy)
- [src/utils.py](#srcutilspy)
- [README.md](#readmemd)

---

## src/main.py

**Path:** `src/main.py`

```python
#!/usr/bin/env python3
"""Main application entry point."""

from utils import greet

def main():
    greet("World")
    
if __name__ == "__main__":
    main()
```

---

## src/utils.py

**Path:** `src/utils.py`

```python
"""Utility functions."""

def greet(name):
    """Greet someone."""
    print(f"Hello, {name}!")
```

---

## README.md

**Path:** `README.md`

```md
# My Project

A simple example project.

## Usage

Run with:
```
python src/main.py
```
```

---

# Features of the Output

1. **Clean Headers**: Each file clearly labeled with its path
2. **Syntax Highlighting**: Proper language detection for code blocks
3. **Table of Contents**: Quick navigation links to all files
4. **Relative Paths**: Shows file structure clearly
5. **Metadata**: Source directory and file count at top
6. **Separators**: Clean visual separation between files
7. **Copy-Paste Ready**: Perfect for pasting into LLMs like ChatGPT, Claude, etc.

# Use Cases

- **Code Review**: Share entire codebase for AI-assisted review
- **Documentation**: Generate comprehensive code documentation
- **Analysis**: Ask LLMs to analyze architecture, find bugs, suggest improvements
- **Learning**: Study code structure and patterns
- **Debugging**: Get help with complex multi-file issues
- **Refactoring**: Plan large-scale refactoring with AI assistance




---

# From: INDEX.md

# 📑 Codebase Condenser - Complete Index

## 🚀 **START HERE**: Quick Navigation

### 1️⃣ First Time User?
👉 **Read:** [`QUICKSTART.md`](QUICKSTART.md) - Get running in 3 steps!

### 2️⃣ Need Installation Help?
👉 **Windows PowerShell:** [`QUICKSTART_WINDOWS.md`](QUICKSTART_WINDOWS.md) - Windows-specific setup (5 min)  
👉 **All Platforms:** [`SETUP.md`](SETUP.md) - Detailed setup for all platforms

### 3️⃣ Want Full Documentation?
👉 **Read:** [`README.md`](README.md) - Complete feature guide

### 4️⃣ Curious About Output?
👉 **Read:** [`EXAMPLE_OUTPUT.md`](EXAMPLE_OUTPUT.md) - See what gets generated

### 5️⃣ Want Technical Overview?
👉 **Read:** [`PROJECT_SUMMARY.md`](PROJECT_SUMMARY.md) - Complete project details

---

## 📂 File Structure

```
codebasesummary/
│
├── 🐍 codebase_condenser.py    # Main Python script (700+ lines)
│
├── 🪟 condensecode.bat          # Windows wrapper script
├── 🐧 condensecode.sh           # Linux/Mac wrapper script
├── 🔧 install.bat               # Installation checker (Windows)
├── ⚡ setup-powershell.ps1      # Automated PowerShell setup (NEW!)
│
├── 📖 INDEX.md                  # This file - navigation guide
├── 📘 README.md                 # Main documentation
├── 📗 SETUP.md                  # Installation & setup guide
├── 📙 QUICKSTART.md             # Quick start in 3 steps
├── 🪟 QUICKSTART_WINDOWS.md     # Windows PowerShell setup (NEW!)
├── 🪟 WINDOWS_SETUP.md          # Detailed Windows setup (NEW!)
├── 📕 PROJECT_SUMMARY.md        # Complete project overview
├── 📔 EXAMPLE_OUTPUT.md         # Sample output file
└── 📋 CHANGELOG.md              # Version history (NEW!)
```

---

## 🎯 Files by Purpose

### Core Tool Files
| File | Purpose | When to Use |
|------|---------|-------------|
| `codebase_condenser.py` | Main Python script | Always - this is the tool! |
| `condensecode.bat` | Windows wrapper | Windows users (after adding to PATH) |
| `condensecode.sh` | Unix/Linux/Mac wrapper | Linux/Mac users (after making executable) |
| `install.bat` | Installation checker | First time setup on Windows |

### Documentation Files
| File | Purpose | When to Read |
|------|---------|--------------|
| `INDEX.md` | This file - navigation | Start here for overview |
| `QUICKSTART.md` | 3-step quick start | Want to get started fast |
| `QUICKSTART_WINDOWS.md` | Windows PowerShell setup | Windows user - fastest setup! |
| `WINDOWS_SETUP.md` | Detailed Windows guide | Windows user - need details |
| `SETUP.md` | Installation guide (all platforms) | Linux/Mac or detailed setup |
| `README.md` | Full documentation | Want complete details |
| `EXAMPLE_OUTPUT.md` | Sample output | Want to see what it produces |
| `PROJECT_SUMMARY.md` | Technical overview | Want to understand the project |
| `CHANGELOG.md` | Version history | See what's new |

---

## ⚡ Quick Commands Reference

### Show Help
```bash
python codebase_condenser.py --help
```

### Show Defaults
```bash
python codebase_condenser.py --show-defaults
```

### Basic Usage
```bash
# Condense current directory
python codebase_condenser.py .

# With custom output
python codebase_condenser.py . -o my_code.md

# Verbose mode
python codebase_condenser.py . --verbose
```

### Advanced Usage
```bash
# Exclude directories
python codebase_condenser.py . --exclude-dir tests --exclude-dir docs

# Include only specific directories
python codebase_condenser.py . --include-dir src

# Add custom file types
python codebase_condenser.py . --include-ext .proto --include-ext .graphql

# Control size
python codebase_condenser.py . --max-size 1000000 --max-total-size 50000000
```

---

## 🔍 Find What You Need

### "I want to..."

#### ...get started quickly
→ [`QUICKSTART.md`](QUICKSTART.md)

#### ...set up on Windows PowerShell (FASTEST!)
→ [`QUICKSTART_WINDOWS.md`](QUICKSTART_WINDOWS.md) - Just run `.\setup-powershell.ps1`!

#### ...install Python
→ [`SETUP.md`](SETUP.md) - Prerequisites section

#### ...make it globally available
→ **Windows:** [`QUICKSTART_WINDOWS.md`](QUICKSTART_WINDOWS.md)  
→ **Other:** [`SETUP.md`](SETUP.md) - "Making the Tool Globally Available" section

#### ...see all features
→ [`README.md`](README.md) - Features section

#### ...see example output
→ [`EXAMPLE_OUTPUT.md`](EXAMPLE_OUTPUT.md)

#### ...understand the defaults
```bash
python codebase_condenser.py --show-defaults
```

#### ...know what file types are supported
→ [`README.md`](README.md) - Default Configuration section

#### ...exclude certain files/directories
→ [`README.md`](README.md) - Advanced Options section

#### ...troubleshoot issues
→ [`SETUP.md`](SETUP.md) - Troubleshooting section

#### ...understand how it works
→ [`PROJECT_SUMMARY.md`](PROJECT_SUMMARY.md) - Technical Details section

#### ...customize it
→ [`PROJECT_SUMMARY.md`](PROJECT_SUMMARY.md) - Customization section

---

## 🎓 Learning Path

### Beginner
1. Read [`QUICKSTART.md`](QUICKSTART.md)
2. Run `python codebase_condenser.py --show-defaults`
3. Try `python codebase_condenser.py . --verbose`
4. Check the generated `CODEBASE.md`

### Intermediate
1. Read [`README.md`](README.md) - Advanced Options
2. Experiment with `--include-ext` and `--exclude-dir`
3. Try different projects and configurations
4. Set up global access via [`SETUP.md`](SETUP.md)

### Advanced
1. Read [`PROJECT_SUMMARY.md`](PROJECT_SUMMARY.md)
2. Customize defaults in the Python script
3. Create language-specific wrapper scripts
4. Contribute improvements!

---

## ❓ FAQ Quick Links

**Q: How do I install Python?**
→ [`SETUP.md`](SETUP.md) - Prerequisites

**Q: How do I make it globally available?**
→ [`SETUP.md`](SETUP.md) - Making the Tool Globally Available

**Q: What file types are included by default?**
→ Run: `python codebase_condenser.py --show-defaults`

**Q: How do I exclude node_modules?**
→ It's already excluded by default!

**Q: How do I add support for .proto files?**
→ Use: `--include-ext .proto`

**Q: The output is too large, what do I do?**
→ Use: `--max-total-size` or `--exclude-dir`

**Q: Can I only include certain directories?**
→ Use: `--include-dir src --include-dir lib`

**Q: How do I see what's being processed?**
→ Use: `--verbose` or `-v`

---

## 🏆 Best Practices

1. **First Time**: Run with `--verbose` to understand what's happening
2. **Large Projects**: Use `--include-dir` to focus on relevant code
3. **Clean Output**: Exclude tests, docs, and build artifacts
4. **LLM Analysis**: Keep under 100MB for best LLM compatibility
5. **Reusability**: Create wrapper scripts for common use cases

---

## 🛠️ Next Steps

### ✅ Prerequisites Check
- [ ] Python 3.6+ installed
- [ ] Run: `.\install.bat` (Windows) or check manually

### ✅ First Run
- [ ] Read [`QUICKSTART.md`](QUICKSTART.md)
- [ ] Test: `python codebase_condenser.py --show-defaults`
- [ ] Try: `python codebase_condenser.py . --verbose`

### ✅ Setup for Regular Use
- [ ] Follow [`SETUP.md`](SETUP.md) to make globally available
- [ ] Create shortcuts/aliases for common use cases
- [ ] Bookmark this INDEX.md for reference

### ✅ Master the Tool
- [ ] Read [`README.md`](README.md) fully
- [ ] Experiment with different options
- [ ] Use it on real projects
- [ ] Share with team members!

---

## 📞 Support

### Getting Help
1. Check relevant documentation file from index above
2. Review [`SETUP.md`](SETUP.md) troubleshooting section
3. Run with `--verbose` to see detailed output
4. Check Python installation: `python --version`

### Common Issues
- **"Python not found"** → Install Python, add to PATH
- **"No files found"** → Check include/exclude filters
- **Output too large** → Use `--max-total-size` or exclude more
- **Script won't run** → Check Python installation with `.\install.bat`

---

## 🎉 You're All Set!

Pick your starting point from the navigation above and start condensing codebases!

**Most users start here:** [`QUICKSTART.md`](QUICKSTART.md) ⚡

---

*Created: Your complete codebase condensing solution for LLM analysis* 🚀




---

# From: PROJECT_SUMMARY.md

# Codebase Condenser - Project Summary

## 📦 What Was Created

A complete, production-ready CLI tool for condensing codebases into single markdown files optimized for LLM analysis.

### Core Files

1. **`codebase_condenser.py`** (Main Tool)
   - Full-featured Python CLI application
   - ~450 lines of well-documented code
   - Uses only Python standard library (no dependencies!)
   - Cross-platform compatible (Windows, Linux, macOS)

2. **`condensecode.bat`** (Windows Wrapper)
   - Convenient batch file for Windows users
   - Automatically finds and runs the Python script

3. **`condensecode.sh`** (Unix/Linux/Mac Wrapper)
   - Shell script for Unix-like systems
   - Make executable with `chmod +x condensecode.sh`

4. **`install.bat`** (Installation Checker)
   - Verifies Python installation
   - Tests the script
   - Provides helpful error messages and next steps

### Documentation Files

5. **`README.md`** (Main Documentation)
   - Comprehensive feature overview
   - Installation instructions
   - Usage examples
   - Default configuration details
   - Troubleshooting guide

6. **`SETUP.md`** (Setup Guide)
   - Detailed installation instructions for all platforms
   - Multiple methods for making the tool globally available
   - Troubleshooting section
   - Testing instructions

7. **`QUICKSTART.md`** (Quick Start Guide)
   - 3-step getting started guide
   - Common usage patterns
   - Pro tips
   - Quick reference table

8. **`EXAMPLE_OUTPUT.md`** (Example)
   - Shows what the generated markdown looks like
   - Explains output features
   - Lists use cases

9. **`PROJECT_SUMMARY.md`** (This File)
   - Complete project overview
   - Technical details
   - Usage guide

## ✨ Key Features

### Smart Filtering
- **30+ default file extensions** for common programming languages
- **Custom include/exclude** file extensions via CLI
- **Directory filtering** (include or exclude specific directories)
- **Binary file detection** (automatically skipped)
- **Size limits** (per-file and total output)

### Default Included Languages
- C/C++, Python, JavaScript/TypeScript, Java, C#, Go, Rust, Ruby, PHP
- Web (HTML, CSS, SCSS, SASS, LESS)
- Config files (JSON, YAML, TOML, INI)
- Shell scripts, Makefiles, Dockerfiles
- Documentation (Markdown, RST, TXT)

### Default Excluded
- Compiled files (.o, .pyc, .class, .jar)
- Binary files (.exe, .dll, .so)
- Assembly (.s, .asm)
- Images, archives, databases, logs
- Common build/cache directories (node_modules, __pycache__, build, dist, .git)

### Output Features
- Clean markdown formatting
- Syntax-highlighted code blocks
- Table of contents with navigation links
- File metadata (path, size)
- Relative paths for clarity
- LLM-optimized structure

## 🚀 How It Works

1. **Parse Arguments**: Uses Python's `argparse` for robust CLI handling
2. **Build Filter Sets**: Combines defaults with user options
3. **Scan Directory**: Walks directory tree recursively
4. **Filter Files**: Applies extension and directory filters
5. **Check Binary**: Skips binary files automatically
6. **Size Limits**: Enforces file and total size limits
7. **Generate Markdown**: Creates formatted output with TOC and syntax highlighting

## 📊 Technical Details

### Language & Requirements
- **Language**: Python 3.6+
- **Dependencies**: None (uses only standard library!)
- **Cross-platform**: Works on Windows, Linux, macOS
- **File Size**: ~450 lines of clean, documented code

### Key Python Modules Used
- `argparse`: Command-line argument parsing
- `pathlib`: Modern path handling
- `os`: File system operations
- `typing`: Type hints for code clarity

### Architecture
```
User Input (CLI)
    ↓
Argument Parser
    ↓
Filter Builder (include/exclude sets)
    ↓
Directory Walker
    ↓
File Collector (with filters)
    ↓
Binary Detection
    ↓
Markdown Generator
    ↓
Output File
```

## 🎯 Use Cases

1. **LLM Code Analysis**
   - Paste entire codebase into ChatGPT/Claude/etc.
   - Get architecture reviews, bug detection, suggestions

2. **Documentation**
   - Generate comprehensive code snapshots
   - Share code context with team members

3. **Code Review**
   - Prepare code for remote review
   - AI-assisted code review

4. **Learning & Study**
   - Analyze codebases for learning
   - Study design patterns and architecture

5. **Debugging**
   - Share multi-file bug context
   - Get AI help with complex issues

6. **Migration Planning**
   - Analyze legacy code
   - Plan refactoring with AI assistance

## 📝 Command Line Interface

### Basic Usage
```bash
python codebase_condenser.py <directory> [options]
```

### Key Options
- `-o, --output`: Output filename (default: CODEBASE.md)
- `--include-ext`: Add file extensions to include
- `--exclude-ext`: Add file extensions to exclude
- `--include-dir`: Only include specific directories
- `--exclude-dir`: Exclude specific directories
- `--no-defaults`: Start from scratch (no defaults)
- `--max-size`: Max file size to include (default: 10MB)
- `--max-total-size`: Max total output size (default: 100MB)
- `--verbose, -v`: Show detailed progress
- `--show-defaults`: Display default configuration

### Examples

**Basic condensation:**
```bash
python codebase_condenser.py .
```

**Python project:**
```bash
python codebase_condenser.py ~/my-app --exclude-dir venv -o my_app_code.md
```

**JavaScript project:**
```bash
python codebase_condenser.py . --exclude-dir node_modules --exclude-dir dist
```

**Only specific files:**
```bash
python codebase_condenser.py . --no-defaults --include-ext .py --include-ext .js
```

**With size limits:**
```bash
python codebase_condenser.py . --max-size 500000 --max-total-size 50000000
```

## 🔧 Installation Options

### Option 1: Direct Use (No Installation)
```bash
python codebase_condenser.py [args]
```

### Option 2: Add to PATH (Windows)
1. Add script directory to Windows PATH
2. Use: `condensecode.bat [args]`

### Option 3: Symbolic Link (Linux/Mac)
```bash
sudo ln -s $(pwd)/codebase_condenser.py /usr/local/bin/condensecode
# Use: condensecode [args]
```

### Option 4: Alias (All Platforms)
Add to shell profile:
```bash
alias condensecode='python /path/to/codebase_condenser.py'
```

## 📈 Performance & Limits

### Default Limits
- **Max file size**: 10 MB per file
- **Max total size**: 100 MB total output
- Both configurable via CLI

### Performance
- **Fast scanning**: Uses efficient os.walk()
- **Binary detection**: Only reads first 8KB of files
- **Memory efficient**: Streams file content
- **No external dependencies**: Instant startup

### Typical Output Sizes
- Small project (10-50 files): 100-500 KB
- Medium project (50-200 files): 500 KB - 5 MB
- Large project (200+ files): 5-50 MB

## 🛠️ Customization

### Adding New Default Extensions
Edit `DEFAULT_INCLUDE_EXTENSIONS` in the script:
```python
DEFAULT_INCLUDE_EXTENSIONS = [
    # ... existing ...
    '.proto',  # Protocol Buffers
    '.graphql',  # GraphQL
    # ... etc
]
```

### Adding New Excluded Directories
Edit `DEFAULT_EXCLUDE_DIRS` in the script:
```python
DEFAULT_EXCLUDE_DIRS = [
    # ... existing ...
    'vendor',  # Go vendor
    '.next',  # Next.js
    # ... etc
]
```

### Creating Language-Specific Presets
Create wrapper scripts:
```bash
# python_condense.bat
@echo off
python codebase_condenser.py %1 --exclude-dir venv --exclude-ext .pyc -o %1_code.md
```

## 🎓 Learning from This Project

This tool demonstrates:
- Clean CLI design with argparse
- Cross-platform file handling with pathlib
- Efficient directory traversal
- Binary file detection
- Markdown generation
- Error handling and user feedback
- Comprehensive documentation
- No-dependency philosophy

## 🔐 Security Considerations

- **No network access**: Fully offline
- **No code execution**: Only reads files
- **Respects .gitignore**: Excludes .git by default
- **Size limits**: Prevents memory issues
- **Binary detection**: Avoids including sensitive binaries

## 📦 Distribution

### As-Is Use
Simply share the `codebase_condenser.py` file

### Package Installation
Could be packaged as:
- PyPI package (`pip install codebase-condenser`)
- Standalone executable (PyInstaller)
- Docker container
- GitHub release

## 🚦 Next Steps

1. **Install Python** (if not already installed)
2. **Run installation checker**: `.\install.bat`
3. **Test the tool**: `python codebase_condenser.py --show-defaults`
4. **Try it**: `python codebase_condenser.py . --verbose`
5. **Review output**: Open `CODEBASE.md`
6. **Make it global**: Follow `SETUP.md` instructions

## 📚 Documentation Index

- **`README.md`**: Full documentation and features
- **`SETUP.md`**: Installation and setup guide
- **`QUICKSTART.md`**: Quick start in 3 steps
- **`EXAMPLE_OUTPUT.md`**: Sample output file
- **`PROJECT_SUMMARY.md`**: This comprehensive overview

## ✅ Quality Checklist

- [x] Cross-platform compatible
- [x] No external dependencies
- [x] Comprehensive error handling
- [x] Binary file detection
- [x] Size limits (file and total)
- [x] Verbose mode for debugging
- [x] Clean, documented code
- [x] No linter errors
- [x] Help documentation
- [x] Multiple installation methods
- [x] Example outputs
- [x] Troubleshooting guide

## 🎉 Success!

You now have a professional, production-ready tool for condensing codebases! This tool will help you leverage LLMs for code analysis, review, and improvement.

**Happy coding and analyzing!** 🚀




---

# From: QUICKSTART.md

# Quick Start Guide

## ⚡ Get Started in 3 Steps

### Step 1: Install Python (if not already installed)

**Check if Python is installed:**
```bash
python --version
```

**If not installed:**
- Windows: Download from https://www.python.org/downloads/ (check "Add to PATH"!)
- Mac: `brew install python3` or download from python.org
- Linux: `sudo apt install python3` (Ubuntu/Debian)

**Or run the installation checker:**
```bash
.\install.bat        # Windows
./install.sh         # Linux/Mac (if you create one)
```

### Step 2: Test the Tool

```bash
# Show help
python codebase_condenser.py --help

# Show default configuration
python codebase_condenser.py --show-defaults
```

### Step 3: Preview & Condense Your First Codebase

```bash
# RECOMMENDED: Preview first to see what will be included
python codebase_condenser.py . --preview

# Basic usage - condense current directory
python codebase_condenser.py .

# With custom output name
python codebase_condenser.py . -o my_codebase.md

# Condense a specific directory
python codebase_condenser.py /path/to/project

# Verbose mode (see what's happening)
python codebase_condenser.py . --verbose
```

## 🚀 Common Usage Patterns

### For Python Projects
```bash
python codebase_condenser.py . --exclude-dir venv --exclude-dir __pycache__
```

### For JavaScript Projects
```bash
python codebase_condenser.py . --exclude-dir node_modules --exclude-dir dist
```

### For C/C++ Projects
```bash
python codebase_condenser.py . --exclude-ext .o --exclude-ext .a --exclude-dir build
```

### Include Only Specific Directories
```bash
python codebase_condenser.py . --include-dir src --include-dir lib
```

### Add Custom File Types
```bash
python codebase_condenser.py . --include-ext .proto --include-ext .graphql
```

### Exclude Documentation/Tests
```bash
python codebase_condenser.py . --exclude-dir docs --exclude-dir tests
```

## 📋 All Command Line Options

```
positional arguments:
  directory             Path to the codebase directory to condense

optional arguments:
  -h, --help            Show help message
  -o, --output OUTPUT   Output file name (default: CODEBASE.md)
  --include-ext EXT     Additional file extensions to include
  --exclude-ext EXT     File extensions to exclude
  --include-dir DIR     Specific directories to include
  --exclude-dir DIR     Directories to exclude
  --no-defaults         Don't use default include/exclude lists
  --max-size BYTES      Maximum file size to include (default: 10MB)
  --max-total-size      Maximum total output size (default: 100MB)
  --show-defaults       Show default configuration and exit
  --preview             Preview codebase with statistics and recommendations
  --verbose, -v         Verbose output
```

## 🎯 Making it Globally Available (Optional)

### Windows (Easy Way)
1. Press `Win + R`, type `sysdm.cpl`, press Enter
2. Go to "Advanced" tab → "Environment Variables"
3. Under "User variables", edit "Path"
4. Add the directory containing `codebase_condenser.py`
5. Restart terminal
6. Now use: `condensecode.bat [arguments]`

### Linux/Mac (Easy Way)
```bash
chmod +x codebase_condenser.py
sudo ln -s $(pwd)/codebase_condenser.py /usr/local/bin/condensecode
# Now use: condensecode [arguments]
```

## 💡 Pro Tips

1. **Always preview first:**
   ```bash
   python codebase_condenser.py . --preview
   ```
   Get intelligent recommendations on what to include/exclude!

2. **Limit output size for large codebases:**
   ```bash
   python codebase_condenser.py . --max-total-size 10000000  # 10MB
   ```

3. **Focus on specific parts:**
   ```bash
   python codebase_condenser.py . --include-dir src --exclude-dir tests
   ```

4. **Custom file types only:**
   ```bash
   python codebase_condenser.py . --no-defaults --include-ext .py --include-ext .js
   ```

## 📚 What Gets Generated?

A single markdown file (`CODEBASE.md`) containing:
- Header with metadata
- Table of contents with links
- All code files with syntax highlighting
- Clear file paths and structure
- Ready to paste into any LLM (ChatGPT, Claude, etc.)

**See `EXAMPLE_OUTPUT.md` for a sample output!**

## 🆘 Troubleshooting

| Problem | Solution |
|---------|----------|
| "Python not found" | Install Python and add to PATH |
| "No files found" | Check your include/exclude filters |
| Output too large | Use `--max-total-size` or exclude more dirs |
| Binary files included | They're auto-skipped, but add to `--exclude-ext` if needed |
| Permission errors | Run with appropriate permissions or exclude protected dirs |

## 📖 More Information

- **Full documentation**: See `README.md`
- **Setup guide**: See `SETUP.md`
- **Example output**: See `EXAMPLE_OUTPUT.md`

## 🎉 You're Ready!

Try it now:
```bash
python codebase_condenser.py . -o CODEBASE.md --verbose
```

Then open `CODEBASE.md` and copy-paste it into your favorite LLM for analysis!




---

# From: QUICKSTART_WINDOWS.md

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




---

# From: SETUP.md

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




---

# From: WINDOWS_SETUP.md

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



<!-- ===== AUTOMERGE: END ===== -->

