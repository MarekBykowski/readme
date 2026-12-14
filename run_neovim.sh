#!/bin/bash
# clangd itself comes from ./run_lsp.sh

cd "$(dirname "$0")"

WIKI='https://github.com/MarekBykowski/readme/wiki/LSP-%28clangd%29-for-Vim-and-Neovim---Copilot-chat'

# Neovim 0.11+ is needed (built-in LSP config); apt has only 0.9
nvim_ok() {
	if ! command -v nvim >/dev/null; then
		return 1
	fi

	# "NVIM v0.11.5" -> major=0, minor=11
	version=$(nvim --version | head -1 | sed 's/^NVIM v//')
	major=$(echo "$version" | cut -d. -f1)
	minor=$(echo "$version" | cut -d. -f2)

	if [[ $major -gt 0 || $minor -ge 11 ]]; then
		return 0
	fi
	return 1
}

# install the official tarball to /opt if nvim is missing or too old
if ! nvim_ok; then
	# uname -m says "aarch64", the Neovim release file is named "arm64"
	arch=$(uname -m)
	if [[ "$arch" == aarch64 ]]; then
		arch=arm64
	fi

	url="https://github.com/neovim/neovim/releases/latest/download/nvim-linux-$arch.tar.gz"
	tmp=$(mktemp -d)

	if wget -q -O "$tmp/nvim.tar.gz" "$url"; then
		sudo rm -rf "/opt/nvim-linux-$arch"
		sudo tar xzf "$tmp/nvim.tar.gz" -C /opt
		sudo ln -sf "/opt/nvim-linux-$arch/bin/nvim" /usr/local/bin/nvim
	else
		echo "Error: download failed: $url"
	fi

	rm -rf "$tmp"
fi

nvim --version | head -1

# config: clangd + Copilot + Copilot Chat; plugins via lazy.nvim on first start
mkdir -p ~/.config/nvim
if [[ -f ~/.config/nvim/init.lua ]] && ! cmp -s .config/nvim/init.lua ~/.config/nvim/init.lua; then
	cp ~/.config/nvim/init.lua ~/.config/nvim/init.lua.orig
	echo "Backed up ~/.config/nvim/init.lua to init.lua.orig"
fi
cp .config/nvim/init.lua ~/.config/nvim/init.lua

if ! command -v clangd-20 >/dev/null && ! command -v clangd >/dev/null; then
	echo "Note: clangd not found - run ./run_lsp.sh for LSP in Neovim"
fi

cat << EOT
Done. Next steps:
  - nvim (lazy.nvim installs plugins), then :checkhealth vim.lsp
  - Copilot: :Copilot auth (once), :checkhealth CopilotChat
Cheat sheet: $WIKI#6-cheat-sheet
Quick test:  $WIKI#7-quick-test
EOT
