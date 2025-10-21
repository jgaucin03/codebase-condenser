#!/usr/bin/env python3
"""
Codebase Condenser - Condense a codebase into a single markdown file.

Improved --preview:
- Language/extension breakdown by count, size, and estimated LOC
- Top directories by file count and by cumulative size
- Largest files (text only)
- Likely tests/docs/vendor folders detected heuristically
- Recommendations: include-ext / exclude-ext / include-dir / exclude-dir
- Early warnings if output likely exceeds --max-total-size
"""

import os
import sys
import argparse
from pathlib import Path
from typing import List, Set, Dict, Tuple

# Special filenames without extensions to include
SPECIAL_FILENAMES = {
    'dockerfile', 'makefile', 'jenkinsfile', 'vagrantfile',
    '.gitignore', '.dockerignore', '.gitattributes',
    '.editorconfig', '.env.example', '.env.sample',
    'license', 'readme', 'changelog', 'contributing',
}

# Include / Exclude defaults
DEFAULT_INCLUDE_EXTENSIONS = {
    # Common scripting / configs / docs
    '.py','.pyw','.ps1','.bat','.cmd','.sh','.bash','.zsh','.fish',
    '.js','.jsx','.ts','.tsx','.mjs','.cjs',
    '.json','.yaml','.yml','.toml','.ini','.cfg','.conf',
    '.md','.rst','.txt',
    '.html','.htm','.css','.scss','.sass','.less',
    # Others
    '.java','.cs','.go','.rs','.rb','.php','.c','.cpp','.cc','.cxx','.h','.hpp','.hxx',
    '.mk', ''  # '' means special filenames from SPECIAL_FILENAMES
}

DEFAULT_EXCLUDE_EXTENSIONS = {
    '.o','.obj','.a','.so','.dylib','.dll','.exe','.out',
    '.pyc','.pyo','.class','.jar','.war',
    '.s','.ii','.asm',
    '.png','.jpg','.jpeg','.gif','.bmp','.ico','.svg',
    '.zip','.tar','.gz','.bz2','.xz','.7z','.rar',
    '.db','.sqlite','.sqlite3',
    '.log','.pdf','.doc','.docx'
}

DEFAULT_EXCLUDE_DIRS = {
    'node_modules','.git','.svn','.hg','__pycache__','.pytest_cache','.mypy_cache',
    '.tox','venv','env','.venv','.env','dist','build','target','.idea','.vscode','.vs',
    'coverage','.coverage','htmlcov','.gradle','bin','obj'
}

# Rough mapping ext -> language label for preview
LANG_BY_EXT = {
    '.py':'Python','.js':'JavaScript','.jsx':'JavaScript','.ts':'TypeScript','.tsx':'TypeScript',
    '.java':'Java','.cs':'C#','.go':'Go','.rs':'Rust','.rb':'Ruby','.php':'PHP',
    '.c':'C','.h':'C/C++ header','.hpp':'C++ header','.hh':'C++ header','.hxx':'C++ header',
    '.cc':'C++','.cxx':'C++','.cpp':'C++',
    '.sh':'Shell','.bash':'Shell','.zsh':'Shell','.fish':'Shell',
    '.ps1':'PowerShell','.cmd':'Batch','.bat':'Batch',
    '.json':'JSON','.yaml':'YAML','.yml':'YAML','.toml':'TOML','.ini':'INI','.cfg':'Config','.conf':'Config',
    '.html':'HTML','.htm':'HTML','.css':'CSS','.scss':'SCSS','.sass':'SASS','.less':'LESS',
    '.md':'Markdown','.rst':'reST','.txt':'Text',
    '.mk':'Makefile','':'Special'
}

def parse_arguments():
    p = argparse.ArgumentParser(
        description='Condense a codebase into a single markdown file for LLM analysis.',
        formatter_class=argparse.RawDescriptionHelpFormatter,
        epilog='''
Examples:
  %(prog)s --show-defaults
  %(prog)s . --preview
  %(prog)s . -o CODEBASE.md
  %(prog)s . --include-ext .proto
  %(prog)s . --exclude-dir tests --exclude-dir docs
  %(prog)s . --include-dir src
'''
    )
    p.add_argument('directory', type=str, nargs='?', help='Path to the codebase directory to condense')
    p.add_argument('-o','--output', type=str, default='CODEBASE.md', help='Output file name (default: CODEBASE.md)')
    p.add_argument('--include-ext', action='append', default=[], help='Additional file extensions to include')
    p.add_argument('--exclude-ext', action='append', default=[], help='File extensions to exclude')
    p.add_argument('--include-dir', action='append', default=[], help='Specific directories to include')
    p.add_argument('--exclude-dir', action='append', default=[], help='Directories to exclude')
    p.add_argument('--no-defaults', action='store_true', help='Start from empty include/exclude sets')
    p.add_argument('--max-size', type=int, default=10*1024*1024, help='Max per-file size (bytes)')
    p.add_argument('--max-total-size', type=int, default=100*1024*1024, help='Max total emitted size (bytes)')
    p.add_argument('--preview', action='store_true', help='Analyze and recommend settings without generating output')
    p.add_argument('--verbose','-v', action='store_true', help='Verbose output')
    p.add_argument('--show-defaults', action='store_true', help='Show default include/exclude lists and exit')
    p.add_argument('--top', type=int, default=15, help='How many items to show in top lists for preview')
    return p.parse_args()

