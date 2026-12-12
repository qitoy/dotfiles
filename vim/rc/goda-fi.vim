" hook_add {{{
let g:goda_fi#config_dir = '$VIM_RC/goda-fi'->expand()

lua require('ui_select').setup()

nmap <Plug>(leader)u <Plug>(goda-fi)
nmap m <Plug>(goda-fi)

function s:in_git() abort
  return '.git'->finddir(';') !=# '' || '.git'->findfile(';') !=# ''
endfunction
nnoremap <Plug>(goda-fi)m <Cmd>call goda_fi#start(#{
\ sources: ['fileold'] + (<SID>in_git() ? ['filegit'] : []),
\ unique: v:true,
\})<CR>
nnoremap <Plug>(goda-fi)b <Cmd>call goda_fi#start(#{ sources: ['buffer'] })<CR>
nnoremap <Plug>(goda-fi)p <Cmd>call goda_fi#start(#{
\ name: 'pm',
\ sources: ['goda_pm'],
\ uiParams: #{ ff: #{ startAutoAction: v:false } },
\})<CR>
nnoremap <Plug>(goda-fi)f <Cmd>call goda_fi#start(#{
\ ui: 'filer',
\ sources: [#{ name: 'file', options: #{ path: '%:p:h'->expand() } }],
\})<CR>
nnoremap <Plug>(goda-fi)d <Cmd>call goda_fi#start(#{ sources: ['recentdir'] })<CR>
nnoremap <Plug>(goda-fi)c <Cmd>call goda_fi#start(#{ sources: ['clip'] })<CR>
nnoremap <Plug>(goda-fi)/ <Cmd>call goda_fi#start(#{
\ sources: [#{ name: 'rg', params: #{ input: 'Pattern: '->input() } }],
\})<CR>
nnoremap <Plug>(goda-fi)g <Cmd>call goda_fi#start(#{
\ sources: [#{ name: 'rg', options: #{ volatile: v:true } }],
\})<CR>
" }}}

" hook_source {{{
function GodaFiOnPreview(args) abort
  call win_execute(a:args.previewWinId, 'normal! zt')
endfunction
" }}}
