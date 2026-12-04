lua if vim.loader then vim.loader.enable() end
lua vim.env.NVIM_LOG_FILE = '/tmp/nvim/log'

augroup vimrc
  autocmd!
augroup END

" goda-pm install
const s:cache = expand('~/.cache')
if !isdirectory(s:cache)
  call mkdir(s:cache, 'p')
endif
const s:goda_pm_base = s:cache .. '/goda-pm'

function InitPlugin(plugin)
  let dir = s:goda_pm_base .. '/repos/github.com/' .. a:plugin
  if !dir->isdirectory()
    execute '!git clone https://github.com/' .. a:plugin dir
  endif
  execute 'set runtimepath^=' .. dir
endfunction

let $VIM_DIR = expand('<script>:p:h')
let $VIM_RC = $VIM_DIR .. '/rc'

" The configuration (main.go) of goda-pm
let g:goda_pm#config_dir = $VIM_RC .. '/goda-pm'

call InitPlugin('Shougo/goda-pm.vim')

if s:goda_pm_base->goda_pm#min#load_state()
  " goda.vim and goda-pm-ext-lazy.vim are needed to make the state
  call InitPlugin('Shougo/goda.vim')
  call InitPlugin('Shougo/goda-pm-ext-lazy.vim')

  autocmd vimrc VimEnter * ++once
  \ : echohl WarningMsg | echomsg 'begin make state' | echohl NONE
  \ | call goda_pm#make_state(s:goda_pm_base)
else
  autocmd vimrc BufWritePost *.lua,*.vim,*.toml,*.go,*.json,vimrc,.vimrc
  \: if !goda_pm#check_files(s:goda_pm_base)->empty()
  \| call goda_pm#make_state(s:goda_pm_base)
  \| endif
endif

autocmd vimrc User GodaPm:makeStatePost
\ echohl WarningMsg | echomsg 'end make state' | echohl NONE

command GodaPmInstall call goda_pm#async_ext_action('installer', 'install')
command GodaPmUpdate call goda_pm#async_ext_action('installer', 'update')

filetype plugin indent on
syntax enable

" hack: https://zenn.dev/vim_jp/articles/20240304_ekiden_disable_plugin
let s:save_rtp = &runtimepath
set rtp-=$VIMRUNTIME
autocmd SourcePre */plugin/* ++once let &runtimepath = s:save_rtp
