#!/usr/bin/env python3
import os, platform, subprocess, shlex, pathlib, sys
ROOT = pathlib.Path(__file__).resolve().parent
SETUP = ROOT / 'setup'
def run(cmd):
    print('->', cmd); return subprocess.call(cmd if os.name=='nt' else shlex.split(cmd), shell=(os.name=='nt'))
def main():
    s = platform.system().lower()
    if s.startswith('win'):
        ps = SETUP / 'windows' / 'setup-powershell.ps1'
        return run(f'powershell -NoProfile -ExecutionPolicy Bypass -File "{ps}"')
    if s == 'linux':
        sh = SETUP / 'linux' / 'condensecode.sh'
        return run(f'/bin/bash "{sh}"')
    if s == 'darwin':
        sh = SETUP / 'macos' / 'condensecode.sh'
        return run(f'/bin/zsh "{sh}"')
    print('Unsupported OS'); return 1
if __name__ == '__main__':
    sys.exit(main())
