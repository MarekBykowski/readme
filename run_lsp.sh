#!/bin/bash

# clone or update a git repo
clone() {
	if [[ -d "$2/.git" ]]; then
		git -C "$2" pull -q
	else
		git clone -q "$1" "$2"
	fi
}

# clangd (LSP server) + bear (generates compile_commands.json)
if command -v apt >/dev/null; then
	sudo apt-get update
	# clangd-20 only exists on newer Ubuntu; fall back to the distro's clangd
	if apt-cache show clangd-20 >/dev/null 2>&1; then c=clangd-20; else c=clangd; fi
	sudo apt install -y "$c" bear
elif command -v dnf >/dev/null; then
	sudo dnf install -y epel-release          # bear is in EPEL
	sudo dnf install -y clang-tools-extra bear
fi

# vim-lsp plugins (assumes pathogen run from run.sh)
clone https://github.com/prabirshrestha/vim-lsp     ~/.vim/bundle/vim-lsp
clone https://github.com/mattn/vim-lsp-settings     ~/.vim/bundle/vim-lsp-settings

cat << EOT

Done. Next steps:
  - per project:  make clean && bear -- make   (U-Boot: make, then ./scripts/gen_compile_commands.py)
  - Vim:          open a .c file, :LspStatus  -> clangd: running
Cheat sheet: https://github.com/MarekBykowski/readme/wiki/LSP-%28clangd%29-for-Vim-and-Neovim---Copilot-chat#6-cheat-sheet
Quick test:  https://github.com/MarekBykowski/readme/wiki/LSP-%28clangd%29-for-Vim-and-Neovim---Copilot-chat#7-quick-test

If error, run/re-run ./run.sh before $0
EOT
