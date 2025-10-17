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

