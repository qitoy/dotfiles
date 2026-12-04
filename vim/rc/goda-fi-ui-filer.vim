" goda-fi-filer {{{
nnoremap <buffer><expr> <CR>
\ goda_fi#ui#get_item()->get('isTree', v:false) ?
\ "<Cmd>call goda_fi#ui#do_action('itemAction', #{ name: 'narrow' })<CR>" :
\ "<Cmd>call goda_fi#ui#do_action('itemAction')<CR>"
nnoremap <buffer><silent> a
\ <Cmd>call goda_fi#ui#do_action('chooseAction')<CR>
nnoremap <buffer><silent> i
\ <Cmd>call goda_fi#ui#do_action('openFilterWindow')<CR>
nnoremap <buffer> <Space>
\ <Cmd>call goda_fi#ui#do_action('toggleSelectItem')<CR>
xnoremap <buffer> <Space>
\ :call goda_fi#ui#do_action('toggleSelectItem')<CR>
nnoremap <buffer> h
\ <Cmd>call goda_fi#ui#do_action('itemAction',
\ #{ name: 'narrow', params: #{ path: ".." } })<CR>
nnoremap <buffer><expr> l
\ goda_fi#ui#get_item()->get('isTree', v:false) ?
\ "<Cmd>call goda_fi#ui#do_action('itemAction', #{name: 'narrow'})<CR>" : ""
nnoremap <buffer> q
\ <Cmd>call goda_fi#ui#do_action('quit')<CR>
nnoremap <buffer> <Esc>
\ <Cmd>call goda_fi#ui#do_action('quit')<CR>
nnoremap <buffer><nowait> d
\ <Cmd>call goda_fi#ui#do_action('itemAction', #{ name: 'newDirectory' })<CR>
nnoremap <buffer> N
\ <Cmd>call goda_fi#ui#do_action('itemAction', #{ name: 'newFile' })<CR>
nnoremap <buffer> t
\ <Cmd>call goda_fi#ui#do_action('itemAction',
\ #{ name: 'open', params: #{ command: 'tab drop' } })<CR>
nnoremap <buffer> v
\ <Cmd>call goda_fi#ui#do_action('itemAction',
\ #{ name: 'open', params: #{ command: 'rightbelow vsplit' } })<CR>
nnoremap <buffer><nowait> s
\ <Cmd>call goda_fi#ui#do_action('itemAction',
\ #{ name: 'open', params: #{ command: 'split' } })<CR>
nnoremap <buffer><nowait> z
\ <Cmd>call goda_fi#ui#do_action('expandItem', #{ mode: "toggle" })<CR>
" }}}
