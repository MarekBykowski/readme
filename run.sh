#!/bin/bash

cp -r .vim .tmux ~/
cp .tmux.conf .vimrc ~/
if [[ ! -d ~/.vim/bundle/nerdtree ]]; then
	git clone https://github.com/preservim/nerdtree.git ~/.vim/bundle/nerdtree
fi

# clangd (LSP) + bear (generates compile_commands.json)
if command -v apt >/dev/null; then
	sudo apt install -y clangd-20 bear
elif command -v dnf >/dev/null; then
	sudo dnf install -y epel-release		  # bear is in EPEL
	sudo dnf install -y clang-tools-extra bear
fi

# vim-lsp plugins (pathogen)
git clone https://github.com/prabirshrestha/vim-lsp ~/.vim/bundle/vim-lsp
git clone https://github.com/mattn/vim-lsp-settings ~/.vim/bundle/vim-lsp-settings

test -d ~/.ssh && cp config ~/.ssh

# add cs_func to .bashrc only once
if ! grep -q "^cs_func()" ~/.bashrc; then
	cat << 'EOF' >> ~/.bashrc
cs_func() {
	echo $PWD
	find "$PWD" \( -name '*.[cshS]' -o -name '*.txt' -o -name '*.lds' \
			-o -name '*.pl' -o -name '*.rts' \) > "$PWD"/cscope.files
	cd $PWD && cscope -b -R
	CSCOPE_DB=${PWD}/cscope.out; export CSCOPE_DB
	#cscope -b -q -k; SCOPE_DB=${PWD}/cscope.out; export CSCOPE_DB
}
alias cs=cs_func
EOF
fi

# Install tmux plugin manager
test -d ~/.tmux/plugins/tpm && rm -rf ~/.tmux/plugins/tpm
git clone https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm
# type this in terminal if tmux is already running
tmux source ~/.tmux.conf
echo "Now press 'prefix + I' to install all the plguins listed in ~/.tmux.conf"
