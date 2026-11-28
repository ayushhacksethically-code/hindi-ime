# Installation Guide

## Prerequisites

1. **Nim**: (Optional, only needed if compiling dictionary from source):
   ```bash
   curl https://nim-lang.org/choosenim/init.sh -sSf | sh
   ```
2. **Fcitx5 and Rime**:
   - On Debian/Ubuntu:
     ```bash
     sudo apt install fcitx5 fcitx5-rime
     ```
   - On Fedora:
     ```bash
     sudo dnf install fcitx5 fcitx5-rime
     ```
   - On Arch Linux:
     ```bash
     sudo pacman -S fcitx5 fcitx5-rime
     ```

## Automated Installation

Run the provided installation script:
```bash
./install.sh
```

## Manual Installation

1. Build the dictionary compiler:
   ```bash
   nim c -d:release src/compile_rime_hindi.nim
   ```
2. Generate the Rime dictionary:
   ```bash
   ./src/compile_rime_hindi
   ```
3. Copy schema, dictionary, and Lua extensions to Fcitx5-Rime directory:
   ```bash
   mkdir -p ~/.local/share/fcitx5/rime/lua
   cp rime/*.yaml ~/.local/share/fcitx5/rime/
   cp rime/rime.lua ~/.local/share/fcitx5/rime/
   cp -r rime/lua/* ~/.local/share/fcitx5/rime/lua/
   ```
4. Restart Fcitx5:
   ```bash
   fcitx5 -r -d
   ```
5. In Fcitx5 Configuration, add or select `hindi_ai`.
