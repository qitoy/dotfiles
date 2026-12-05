" hook_add {{{
let g:goda_cmp#config_dir = '$VIM_RC/goda-cmp'->expand()

nnoremap : <Cmd>call CommandlinePre()<CR>:

function! CommandlinePre() abort
  " Note: It disables default command line completion!
  cnoremap <expr> <Tab>
  \ pum#visible() ? '<Cmd>call pum#map#insert_relative(+1, "loop")<CR>' :
  \ goda_cmp#map#manual_complete()
  cnoremap <S-Tab> <Cmd>call pum#map#insert_relative(-1, 'loop')<CR>

  autocmd User GodaCmpCmdlineLeave ++once call CommandlinePost()

  " Enable command line completion
  call goda_cmp#enable_cmdline()
endfunction
function! CommandlinePost() abort
  silent! cunmap <Tab>
  silent! cunmap <S-Tab>
endfunction

inoremap <silent><expr> <TAB>
\ pum#visible() ? '<Cmd>call pum#map#insert_relative(+1, "loop")<CR>' :
\ (col('.') <= 1 <Bar><Bar> getline('.')[col('.') - 2] =~# '\s') ?
\ '<TAB>' : goda_cmp#map#manual_complete()
inoremap <S-Tab> <Cmd>call pum#map#insert_relative(-1, 'loop')<CR>
inoremap <C-y> <Cmd>call pum#map#confirm()<CR>
inoremap <C-e> <Cmd>call pum#map#cancel()<CR>
" }}}

" hook_source {{{
call pum#set_option(#{
\ previewer: 'goda_cmp#get_previewer',
\})

" Use terminal completion
call goda_cmp#enable_terminal()

if mode() ==# 'c' && getcmdtype() ==# ':'
  call goda_cmp#enable_cmdline()
endif

call goda_cmp#enable()
" }}}