def show_defaults():
    print("Default Include Extensions:")
    for ext in sorted(DEFAULT_INCLUDE_EXTENSIONS):
        print(f"  {ext if ext else '(no extension)'}")
    print("\nSpecial Filenames:")
    for name in sorted(SPECIAL_FILENAMES):
        print(f"  {name}")
    print("\nDefault Exclude Extensions:")
    for ext in sorted(DEFAULT_EXCLUDE_EXTENSIONS):
        print(f"  {ext}")
    print("\nDefault Exclude Directories:")
    for d in sorted(DEFAULT_EXCLUDE_DIRS):
        print(f"  {d}")

def normalize_extension(ext: str) -> str:
    if not ext:
        return ''
    if ext.strip() == '(no extension)':
        return ''
    return ext if ext.startswith('.') else f'.{ext}'

def is_binary_file(path: Path) -> bool:
    try:
        with open(path, 'rb') as f:
            chunk = f.read(8192)
            return b'\x00' in chunk
    except Exception:
        return True

def human_size(n: int) -> str:
    units = ['B','KB','MB','GB','TB']
    i = 0
    x = float(n)
    while x >= 1024 and i < len(units)-1:
        x /= 1024.0
        i += 1
    return f"{x:.2f} {units[i]}"

def safe_read_text(path: Path) -> str:
    with open(path, 'r', encoding='utf-8', errors='ignore') as f:
        return f.read()

def should_skip_dir(path: Path, exclude_dirs: Set[str], include_dirs: List[str]) -> bool:
    name = path.name
    if include_dirs:
        # keep only if within any include_dir
        for inc in include_dirs:
            inc = str(inc)
            if str(path).startswith(inc) or name == inc:
                return False
        return True
    return name in exclude_dirs

def collect_candidates(root: Path, include_exts: Set[str], exclude_exts: Set[str],
                       exclude_dirs: Set[str], include_dirs: List[str], max_size: int,
                       verbose: bool=False) -> List[Path]:
    files: List[Path] = []
    for dp, dn, fn in os.walk(root):
        cur = Path(dp)
        # prune directories
        dn[:] = [d for d in dn if not should_skip_dir(cur / d, exclude_dirs, include_dirs)]
        for name in fn:
            p = cur / name
            ext = p.suffix.lower()
            if not ext:
                if p.name.lower() in SPECIAL_FILENAMES:
                    ext = ''
                else:
                    continue
            if exclude_exts and ext in exclude_exts:
                continue
            if include_exts and ext not in include_exts:
                continue
            try:
                if p.stat().st_size > max_size:
                    if verbose:
                        print(f"Skipping too-large: {p}")
                    continue
            except OSError:
                continue
            files.append(p)
    return files

def est_loc_for_text(path: Path) -> int:
    # quick and cheap: count newlines
    try:
        if is_binary_file(path):
            return 0
        with open(path, 'r', encoding='utf-8', errors='ignore') as f:
            return sum(1 for _ in f)
    except Exception:
        return 0

