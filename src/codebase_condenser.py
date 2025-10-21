#!/usr/bin/env python3
import os, sys, argparse, pathlib

SPECIAL = {'dockerfile','makefile','jenkinsfile','vagrantfile',
            '.gitignore','.dockerignore','.gitattributes','.editorconfig',
            'license','readme','changelog','contributing'}
DEFAULT_INC = {'.py','.ps1','.bat','.sh','.zsh','.bash','.js',
            '.ts','.json','.yaml','.yml','.toml','.ini','.cfg',
            '.conf','.md','.txt','.html','.css'}
DEFAULT_EXC = {'.o','.obj','.so','.dll','.exe','.pyc','.jar',
            '.class','.png','.jpg','.jpeg','.gif','.bmp','.ico',
            '.svg','.zip','.tar','.gz','.bz2','.7z','.rar','.db','.sqlite','.log'}
DEFAULT_SKIP_DIRS = {'node_modules','.git','__pycache__','.pytest_cache','.mypy_cache',
            '.tox','venv','env','.venv','dist','build','target','.idea','.vscode',
            'coverage','htmlcov','.gradle','bin','obj'}

def parse_args():
    p = argparse.ArgumentParser(description='Condense codebase into a single markdown file.')
    p.add_argument('directory', nargs='?', help='Directory to scan')
    p.add_argument('-o','--output', default='CODEBASE.md')
    p.add_argument('--include-ext', action='append', default=[])
    p.add_argument('--exclude-ext', action='append', default=[])
    p.add_argument('--include-dir', action='append', default=[])
    p.add_argument('--exclude-dir', action='append', default=[])
    p.add_argument('--no-defaults', action='store_true')
    p.add_argument('--max-size', type=int, default=10*1024*1024)
    p.add_argument('--max-total-size', type=int, default=100*1024*1024)
    p.add_argument('--preview', action='store_true')
    p.add_argument('--verbose','-v', action='store_true')
    p.add_argument('--show-defaults', action='store_true')
    return p.parse_args()

def norm_ext(e):
    if e is None: return ''
    e = e.strip()
    if e == '(no extension)': return ''
    return e if e.startswith('.') or e=='' else '.'+e

def is_binary(path):
    try:
        with open(path,'rb') as f:
            return b'\x00' in f.read(8192)
    except: return True

def should_take(path, root, inc, exc, max_size, include_dirs, exclude_dirs):
    rel = path.relative_to(root)
    parts = rel.parts[:-1]
    if exclude_dirs and any(p in exclude_dirs for p in parts): return False
    if include_dirs and not any(str(rel).startswith(d+os.sep) or (rel.parts and rel.parts[0]==d) for d in include_dirs): return False
    ext = path.suffix.lower()
    if not ext:
        if path.name.lower() in SPECIAL: ext=''
        else: return False
    if ext in exc: return False
    if inc and ext not in inc: return False
    try:
        if path.stat().st_size > max_size: return False
    except: return False
    return True

def main():
    a = parse_args()
    if a.show_defaults:
        print('Default include:', sorted(DEFAULT_INC)); print('Default exclude:', sorted(DEFAULT_EXC)); print('Default skip dirs:', sorted(DEFAULT_SKIP_DIRS)); return 0
    if not a.directory:
        print('Error: directory argument is required', file=sys.stderr); return 1
    root = pathlib.Path(a.directory).resolve()
    if not root.exists() or not root.is_dir():
        print('Error: invalid directory', file=sys.stderr); return 1

    inc = set() if a.no_defaults else set(DEFAULT_INC)
    exc = set() if a.no_defaults else set(DEFAULT_EXC)
    for e in a.include_ext: inc.add(norm_ext(e))
    for e in a.exclude_ext: exc.add(norm_ext(e))
    exclude_dirs = set(a.exclude_dir) | (set() if a.no_defaults else set(DEFAULT_SKIP_DIRS))

    files = []
    for dp, dn, fn in os.walk(root):
        dn[:] = [d for d in dn if d not in exclude_dirs]
        for name in fn:
            p = pathlib.Path(dp) / name
            if should_take(p, root, inc, exc, a.max_size, a.include_dir, exclude_dirs):
                files.append(p)

    if a.preview:
        print(f'Files that would be included: {len(files)}')
        for p in files[:50]:
            print('  ', p.relative_to(root))
        if len(files)>50: print('  ...')
        return 0

    if not files:
        print('No files matched.', file=sys.stderr); return 1

    out = pathlib.Path(a.output)
    total = 0; took = 0; skipped_bin = 0
    with open(out,'w',encoding='utf-8') as w:
        w.write('# Codebase Summary\n\n')
        w.write(f'**Source Directory:** `{root}`\n\n')
        w.write(f'**Generated:** {out.name}\n\n')
        w.write(f'**Total Files:** {len(files)}\n\n---\n\n')
        w.write('## Table of Contents\n\n')
        for p in files:
            rel = p.relative_to(root)
            anchor = str(rel).replace("\\","/").replace("/","-").replace(".","")
            w.write(f'- [{rel}](#{anchor})\n')
        w.write('\n---\n\n')
        for p in files:
            if is_binary(p):
                skipped_bin += 1; continue
            size = p.stat().st_size
            if total + size > a.max_total_size: break
            rel = p.relative_to(root)
            w.write(f'## {rel}\n\n**Path:** `{rel}`\n\n')
            ext = p.suffix.lstrip('.') or ('dockerfile' if p.name.lower()=='dockerfile' else 'text')
            try:
                with open(p,'r',encoding='utf-8',errors='ignore') as r:
                    content = r.read()
                w.write(f'```{ext}\n{content}')
                if not content.endswith('\n'): w.write('\n')
                w.write('```\n\n---\n\n')
                total += size; took += 1
            except Exception as e:
                print('Read error:', rel, e, file=sys.stderr)
    print('[SUCCESS] Successfully condensed codebase!')
    print('  Files processed:', took)
    if skipped_bin: print('  Binary files skipped:', skipped_bin)
    print('  Output file:', str(out.resolve()))
    return 0

if __name__ == '__main__':
    sys.exit(main())
