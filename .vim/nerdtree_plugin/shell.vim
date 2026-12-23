" NERDTree: S opens a shell in the folder under the cursor (on a file: its folder).
" Ctrl-D comes back; vim's own directory does not change. The shell has NERDTREE_SHELL=1,
" so ~/.bashrc puts (nerdtree) in its prompt.
function! NERDTreeShellHere(node)
	if a:node.path.isDirectory
		let l:dir = a:node.path.str()
	else
		let l:dir = a:node.path.getParent().str()
	endif
	let l:old = getcwd()
	execute 'cd' fnameescape(l:dir)
	let $NERDTREE_SHELL = 1
	shell
	unlet $NERDTREE_SHELL
	execute 'cd' fnameescape(l:old)
endfunction

call NERDTreeAddKeyMap({
	\ 'key': 'S',
	\ 'callback': 'NERDTreeShellHere',
	\ 'quickhelpText': 'shell in this folder',
	\ 'scope': 'Node' })