def preview(root: Path, include_exts: Set[str], exclude_exts: Set[str],
            exclude_dirs: Set[str], include_dirs: List[str], max_size: int, top_n: int) -> None:
    print("="*70)
    print(f"CODEBASE PREVIEW: {root}")
    print("="*70)

    all_count = 0
    all_dirs: Set[Path] = set()
    ext_counts: Dict[str,int] = {}
    ext_bytes: Dict[str,int] = {}
    ext_locs: Dict[str,int] = {}
    dir_counts: Dict[str,int] = {}
    dir_bytes: Dict[str,int] = {}
    largest_text_files: List[Tuple[int,Path]] = []

    # First pass: gather raw stats, do not filter yet
    for dp, dn, fn in os.walk(root):
        cur = Path(dp)
        for d in dn:
            all_dirs.add((cur / d).relative_to(root))
        for name in fn:
            all_count += 1
            p = cur / name
            ext = p.suffix.lower()
            if not ext:
                ext = '' if p.name.lower() in SPECIAL_FILENAMES else '(other-no-ext)'
            try:
                sz = p.stat().st_size
            except OSError:
                sz = 0
            ext_counts[ext] = ext_counts.get(ext,0) + 1
            ext_bytes[ext] = ext_bytes.get(ext,0) + sz
            rel_dir = str(p.parent.relative_to(root)) or '.'
            dir_counts[rel_dir] = dir_counts.get(rel_dir,0) + 1
            dir_bytes[rel_dir] = dir_bytes.get(rel_dir,0) + sz

    # Filter to candidates we would actually include
    candidates = collect_candidates(root, include_exts, exclude_exts, exclude_dirs, include_dirs, max_size)
    cand_total_bytes = 0
    for p in candidates:
        try:
            sz = p.stat().st_size
        except OSError:
            sz = 0
        cand_total_bytes += sz
        if not is_binary_file(p):
            largest_text_files.append((sz, p))
    largest_text_files.sort(reverse=True)
    # Estimate LOC per extension for candidates
    for p in candidates[:2000]:  # cap LOC scanning for speed
        loc = est_loc_for_text(p)
        ext = p.suffix.lower()
        if not ext and p.name.lower() in SPECIAL_FILENAMES:
            ext = ''
        ext_locs[ext] = ext_locs.get(ext,0) + loc

    # Headline stats
    print("\n[OVERALL]")
    print(f"Total files found:            {all_count}")
    print(f"Directories found:            {len(all_dirs)}")
    print(f"Files matching current rules: {len(candidates)}")
    print(f"Total candidate size:         {human_size(cand_total_bytes)}")

    # Language/extension breakdown
    print("\n[LANGUAGE / EXTENSION BREAKDOWN] (top by size)")
    print(f"{'Ext':<8} {'Lang':<14} {'Count':>7} {'Size':>12} {'~LOC':>10} {'Included?':>10}")
    items = sorted(ext_bytes.items(), key=lambda kv: kv[1], reverse=True)
    shown = 0
    for ext, b in items:
        if shown >= top_n: break
        inc = (ext in include_exts)
        # handle label for special no-extension
        label = '(noext)' if ext == '' else ext
        lang = LANG_BY_EXT.get(ext, 'Other')
        loc = ext_locs.get(ext, 0)
        status = 'YES' if inc else 'NO'
        print(f"{label:<8} {lang:<14} {ext_counts.get(ext,0):>7} {human_size(b):>12} {loc:>10} {status:>10}")
        shown += 1
    more = max(0, len(items) - shown)
    if more:
        print(f"... plus {more} more extensions")

    # Top directories by count and by size
    print("\n[TOP DIRECTORIES BY FILE COUNT]")
    print(f"{'Directory':<48} {'Files':>8} {'Excluded?':>10}")
    for d, c in sorted(dir_counts.items(), key=lambda kv: kv[1], reverse=True)[:top_n]:
        excluded = 'YES' if any(part in exclude_dirs for part in Path(d).parts) else 'NO'
        disp = d if len(d) <= 48 else '...' + d[-45:]
        print(f"{disp:<48} {c:>8} {excluded:>10}")

    print("\n[TOP DIRECTORIES BY SIZE]")
    print(f"{'Directory':<48} {'Size':>12} {'Excluded?':>10}")
    for d, b in sorted(dir_bytes.items(), key=lambda kv: kv[1], reverse=True)[:top_n]:
        excluded = 'YES' if any(part in exclude_dirs for part in Path(d).parts) else 'NO'
        disp = d if len(d) <= 48 else '...' + d[-45:]
        print(f"{disp:<48} {human_size(b):>12} {excluded:>10}")

    # Largest text files likely to dominate output
    print("\n[LARGEST TEXT FILES] (candidates)")
    print(f"{'Size':>12}  Path")
    for sz, path in largest_text_files[:top_n]:
        rel = path.relative_to(root)
        print(f"{human_size(sz):>12}  {rel}")

    # Heuristics for likely tests/docs/vendor
    suspect_dirs = set()
    for d in dir_counts.keys():
        dn = d.lower()
        if any(seg in {'test','tests','__tests__','spec','specs'} for seg in Path(d).parts):
            suspect_dirs.add(d)
        if any(seg in {'docs','documentation'} for seg in Path(d).parts):
            suspect_dirs.add(d)
        if any(seg in {'vendor','third_party','third-party','extern','external'} for seg in Path(d).parts):
            suspect_dirs.add(d)

    # Recommendations
    print("\n[RECOMMENDATIONS]")
    # Include ext with many files that are not currently included and not explicitly excluded
    ext_recs = []
    for ext, cnt in sorted(ext_counts.items(), key=lambda kv: kv[1], reverse=True):
        if ext in {'(other-no-ext)'}: continue
        if (ext not in include_exts) and (ext not in exclude_exts) and cnt >= 10:
            ext_recs.append((ext, cnt))
    if ext_recs:
        print("Consider including these extensions:")
        for ext, cnt in ext_recs[:5]:
            shown = '(no extension)' if ext == '' else ext
            print(f"  --include-ext {shown}   # {cnt} files")

    # Exclude very large or vendor/test/docs directories if they are not already excluded
    if suspect_dirs:
        print("Consider excluding likely non-essential directories:")
        for d in sorted(suspect_dirs)[:10]:
            if d.split('/')[0] not in exclude_dirs:
                print(f"  --exclude-dir {d.split('/')[0]}")

    # Warn if size seems risky
    if cand_total_bytes > 0.5 * (100*1024*1024):
        print("Warning: candidate size is large. You may wish to:")
        print("  - Use --max-total-size to cap output")
        print("  - Exclude big directories or file types shown above")
    print("\nTip: use --include-dir to focus on primary folders (e.g., src, app, pkg).")
    print("="*70)
    print("Run without --preview to generate CODEBASE.md")
    print("="*70)

