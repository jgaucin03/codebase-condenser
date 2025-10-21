# Codebase Condenser

Key commands:

- Preview: python src/codebase_condenser.py . --preview
- Generate: python src/codebase_condenser.py . -o CODEBASE.md

Wrappers:
- Windows: setup\windows\condensecode.bat
- Linux/Mac: setup\linux\condensecode.sh / setup\macos\condensecode.sh


# Windows
```powershell
# once (from repo root or any path):
powershell -NoProfile -ExecutionPolicy Bypass -File setup\windows\condensecode.ps1
. $PROFILE

# then:
condense . -o CODEBASE.md
cpreview .
cdefaults
```
# Linux
```bash 
# once:
bash setup/linux/condensecode.sh
source ~/.bashrc

# then:
condense . -o CODEBASE.md
cpreview .
cdefaults
```
# MacOS
```bash
/bin/zsh setup/macos/condensecode.sh
source ~/.zshrc
condense . -o CODEBASE.md
cpreview .
cdefaults
```