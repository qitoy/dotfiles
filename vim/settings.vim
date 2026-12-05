scriptencoding utf-8

autocmd vimrc WinEnter * checktime %

" <BS>の挙動変更
set backspace=indent,eol,start

" コマンド表示
set showcmd

" 移動関連
set scrolloff=10

" 折りたたみ
set foldenable
"set foldmethod=marker
set foldexpr=v:lua.vim.treesitter.foldexpr()
set foldlevel=99
set foldmethod=expr

" tab
set tabstop=2
set shiftwidth=2
set autoindent
set smartindent
set softtabstop=-1
set expandtab

" map関連
set timeout timeoutlen=3000 ttimeoutlen=100

" 横スクロール
set nowrap
set sidescroll=1
set sidescrolloff=20

" 整形
set virtualedit=block
set formatoptions+=jM

set updatetime=100

" 保存
set autowrite

" 表示
set cmdheight=0
set laststatus=0
set showtabline=0
set signcolumn=no
set statusline=%{repeat('─',winwidth('.'))}
set nohlsearch

" undo永続化
set undofile

" マウス
set mouse=

" TODO 別のいい場所に置く
lua require('extmode')

" GUI (Shougo/ng)
if exists('g:ng')
  set guifont=Moralerspace\ Neon:h12
  set lines=40 columns=120
endif