def condense(files: List[Path], output_path: Path, root_dir: Path,
             max_total_size: int, verbose: bool=False) -> None:
    total = 0
    taken = 0
    skipped_bin = 0
    with open(output_path, 'w', encoding='utf-8') as out:
        out.write("# Codebase Summary\n\n")
        out.write(f"**Source Directory:** `{root_dir}`\n\n")
        out.write(f"**Generated:** {output_path.name}\n\n")
        out.write(f"**Total Files:** {len(files)}\n\n")
        out.write("---\n\n")
        out.write("## Table of Contents\n\n")
        for p in files:
            rel = p.relative_to(root_dir)
            anchor = str(rel).replace("\\", "/").replace("/", "-").replace(".", "")
            out.write(f"- [{rel}](#{anchor})\n")
        out.write("\n---\n\n")
        for p in files:
            rel = p.relative_to(root_dir)
            if is_binary_file(p):
                skipped_bin += 1
                if verbose: print(f"Skipping binary: {rel}")
                continue
            size = p.stat().st_size
            if total + size > max_total_size:
                print(f"\nWarning: Reached maximum total size. Stopping at {taken} files.")
                break
            try:
                content = safe_read_text(p)
            except Exception as e:
                print(f"Error reading {rel}: {e}", file=sys.stderr)
                continue
            out.write(f"## {rel}\n\n**Path:** `{rel}`\n\n")
            ext = p.suffix.lstrip('.') or ('dockerfile' if p.name.lower()=='dockerfile' else 'text')
            out.write(f"```{ext}\n{content}")
            if not content.endswith('\n'):
                out.write('\n')
            out.write("```\n\n---\n\n")
            total += size
            taken += 1
    print("\n[SUCCESS] Successfully condensed codebase!")
    print(f"  Files processed: {taken}")
    if skipped_bin:
        print(f"  Binary files skipped: {skipped_bin}")
    print(f"  Total size: {human_size(total)}")
    print(f"  Output file: {output_path.resolve()}")

def main():
    args = parse_arguments()
    if args.show_defaults:
        show_defaults()
        return 0
    if not args.directory:
        print("Error: directory argument is required", file=sys.stderr)
        return 1
    root = Path(args.directory).resolve()
    if not root.exists() or not root.is_dir():
        print("Error: invalid directory", file=sys.stderr)
        return 1

    include_exts: Set[str] = set() if args.no_defaults else set(DEFAULT_INCLUDE_EXTENSIONS)
    for ext in args.include_ext:
        include_exts.add(normalize_extension(ext))
    exclude_exts: Set[str] = set() if args.no_defaults else set(DEFAULT_EXCLUDE_EXTENSIONS)
    for ext in args.exclude_ext:
        exclude_exts.add(normalize_extension(ext))
    exclude_dirs: Set[str] = set(args.exclude_dir) | (set() if args.no_defaults else set(DEFAULT_EXCLUDE_DIRS))

    if args.preview:
        preview(root, include_exts, exclude_exts, exclude_dirs, args.include_dir, args.max_size, args.top)
        return 0

    files = collect_candidates(root, include_exts, exclude_exts, exclude_dirs, args.include_dir, args.max_size, args.verbose)
    if not files:
        print("Warning: No files found matching the criteria.", file=sys.stderr)
        return 1

    print(f"\nFound {len(files)} files to process.")
    output_path = Path(args.output)
    condense(files, output_path, root, args.max_total_size, args.verbose)
    return 0

if __name__ == '__main__':
    sys.exit(main())
