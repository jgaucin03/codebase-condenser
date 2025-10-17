# Changelog

## Version 1.1.0 - Latest Updates

### 🐛 Bug Fixes

**Fixed: --show-defaults now works without directory argument**
- Previously required a directory argument even though it didn't use it
- Now properly optional, making it easier to check default configuration
- Updated install.bat to properly test the script

**Fixed: Windows console encoding issues**
- Removed Unicode emoji characters that caused UnicodeEncodeError on Windows
- Replaced with ASCII-safe alternatives (e.g., ✓ → [SUCCESS], 📊 → [OVERALL STATISTICS])
- Tool now works flawlessly on Windows console (cmd.exe, PowerShell)

### ✨ New Features

**NEW: --preview mode**
A powerful new feature that analyzes your codebase before generating output!

**What it does:**
- Scans the entire directory structure
- Shows file type distribution with counts and sizes
- Displays which extensions are included/excluded
- Lists top directories by file count
- Provides filtering summary (what's included vs skipped)

**Intelligent Recommendations:**
- Suggests common directories to exclude (node_modules, __pycache__, .git, etc.)
- Highlights file extensions with many files not currently included
- Warns about large output sizes with suggestions to reduce
- Recommends focusing on specific main directories for large projects

**Usage:**
```bash
# Preview before condensing
python codebase_condenser.py . --preview

# Example output:
# [OVERALL STATISTICS]
# Total files found:        150
# Files after filtering:    45
# Total size (filtered):    2.5 MB
#
# [FILE TYPES DISTRIBUTION]
# Extension           Count    Total Size  Included?
# .py                    30      1.8 MB      [YES]
# .js                    25      500 KB      [YES]
# .o                     50      5.2 MB      [EXCLUDED]
# ...
#
# [RECOMMENDATIONS]
# >> File extensions with many files NOT currently included:
#   * .proto: 15 files - Add with: --include-ext .proto
```

### 📚 Documentation Updates

- Updated README.md with preview feature documentation
- Updated QUICKSTART.md with preview examples and tips
- Added preview to command reference
- Updated examples to encourage previewing first
- Created this CHANGELOG.md

### 🔧 Installation Improvements

**Updated install.bat:**
- Better error detection and reporting
- Shows actual error output if test fails
- Clearer success/failure messages
- More helpful guidance for users

## Version 1.0.0 - Initial Release

### Core Features
- Smart file filtering by extension and directory
- Binary file detection
- Size limits (per-file and total)
- Markdown output with syntax highlighting
- Cross-platform support (Windows, Linux, macOS)
- No external dependencies (Python stdlib only)
- 30+ default file extensions for common languages
- Smart default exclusions for build artifacts and dependencies

### Platform Support
- Windows (cmd.exe, PowerShell)
- Linux (bash, zsh, fish)
- macOS (bash, zsh)

### Documentation
- Comprehensive README
- Setup guide for all platforms
- Quick start guide
- Example output
- Project summary

---

## Upgrade Notes

### From 1.0.0 to 1.1.0

**No breaking changes!** All existing commands work exactly the same.

**New optional features:**
- Use `--preview` to analyze before condensing (highly recommended!)
- `--show-defaults` now works without directory argument

**Benefits:**
- Better workflow: preview → adjust filters → condense
- No more trial and error with large codebases
- Intelligent recommendations save time
- Works perfectly on Windows console now

**Recommended workflow:**
```bash
# 1. Preview and get recommendations
python codebase_condenser.py . --preview

# 2. Adjust based on recommendations (example)
python codebase_condenser.py . --exclude-dir tests --exclude-ext .json --preview

# 3. Generate final output
python codebase_condenser.py . --exclude-dir tests --exclude-ext .json -o CODEBASE.md
```

---

## Future Roadmap

Potential features for future versions:
- Configuration file support (.condenserrc)
- Template customization for output format
- Git integration (only include tracked files)
- Incremental updates (only changed files)
- Multiple output formats (JSON, plain text, etc.)
- Interactive mode for selecting files
- Progress bar for large codebases
- File content previews in preview mode

---

*Last updated: October 2025*

