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

