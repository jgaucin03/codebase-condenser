#!/usr/bin/env python3
"""
Codebase Condenser - A tool to condense a codebase into a single markdown file
for easy copy-pasting into LLMs for analysis.
"""

import os
import argparse
import sys
from pathlib import Path
from typing import List, Set

# Special filenames without extensions to include
SPECIAL_FILENAMES = [
    'dockerfile', 'makefile', 'jenkinsfile', 'vagrantfile',
    '.gitignore', '.dockerignore', '.gitattributes',
    '.editorconfig', '.env.example', '.env.sample',
    'license', 'readme', 'changelog', 'contributing',
]

# Default file extensions to include
DEFAULT_INCLUDE_EXTENSIONS = [
    # C/C++
    '.c', '.cpp', '.cc', '.cxx', '.h', '.hpp', '.hxx',
    # Python
    '.py', '.pyw',
    # JavaScript/TypeScript
    '.js', '.jsx', '.ts', '.tsx', '.mjs', '.cjs',
    # Web
    '.html', '.htm', '.css', '.scss', '.sass', '.less',
    # Java
    '.java',
    # C#
    '.cs',
    # Go
    '.go',
    # Rust
    '.rs',
    # Ruby
    '.rb',
    # PHP
    '.php',
    # Shell
    '.sh', '.bash', '.zsh', '.fish',
    # Config files
    '.json', '.yaml', '.yml', '.toml', '.ini', '.cfg', '.conf',
    # Markdown/Docs
    '.md', '.rst', '.txt',
    # Makefiles
    '.mk',
    # No extension (for files like Dockerfile, Makefile, etc.)
    '',
]

# Default directories to exclude
DEFAULT_EXCLUDE_DIRS = [
    'node_modules',
    '.git',
    '.svn',
    '.hg',
    '__pycache__',
    '.pytest_cache',
    '.mypy_cache',
    '.tox',
    'venv',
    'env',
    '.venv',
    '.env',
    'dist',
    'build',
    'target',
    '.idea',
    '.vscode',
    '.vs',
    'coverage',
    '.coverage',
    'htmlcov',
    '.gradle',
    'bin',
    'obj',
]

# Default file extensions to exclude
DEFAULT_EXCLUDE_EXTENSIONS = [
    # Compiled/Binary
    '.o', '.obj', '.a', '.so', '.dylib', '.dll', '.exe', '.out',
    '.pyc', '.pyo', '.class', '.jar', '.war',
    # Assembly/Intermediate
    '.s', '.ii', '.asm',
    # Images
    '.png', '.jpg', '.jpeg', '.gif', '.bmp', '.ico', '.svg',
    # Archives
    '.zip', '.tar', '.gz', '.bz2', '.xz', '.7z', '.rar',
    # Databases
    '.db', '.sqlite', '.sqlite3',
    # Logs
    '.log',
    # Others
    '.pdf', '.doc', '.docx',
]


