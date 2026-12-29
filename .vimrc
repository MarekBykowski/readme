execute pathogen#infect()
syntax on
filetype plugin indent on

set title
set bg=dark
set showcmd
set hlsearch

" leader+cd -> change to current directory
nnoremap <leader>cd :cd %:p:h<CR>:pwd<CR>

"from kernel for newbies
filetype plugin indent on

syn keyword cType uint ubyte ulong uint64_t uint32_t uint16_t uint8_t boolean_t int64_t int32_t int16_t int8_t u_int64_t u_int32_t u_int16_t u_int8_t
syn keyword cOperator likely unlikely

set softtabstop=8
set noexpandtab                         " use tabs, not spaces
set tabstop=8                           " tabstops of 8
set shiftwidth=8                        " indents of 8
"set textwidth=78                        " screen in 80 columns wide, wrap at 78
set colorcolumn=80			" colored line at <val>

set autoindent smartindent              " turn on auto/smart indenting
set smarttab                            " make <tab> and <backspace> smarter
set backspace=eol,start,indent          " allow backspacing over indent, eol, & start
"end of kernel for newbies

set ignorecase
set smartcase
set foldmethod=marker

" copy to buffer
vmap <C-c> :w! ~/.vimbuffer<CR>
nmap <C-c> :.w! ~/.vimbuffer<CR>
" paste from buffer
map <C-p> :r ~/.vimbuffer<CR>

"clear trailing while spaces (disliking it)
":%s/\s\+$//e
:command! Wc %s/\s\+$//e

" fold at 8- and color above
" set textwidth=75
"autocmd BufWinEnter * call matchadd('ErrorMsg', '\%>'.&l:textwidth.'v.\+', -1)

" spell check
set spelllang=en
"setlocal spell or setlocal nospell

":set tabstop=8 softtabstop=8 shiftwidth=8 noexpandtab
"syntax match Tab /\t/
"hi Tab gui=underline guifg=blue ctermbg=blue

set nocompatible	" Use Vim defaults (much better!)
set bs=indent,eol,start		" allow backspacing over everything in insert mode
"set ai			" always set autoindenting on
"set backup		" keep a backup file
set viminfo='20,\"50	" read/write a .viminfo file, don't store more
			" than 50 lines of registers
set history=50		" keep 50 lines of command line history
set ruler		" show the cursor position all the time

" Only do this part when compiled with support for autocommands
if has("autocmd")
  augroup redhat
    " In text files, always limit the width of text to 78 characters
    "autocmd BufRead *.txt set tw=78
    " When editing a file, always jump to the last cursor position
    autocmd BufReadPost *
    \ if line("'\"") > 0 && line ("'\"") <= line("$") |
    \   exe "normal! g'\"" |
    \ endif
  augroup END
endif

""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
" CSCOPE settings for vim
""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
"
" This file contains some boilerplate settings for vim's cscope interface,
" plus some keyboard mappings that I've found useful.
"
" USAGE:
" -- vim 6:     Stick this file in your ~/.vim/plugin directory (or in a
"               'plugin' directory in some other directory that is in your
"               'runtimepath'.
"
" -- vim 5:     Stick this file somewhere and 'source cscope.vim' it from
"               your ~/.vimrc file (or cut and paste it into your .vimrc).
"
" NOTE:
" These key maps use multiple keystrokes (2 or 3 keys).  If you find that vim
" keeps timing you out before you can complete them, try changing your timeout
" settings, as explained below.
"
" Happy cscoping,
"
" Jason Duell       jduell@alumni.princeton.edu     2002/3/7
""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""


