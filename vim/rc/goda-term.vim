" hook_add {{{
let g:goda_term#config_dir = '$VIM_RC/goda-term'->expand()

function s:term_start(name, ...) abort
  call goda_term#start(#{
  \ name: a:name,
  \ ui: 'terminal',
  \ uiParams: #{
  \   terminal: #{
  \     command: a:0 ? a:000 : [$SHELL],
  \   },
  \ },
  \})
endfunction
command! -nargs=* Term
\ call s:term_start('default-' .. tabpagenr(), <f-args>)
command! -nargs=* TermNew
\ call s:term_start('default-' .. win_getid(), <f-args>)
" }}}

" hook_source {{{
tnoremap <Esc> <C-\><C-n>
tnoremap <C-v><Esc> <Esc>
tnoremap <expr> <Tab> pum#visible() ?
\ '<Cmd>call pum#map#select_relative(+1, "loop")<CR>' : '<Tab>'
tnoremap <expr> <S-Tab> pum#visible() ?
\ '<Cmd>call pum#map#select_relative(-1, "loop")<CR>' : '<S-Tab>'
tnoremap <C-y> <Cmd>call pum#map#confirm()<CR>
" }}}