def parse_arguments():
    """Parse command line arguments."""
    parser = argparse.ArgumentParser(
        description='Condense a codebase into a single markdown file for LLM analysis.',
        formatter_class=argparse.RawDescriptionHelpFormatter,
        epilog='''
Examples:
  %(prog)s --show-defaults                    # Show default configuration
  %(prog)s . --preview                        # Preview statistics and recommendations
  %(prog)s /path/to/project                   # Condense a project
  %(prog)s . -o output.md                     # Custom output filename
  %(prog)s ~/myproject --include-ext .proto   # Add custom file types
  %(prog)s . --exclude-dir tests --exclude-dir docs  # Exclude directories
  %(prog)s . --include-dir src --max-size 1000000    # Focus on specific dir
Windows-specific PowerShell commands:
    condensecode <dir> [options]  - Main command
    condense <dir> [options]      - Short alias
    cpreview <dir>                - Quick preview
    cdefaults                     - Show defaults

    Quick start:
    condensecode --help           - Show help
    condensecode . --preview      - Preview current directory
    condensecode . -o output.md   - Generate output

    Examples:
    cd C:\\MyProject
    condensecode . --preview      - Analyze project
    condensecode . -o code.md     - Generate code.md in current dir
    condense C:\\OtherProject     - Analyze other project

    Note: The output file is always created in your current working directory
    unless you specify an absolute path with -o
        '''
    )
    
    parser.add_argument(
        'directory',
        type=str,
        nargs='?',
        help='Path to the codebase directory to condense'
    )
    
    parser.add_argument(
        '-o', '--output',
        type=str,
        default='CODEBASE.md',
        help='Output file name (default: CODEBASE.md)'
    )
    
    parser.add_argument(
        '--include-ext',
        action='append',
        default=[],
        help='Additional file extensions to include (can be used multiple times)'
    )
    
    parser.add_argument(
        '--exclude-ext',
        action='append',
        default=[],
        help='File extensions to exclude (can be used multiple times)'
    )
    
    parser.add_argument(
        '--include-dir',
        action='append',
        default=[],
        help='Specific directories to include (if specified, only these will be included)'
    )
    
    parser.add_argument(
        '--exclude-dir',
        action='append',
        default=[],
        help='Directories to exclude (can be used multiple times)'
    )
    
    parser.add_argument(
        '--no-defaults',
        action='store_true',
        help='Do not use default include/exclude lists (start from scratch)'
    )
    
    parser.add_argument(
        '--max-size',
        type=int,
        default=10 * 1024 * 1024,  # 10 MB
        help='Maximum file size in bytes to include (default: 10MB)'
    )
    
    parser.add_argument(
        '--max-total-size',
        type=int,
        default=100 * 1024 * 1024,  # 100 MB
        help='Maximum total size of output in bytes (default: 100MB)'
    )
    
    parser.add_argument(
        '--show-defaults',
        action='store_true',
        help='Show default include/exclude lists and exit'
    )
    
    parser.add_argument(
        '--preview',
        action='store_true',
        help='Preview the codebase and show statistics/recommendations without generating output'
    )
    
    parser.add_argument(
        '--verbose',
        '-v',
        action='store_true',
        help='Verbose output'
    )
    
    return parser.parse_args()


def show_defaults():
    """Display default configuration."""
    print("Default Include Extensions:")
    for ext in sorted(DEFAULT_INCLUDE_EXTENSIONS):
        print(f"  {ext if ext else '(no extension)'}")
    
    print("\nSpecial Filenames (no extension) Always Included:")
    for filename in sorted(SPECIAL_FILENAMES):
        print(f"  {filename}")
    
    print("\nDefault Exclude Extensions:")
    for ext in sorted(DEFAULT_EXCLUDE_EXTENSIONS):
        print(f"  {ext}")
    
    print("\nDefault Exclude Directories:")
    for dir_name in sorted(DEFAULT_EXCLUDE_DIRS):
        print(f"  {dir_name}")


