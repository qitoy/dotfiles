" camp: the helper of cargo-compete, a goda.vim plugin ($VIM_RC/goda-camp).
let s:goda = goda#configured#new('camp', #{
\ dir: '$VIM_RC/goda-camp'->expand(),
\ status: v:false,
\})
call s:goda.register()

function camp#build() abort
  call s:goda.build()
  call s:goda.register()
endfunction

function s:notify(method, ...) abort
  call call('goda#notify', ['camp', a:method, '%:p'->expand()] + a:000)
endfunction

function camp#open() abort
  call s:notify('open')
endfunction

function camp#run() abort
  call s:notify('run')
endfunction

function camp#test() abort
  call s:notify('test')
endfunction

function camp#submit(force) abort
  call s:notify('submit', a:force ? v:true : v:false)
endfunction

" Show {lines} in the buffer camp://{name}, keeping the current window.
function camp#_write(name, lines) abort
  let bufname = 'camp://' .. a:name
  let winid = win_getid()
  if bufwinid(bufname) == -1
    execute 'rightbelow vsplit' fnameescape(bufname)
    setlocal buftype=nofile bufhidden=hide noswapfile
  endif
  let bufnr = bufnr(bufname)
  call setbufline(bufnr, 1, a:lines)
  call deletebufline(bufnr, len(a:lines) + 1, '$')
  call win_gotoid(winid)
endfunction

function camp#_error(msg) abort
  echohl ErrorMsg
  for line in a:msg->split("\n")
    echomsg 'camp:' line
  endfor
  echohl None
endfunction
