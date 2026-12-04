" hook_add {{{
let g:goda_skk#config_dir = '$VIM_RC/goda-skk'->expand()

inoremap <C-j> <Plug>(goda-skk-toggle)
cnoremap <C-j> <Plug>(goda-skk-toggle)
tnoremap <C-j> <Plug>(goda-skk-toggle)
" }}}

" hook_source {{{
" Use pum.vim backend
let g:goda_skk#completion_backend = #{
\ visible: { -> pum#visible() },
\ selected: { -> pum#complete_info().selected },
\ confirm: { -> "\<Cmd>call pum#map#confirm()\<CR>" },
\ cancel: { -> "\<Cmd>call pum#map#cancel()\<CR>" },
\ close: { -> "\<Cmd>call pum#close()\<CR>" },
\}

" from https://zenn.dev/vim_jp/articles/my-azik-is-burning
let s:okuris = [
\ ['"', 'aNn'],
\ ['Q', 'oNn'],
\ ['J', 'eNn'],
\ ['K', 'uNn'],
\ ['X', 'iNn'],
\
\ [':', 'aI'],
\ ['<', 'oU'],
\ ['>', 'eI'],
\ ['P', 'uU'],
\ ['Y', 'uI'],
\]

" goda-skk puts back the buffer mappings of the mode when it is disabled.
function s:map_okuris() abort
  const mode = mode()[0]
  if mode !=# 'i' && mode !=# 'c'
    return
  endif
  for [input, feed] in s:okuris
    execute printf(
    \ '%snoremap <buffer><nowait> %s <Cmd>call <SID>okuri(%s, %s)<CR>',
    \ mode, input ==# '<' ? '<lt>' : input,
    \ string(input), string(feed),
    \)
  endfor
endfunction

function s:okuri(input, feed) abort
  let prev = mode() ==# 'c'
  \ ? getcmdline()->strpart(0, getcmdpos() - 1)
  \ : getline('.')->strpart(0, col('.') - 1)
  if g:goda_skk#state.phase ==# 'input:okurinasi'
  \ && g:goda_skk#mode !=# 'abbrev'
  \ && prev =~# '\a$'
    call goda_skk#handle('handleKey', a:feed->split('\zs'))
  else
    call goda_skk#handle('handleKey', [a:input])
  endif
endfunction

augroup goda-skk-okuri
  autocmd!
  autocmd User goda-skk-enable-post call s:map_okuris()
augroup END
" }}}