def preview_codebase(root_dir: Path, include_exts: Set[str], exclude_exts: Set[str],
                     exclude_dirs: Set[str], include_dirs: List[str], max_size: int) -> None:
    """Preview codebase and provide statistics and recommendations."""
    print(f"\n{'='*60}")
    print(f"CODEBASE PREVIEW: {root_dir.absolute()}")
    print(f"{'='*60}\n")
    
    # Collect all files (not filtered yet)
    all_files = []
    all_dirs = set()
    ext_stats = {}
    dir_stats = {}
    size_by_ext = {}
    
    for dirpath, dirnames, filenames in os.walk(root_dir):
        current_dir = Path(dirpath)
        rel_dir = current_dir.relative_to(root_dir) if current_dir != root_dir else Path('.')
        
        # Track all directories
        for dirname in dirnames:
            all_dirs.add((current_dir / dirname).relative_to(root_dir))
        
        for filename in filenames:
            file_path = current_dir / filename
            all_files.append(file_path)
            
            # Get extension
            ext = file_path.suffix.lower()
            if not ext and file_path.name.lower() in SPECIAL_FILENAMES:
                ext = '(no extension)'
            elif not ext:
                ext = '(no extension - other)'
            
            # Count extensions
            ext_stats[ext] = ext_stats.get(ext, 0) + 1
            
            # Track sizes by extension
            try:
                size = file_path.stat().st_size
                size_by_ext[ext] = size_by_ext.get(ext, 0) + size
            except:
                pass
            
            # Count by directory
            dir_key = str(rel_dir)
            dir_stats[dir_key] = dir_stats.get(dir_key, 0) + 1
    
    # Now filter based on settings
    filtered_files = []
    filtered_size = 0
    skipped_excluded_ext = 0
    skipped_not_included = 0
    skipped_too_large = 0
    skipped_excluded_dir = 0
    
    for file_path in all_files:
        ext = file_path.suffix.lower()
        if not ext and file_path.name.lower() in SPECIAL_FILENAMES:
            ext = ''
        
        # Check directory exclusion
        is_excluded_dir = False
        for dirpath_part in file_path.relative_to(root_dir).parts[:-1]:
            if dirpath_part in exclude_dirs:
                is_excluded_dir = True
                skipped_excluded_dir += 1
                break
        
        if is_excluded_dir:
            continue
        
        # Check extension excluded
        if ext in exclude_exts:
            skipped_excluded_ext += 1
            continue
        
        # Check extension included
        if ext not in include_exts:
            skipped_not_included += 1
            continue
        
        # Check size
        try:
            size = file_path.stat().st_size
            if size > max_size:
                skipped_too_large += 1
                continue
            filtered_size += size
            filtered_files.append(file_path)
        except:
            continue
    
    # Display statistics
    print(f"[OVERALL STATISTICS]")
    print(f"{'-'*60}")
    print(f"Total files found:        {len(all_files)}")
    print(f"Total directories:        {len(all_dirs)}")
    print(f"Files after filtering:    {len(filtered_files)}")
    print(f"Total size (filtered):    {format_file_size(filtered_size)}")
    
    print(f"\n[FILE TYPES DISTRIBUTION]")
    print(f"{'-'*60}")
    print(f"{'Extension':<20} {'Count':>10} {'Total Size':>15} {'Included?':>10}")
    print(f"{'-'*60}")
    
    # Sort by count
    for ext, count in sorted(ext_stats.items(), key=lambda x: x[1], reverse=True)[:20]:
        size = size_by_ext.get(ext, 0)
        is_included = "[YES]" if ext in include_exts or (ext == '(no extension)' and '' in include_exts) else "[NO]"
        is_excluded = "[EXCLUDED]" if ext in exclude_exts else ""
        status = is_excluded if is_excluded else is_included
        print(f"{ext:<20} {count:>10} {format_file_size(size):>15} {status:>10}")
    
    if len(ext_stats) > 20:
        print(f"... and {len(ext_stats) - 20} more extension types")
    
    print(f"\n[TOP DIRECTORIES BY FILE COUNT]")
    print(f"{'-'*60}")
    print(f"{'Directory':<40} {'Files':>10} {'Excluded?':>10}")
    print(f"{'-'*60}")
    
    for dir_name, count in sorted(dir_stats.items(), key=lambda x: x[1], reverse=True)[:15]:
        is_excluded = "[YES]" if any(part in exclude_dirs for part in Path(dir_name).parts) else "[NO]"
        display_name = dir_name if dir_name != '.' else '(root)'
        if len(display_name) > 40:
            display_name = '...' + display_name[-37:]
        print(f"{display_name:<40} {count:>10} {is_excluded:>10}")
    
    # Filtering summary
    print(f"\n[FILTERING SUMMARY]")
    print(f"{'-'*60}")
    print(f"Files to be included:     {len(filtered_files)}")
    print(f"Skipped (excluded ext):   {skipped_excluded_ext}")
    print(f"Skipped (not in include): {skipped_not_included}")
    print(f"Skipped (too large):      {skipped_too_large}")
    print(f"Skipped (excluded dir):   {skipped_excluded_dir}")
    
    # Recommendations
    print(f"\n[RECOMMENDATIONS]")
    print(f"{'-'*60}")
    
    # Check for common exclusions that might be missing
    common_excludes = {
        'node_modules': 'JavaScript/Node.js dependencies',
        '__pycache__': 'Python cache',
        '.git': 'Git repository',
        'venv': 'Python virtual environment',
        'env': 'Python virtual environment',
        'dist': 'Distribution/build output',
        'build': 'Build artifacts',
        'target': 'Build artifacts (Java/Rust)',
        '.idea': 'IDE files',
        '.vscode': 'IDE files',
    }
    
    found_common_excludes = []
    for dir_name in all_dirs:
        for exclude, reason in common_excludes.items():
            if exclude in str(dir_name) and exclude not in exclude_dirs:
                found_common_excludes.append(f"  * Consider excluding '{exclude}' ({reason})")
                break
    
    if found_common_excludes:
        print("\n>> Directories you might want to exclude:")
        for rec in set(found_common_excludes[:10]):
            print(rec)
    
    # Check for extensions with many files not included
    large_excluded = []
    for ext, count in ext_stats.items():
        if count > 10 and ext not in include_exts and ext not in exclude_exts:
            large_excluded.append((ext, count))
    
    if large_excluded:
        print(f"\n>> File extensions with many files NOT currently included:")
        for ext, count in sorted(large_excluded, key=lambda x: x[1], reverse=True)[:5]:
            print(f"  * {ext}: {count} files - Add with: --include-ext {ext}")
    
    # Size recommendations
    if filtered_size > 50 * 1024 * 1024:  # 50MB
        print(f"\n>> WARNING - Large output size:")
        print(f"  * Output will be {format_file_size(filtered_size)}")
        print(f"  * Consider using --max-total-size to limit output")
        print(f"  * Or exclude more directories/extensions")
    
    # Suggest focusing on specific directories
    if len(dir_stats) > 20:
        main_dirs = [d for d, _ in sorted(dir_stats.items(), key=lambda x: x[1], reverse=True)[:5] if d != '.']
        if main_dirs:
            print(f"\n>> Consider focusing on main directories:")
            for d in main_dirs:
                print(f"  * --include-dir {d}")
    
    print(f"\n{'='*60}")
    print(f"TIP: Run without --preview to generate CODEBASE.md")
    print(f"{'='*60}\n")


