" goda-fi-ff {{{
nnoremap <buffer> <CR>
\ <Cmd>call goda_fi#ui#do_action('itemAction')<CR>
nnoremap <buffer> i
\ <Cmd>call goda_fi#ui#do_action('openFilterWindow')<CR>
nnoremap <buffer> q
\ <Cmd>call goda_fi#ui#do_action('quit')<CR>
nnoremap <buffer> <Esc>
\ <Cmd>call goda_fi#ui#do_action('quit')<CR>
nnoremap <buffer> a
\ <Cmd>call goda_fi#ui#do_action('chooseAction')<CR>
nnoremap <buffer> <Space>
\ <Cmd>call goda_fi#ui#do_action('toggleSelectItem')<CR>
xnoremap <buffer> <Space>
\ :call goda_fi#ui#do_action('toggleSelectItem')<CR>
nnoremap <buffer> <C-a>
\ <Cmd>call goda_fi#ui#do_action('toggleAllItems')<CR>

nnoremap <buffer> t
\ <Cmd> call goda_fi#ui#do_action('itemAction',
\ #{ name: 'open', params: #{ command: 'tab drop' } })<CR>
nnoremap <buffer> v
\ <Cmd> call goda_fi#ui#do_action('itemAction',
\ #{ name: 'open', params: #{ command: 'rightbelow vsplit' } })<CR>
nnoremap <buffer><nowait> s
\ <Cmd> call goda_fi#ui#do_action('itemAction',
\ #{ name: 'open', params: #{ command: 'split' } })<CR>

" source goda_pm
if bufname() ==# 'goda-fi-ff-pm'
  nnoremap <buffer> f
  \ <Cmd>call goda_fi#ui#do_action('itemAction', #{ name: 'filer' })<CR>
  nnoremap <buffer> g
  \ <Cmd>call goda_fi#ui#do_action('itemAction', #{ name: 'grep' })<CR>
endif
" }}}