" This tests to see if vim was configured with the '--enable-cscope' option
" when it was compiled.  If it wasn't, time to recompile vim...
if has("cscope")

    """"""""""""" Standard cscope/vim boilerplate

    " use both cscope and ctag for 'ctrl-]', ':ta', and 'vim -t'
    set cscopetag

    " check cscope for definition of a symbol before checking ctags: set to 1
    " if you want the reverse search order.
    set csto=0

    " add any cscope database in current directory
    if filereadable("cscope.out")
	if empty(cscope_connection())
            cs add cscope.out
	endif
    " else add the database pointed to by environment variable
    elseif $CSCOPE_DB != ""
        cs add $CSCOPE_DB
    endif

    " show msg when any other cscope db added
    set cscopeverbose


    """"""""""""" My cscope/vim key mappings
    "
    " The following maps all invoke one of the following cscope search types:
    "
    "   's'   symbol: find all references to the token under cursor
    "   'g'   global: find global definition(s) of the token under cursor
    "   'c'   calls:  find all calls to the function name under cursor
    "   't'   text:   find all instances of the text under cursor
    "   'e'   egrep:  egrep search for the word under cursor
    "   'f'   file:   open the filename under cursor
    "   'i'   includes: find files that include the filename under cursor
    "   'd'   called: find functions that function under cursor calls
    "
    " Below are three sets of the maps: one set that just jumps to your
    " search result, one that splits the existing vim window horizontally and
    " diplays your search result in the new window, and one that does the same
    " thing, but does a vertical split instead (vim 6 only).
    "
    " I've used CTRL-\ and CTRL-@ as the starting keys for these maps, as it's
    " unlikely that you need their default mappings (CTRL-\'s default use is
    " as part of CTRL-\ CTRL-N typemap, which basically just does the same
    " thing as hitting 'escape': CTRL-@ doesn't seem to have any default use).
    " If you don't like using 'CTRL-@' or CTRL-\, , you can change some or all
    " of these maps to use other keys.  One likely candidate is 'CTRL-_'
    " (which also maps to CTRL-/, which is easier to type).  By default it is
    " used to switch between Hebrew and English keyboard mode.
    "
    " All of the maps involving the <cfile> macro use '^<cfile>$': this is so
    " that searches over '#include <time.h>" return only references to
    " 'time.h', and not 'sys/time.h', etc. (by default cscope will return all
    " files that contain 'time.h' as part of their name).


    " To do the first type of search, hit 'CTRL-\', followed by one of the
    " cscope search types above (s,g,c,t,e,f,i,d).  The result of your cscope
    " search will be displayed in the current window.  You can use CTRL-T to
    " go back to where you were before the search.
    "

    nmap <C-\>s :cs find s <C-R>=expand("<cword>")<CR><CR>
    nmap <C-\>g :cs find g <C-R>=expand("<cword>")<CR><CR>
    nmap <C-\>c :cs find c <C-R>=expand("<cword>")<CR><CR>
    nmap <C-\>t :cs find t <C-R>=expand("<cword>")<CR><CR>
    nmap <C-\>e :cs find e <C-R>=expand("<cword>")<CR><CR>
    nmap <C-\>f :cs find f <C-R>=expand("<cfile>")<CR><CR>
    nmap <C-\>i :cs find i ^<C-R>=expand("<cfile>")<CR>$<CR>
    nmap <C-\>d :cs find d <C-R>=expand("<cword>")<CR><CR>


    " Using 'CTRL-spacebar' (intepreted as CTRL-@ by vim) then a search type
    " makes the vim window split horizontally, with search result displayed in
    " the new window.
    "
    " (Note: earlier versions of vim may not have the :scs command, but it
    " can be simulated roughly via:
    "    nmap <C-@>s <C-W><C-S> :cs find s <C-R>=expand("<cword>")<CR><CR>

    nmap <C-@>s :scs find s <C-R>=expand("<cword>")<CR><CR>
    nmap <C-@>g :scs find g <C-R>=expand("<cword>")<CR><CR>
    nmap <C-@>c :scs find c <C-R>=expand("<cword>")<CR><CR>
    nmap <C-@>t :scs find t <C-R>=expand("<cword>")<CR><CR>
    nmap <C-@>e :scs find e <C-R>=expand("<cword>")<CR><CR>
    nmap <C-@>f :scs find f <C-R>=expand("<cfile>")<CR><CR>
    nmap <C-@>i :scs find i ^<C-R>=expand("<cfile>")<CR>$<CR>
    nmap <C-@>d :scs find d <C-R>=expand("<cword>")<CR><CR>


    " Hitting CTRL-space *twice* before the search type does a vertical
    " split instead of a horizontal one (vim 6 and up only)
    "
    " (Note: you may wish to put a 'set splitright' in your .vimrc
    " if you prefer the new window on the right instead of the left

    nmap <C-@><C-@>s :vert scs find s <C-R>=expand("<cword>")<CR><CR>
    nmap <C-@><C-@>g :vert scs find g <C-R>=expand("<cword>")<CR><CR>
    nmap <C-@><C-@>c :vert scs find c <C-R>=expand("<cword>")<CR><CR>
    nmap <C-@><C-@>t :vert scs find t <C-R>=expand("<cword>")<CR><CR>
    nmap <C-@><C-@>e :vert scs find e <C-R>=expand("<cword>")<CR><CR>
    nmap <C-@><C-@>f :vert scs find f <C-R>=expand("<cfile>")<CR><CR>
    nmap <C-@><C-@>i :vert scs find i ^<C-R>=expand("<cfile>")<CR>$<CR>
    nmap <C-@><C-@>d :vert scs find d <C-R>=expand("<cword>")<CR><CR>


    """"""""""""" key map timeouts
    "
    " By default Vim will only wait 1 second for each keystroke in a mapping.
    " You may find that too short with the above typemaps.  If so, you should
    " either turn off mapping timeouts via 'notimeout'.
    "
    "set notimeout
    "
    " Or, you can keep timeouts, by uncommenting the timeoutlen line below,
    " with your own personal favorite value (in milliseconds):
    "
    "set timeoutlen=4000
    "
    " Either way, since mapping timeout settings by default also set the
    " timeouts for multicharacter 'keys codes' (like <F1>), you should also
    " set ttimeout and ttimeoutlen: otherwise, you will experience strange
    " delays as vim waits for a keystroke after you hit ESC (it will be
    " waiting to see if the ESC is actually part of a key code like <F1>).
    "
    "set ttimeout
    "
    " personally, I find a tenth of a second to work well for key code
    " timeouts. If you experience problems and have a slow terminal or network
    " connection, set it higher.  If you don't set ttimeoutlen, the value for
    " timeoutlent (default: 1000 = 1 second, which is sluggish) is used.
    "
    "set ttimeoutlen=100