def normalize_extension(ext: str) -> str:
    """Normalize file extension by ensuring it starts with a dot."""
    if not ext:
        return ''
    return ext if ext.startswith('.') else f'.{ext}'


def should_exclude_directory(dir_path: Path, exclude_dirs: Set[str], include_dirs: List[str]) -> bool:
    """Check if a directory should be excluded."""
    dir_name = dir_path.name
    
    # If include_dirs is specified, only include those
    if include_dirs:
        # Check if this directory is under any of the include_dirs
        try:
            for inc_dir in include_dirs:
                if dir_path.is_relative_to(Path(inc_dir)) or dir_name == inc_dir:
                    return False
        except (ValueError, AttributeError):
            # Fallback for older Python versions
            for inc_dir in include_dirs:
                if str(dir_path).startswith(str(inc_dir)) or dir_name == inc_dir:
                    return False
        return True
    
    # Check if directory name is in exclude list
    return dir_name in exclude_dirs


def should_include_file(file_path: Path, include_exts: Set[str], exclude_exts: Set[str], 
                        max_size: int, verbose: bool = False) -> bool:
    """Check if a file should be included."""
    # Get file extension
    ext = file_path.suffix.lower()
    
    # Handle files with no extension
    if not ext:
        # Check for specific filenames (like Dockerfile, Makefile, .gitignore)
        if file_path.name.lower() in SPECIAL_FILENAMES:
            ext = ''
        else:
            return False
    
    # Check if extension is excluded
    if ext in exclude_exts:
        if verbose:
            print(f"  Excluding {file_path} (excluded extension)")
        return False
    
    # Check if extension is included
    if ext not in include_exts:
        if verbose:
            print(f"  Skipping {file_path} (not in include list)")
        return False
    
    # Check file size
    try:
        size = file_path.stat().st_size
        if size > max_size:
            if verbose:
                print(f"  Skipping {file_path} (too large: {size} bytes)")
            return False
    except OSError as e:
        if verbose:
            print(f"  Skipping {file_path} (error accessing: {e})")
        return False
    
    return True


