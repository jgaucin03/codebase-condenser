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