endif

" --- LSP (clangd) ---
" Use clangd-20 if installed (Ubuntu), otherwise plain clangd (CentOS/RHEL),
" with a background index of the whole project
let s:clangd = executable('clangd-20') ? 'clangd-20' : 'clangd'
let g:lsp_settings = {'clangd': {'cmd': [s:clangd, '--background-index']}}
" clangd diagnostics off; gd, gr, K still work
let g:lsp_diagnostics_enabled = 0

" --- Navigation ---
" Jump to definition (back with Ctrl-T or Ctrl-O)
nmap gd <plug>(lsp-definition)
" Jump to declaration (e.g. the prototype in a .h file)
nmap gD <plug>(lsp-declaration)
" Jump to the definition of the symbol's type (e.g. the struct of a variable)
nmap gy <plug>(lsp-type-definition)
" Show definition in a popup without leaving the current place
nmap <leader>p <plug>(lsp-peek-definition)

" --- Who uses what ---
" List all references to the symbol (calls, declarations, reads/writes)
nmap gr <plug>(lsp-references)
" List functions that call this function (incoming call hierarchy)
nmap gh <plug>(lsp-call-hierarchy-incoming)
" List functions called by this function (outgoing call hierarchy)
nmap gH <plug>(lsp-call-hierarchy-outgoing)

" --- Ctrl-\ keys: the same keys for clangd and cscope ---
" s g c d are answered by clangd or by cscope, \l switches (clangd at start)
let g:nav_use_lsp = 1

function! NavKey(letter, lsp_name) abort
	" clangd handles only C files here; .S files always use cscope
	if g:nav_use_lsp && &filetype ==# 'c'
		return "\<Plug>(" . a:lsp_name . ")"
	endif
	return ":cs find " . a:letter . " " . expand('<cword>') . "\<CR>"
endfunction

function! NavToggle() abort
	let g:nav_use_lsp = !g:nav_use_lsp
	echo 'Ctrl-\ uses ' . (g:nav_use_lsp ? 'clangd' : 'cscope')
endfunction

" These replace the cscope maps for the same keys set earlier in this file
nmap <expr> <C-\>s NavKey('s', 'lsp-references')
nmap <expr> <C-\>g NavKey('g', 'lsp-definition')
nmap <expr> <C-\>c NavKey('c', 'lsp-call-hierarchy-incoming')
nmap <expr> <C-\>d NavKey('d', 'lsp-call-hierarchy-outgoing')

nnoremap <leader>l :call NavToggle()<CR>
" clangd only: cscope has no such search, so \l does not change these
nmap <C-\>D <plug>(lsp-declaration)
nmap <C-\>y <plug>(lsp-type-definition)

" --- Info ---
" Show type / signature / docs of the symbol under cursor in a popup
nmap K  <plug>(lsp-hover)
" List all symbols (functions, structs, globals) in the current file
nmap <leader>s <plug>(lsp-document-symbol-search)
" Search symbols across the whole project
nmap <leader>S <plug>(lsp-workspace-symbol-search)

" --- Diagnostics (compiler errors/warnings) ---
" Jump to next / previous error or warning
nmap ]g <plug>(lsp-next-diagnostic)
nmap [g <plug>(lsp-previous-diagnostic)
" List all errors and warnings in the current file
nmap <leader>e <plug>(lsp-document-diagnostics)

" --- Editing ---
" Rename the symbol everywhere in the project
nmap <leader>rn <plug>(lsp-rename)
" Show available code actions (the 'A>' sign), e.g. expand macro
nmap <leader>a <plug>(lsp-code-action)

" --- Result lists (quickfix / location list) ---
" Next / previous entry in the quickfix list
nnoremap ]q :cnext<CR>
nnoremap [q :cprevious<CR>
" Next / previous entry in the location list
nnoremap ]l :lnext<CR>
nnoremap [l :lprevious<CR>
" Close both quickfix and location list windows
nnoremap <leader>q :cclose<bar>lclose<CR>