def is_binary_file(file_path: Path) -> bool:
    """Check if a file is binary by reading a sample."""
    try:
        with open(file_path, 'rb') as f:
            chunk = f.read(8192)
            # Check for null bytes which indicate binary
            return b'\x00' in chunk
    except Exception:
        return True


def collect_files(root_dir: Path, include_exts: Set[str], exclude_exts: Set[str],
                  exclude_dirs: Set[str], include_dirs: List[str], max_size: int,
                  verbose: bool = False) -> List[Path]:
    """Collect all files matching the criteria."""
    files = []
    
    if verbose:
        print(f"\nScanning directory: {root_dir}")
    
    for dirpath, dirnames, filenames in os.walk(root_dir):
        current_dir = Path(dirpath)
        
        # Filter out excluded directories (modify in place to affect os.walk)
        dirnames[:] = [d for d in dirnames if not should_exclude_directory(
            current_dir / d, exclude_dirs, include_dirs
        )]
        
        if verbose and dirnames:
            print(f"\nProcessing directory: {current_dir}")
        
        for filename in filenames:
            file_path = current_dir / filename
            
            if should_include_file(file_path, include_exts, exclude_exts, max_size, verbose):
                files.append(file_path)
                if verbose:
                    print(f"  [+] Including {file_path}")
    
    return sorted(files)


def format_file_size(size: int) -> str:
    """Format file size in human-readable format."""
    for unit in ['B', 'KB', 'MB', 'GB']:
        if size < 1024.0:
            return f"{size:.2f} {unit}"
        size /= 1024.0
    return f"{size:.2f} TB"


def condense_codebase(files: List[Path], output_path: Path, root_dir: Path,
                      max_total_size: int, verbose: bool = False) -> None:
    """Condense all files into a single markdown file."""
    total_size = 0
    file_count = 0
    skipped_binary = 0
    
    with open(output_path, 'w', encoding='utf-8') as outfile:
        # Write header
        outfile.write(f"# Codebase Summary\n\n")
        outfile.write(f"**Source Directory:** `{root_dir.absolute()}`\n\n")
        outfile.write(f"**Generated:** {Path(output_path).name}\n\n")
        outfile.write(f"**Total Files:** {len(files)}\n\n")
        outfile.write("---\n\n")
        outfile.write("## Table of Contents\n\n")
        
        # Write TOC
        for file_path in files:
            rel_path = file_path.relative_to(root_dir)
            # Create anchor-safe link
            anchor = str(rel_path).replace('\\', '/').replace('/', '-').replace('.', '')
            outfile.write(f"- [{rel_path}](#{anchor})\n")
        
        outfile.write("\n---\n\n")
        
        # Write file contents
        for file_path in files:
            rel_path = file_path.relative_to(root_dir)
            
            if verbose:
                print(f"Processing: {rel_path}")
            
            # Check if binary
            if is_binary_file(file_path):
                skipped_binary += 1
                if verbose:
                    print(f"  Skipping (binary file)")
                continue
            
            # Check total size limit
            file_size = file_path.stat().st_size
            if total_size + file_size > max_total_size:
                print(f"\nWarning: Reached maximum total size limit. Stopping at {file_count} files.")
                break
            
            try:
                with open(file_path, 'r', encoding='utf-8', errors='ignore') as infile:
                    content = infile.read()
                
                # Write file header
                outfile.write(f"## {rel_path}\n\n")
                outfile.write(f"**Path:** `{rel_path}`\n\n")
                
                # Detect language for syntax highlighting
                ext = file_path.suffix.lstrip('.')
                if not ext:
                    if file_path.name.lower() == 'dockerfile':
                        ext = 'dockerfile'
                    elif file_path.name.lower() == 'makefile':
                        ext = 'makefile'
                    else:
                        ext = 'text'
                
                # Write content
                outfile.write(f"```{ext}\n")
                outfile.write(content)
                if not content.endswith('\n'):
                    outfile.write('\n')
                outfile.write("```\n\n")
                outfile.write("---\n\n")
                
                total_size += file_size
                file_count += 1
                
            except Exception as e:
                print(f"Error reading {rel_path}: {e}", file=sys.stderr)
                continue
    
    print(f"\n[SUCCESS] Successfully condensed codebase!")
    print(f"  Files processed: {file_count}")
    if skipped_binary > 0:
        print(f"  Binary files skipped: {skipped_binary}")
    print(f"  Total size: {format_file_size(total_size)}")
    print(f"  Output file: {output_path.absolute()}")


def main():
    """Main entry point."""
    args = parse_arguments()
    
    # Show defaults and exit if requested
    if args.show_defaults:
        show_defaults()
        return 0
    
    # Validate directory is provided
    if not args.directory:
        print("Error: directory argument is required", file=sys.stderr)
        print("Run with --help for usage information", file=sys.stderr)
        return 1
    
    # Validate directory
    root_dir = Path(args.directory).resolve()
    if not root_dir.exists():
        print(f"Error: Directory '{args.directory}' does not exist.", file=sys.stderr)
        return 1
    
    if not root_dir.is_dir():
        print(f"Error: '{args.directory}' is not a directory.", file=sys.stderr)
        return 1
    
    # Build include extensions set
    if args.no_defaults:
        include_exts = set()
    else:
        include_exts = set(DEFAULT_INCLUDE_EXTENSIONS)
    
    # Add user-specified extensions
    for ext in args.include_ext:
        include_exts.add(normalize_extension(ext))
    
    # Build exclude extensions set
    if args.no_defaults:
        exclude_exts = set()
    else:
        exclude_exts = set(DEFAULT_EXCLUDE_EXTENSIONS)
    
    # Add user-specified exclusions
    for ext in args.exclude_ext:
        exclude_exts.add(normalize_extension(ext))
    
    # Build exclude directories set
    if args.no_defaults:
        exclude_dirs = set()
    else:
        exclude_dirs = set(DEFAULT_EXCLUDE_DIRS)
    
    # Add user-specified directory exclusions
    exclude_dirs.update(args.exclude_dir)
    
    if args.verbose:
        print(f"Include extensions: {sorted(include_exts)}")
        print(f"Exclude extensions: {sorted(exclude_exts)}")
        print(f"Exclude directories: {sorted(exclude_dirs)}")
        if args.include_dir:
            print(f"Include directories: {args.include_dir}")
    
    # Preview mode - show statistics and recommendations
    if args.preview:
        preview_codebase(
            root_dir,
            include_exts,
            exclude_exts,
            exclude_dirs,
            args.include_dir,
            args.max_size
        )
        return 0
    
    # Collect files
    files = collect_files(
        root_dir,
        include_exts,
        exclude_exts,
        exclude_dirs,
        args.include_dir,
        args.max_size,
        args.verbose
    )
    
    if not files:
        print("Warning: No files found matching the criteria.", file=sys.stderr)
        return 1
    
    print(f"\nFound {len(files)} files to process.")
    
    # Output path
    output_path = Path(args.output)
    
    # Condense codebase
    condense_codebase(files, output_path, root_dir, args.max_total_size, args.verbose)
    
    return 0


if __name__ == '__main__':
    sys.exit(main())

