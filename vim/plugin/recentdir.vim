" Record the directories changed to (:cd, :tcd, :lcd) into the file of zsh's
" chpwd_recent_dirs, so that cdr and goda-fi's recentdir share the history.

let s:file = (exists('$ZDOTDIR') ? $ZDOTDIR : '~/.config/zsh'->expand())
      \ .. '/.chpwd-recent-dirs'
" zstyle ':chpwd:*' recent-dirs-max
let s:max = 10000

autocmd vimrc DirChanged global,tabpage,window call s:record(v:event)

function s:record(event) abort
  " Switching to a window with another local directory.
  if a:event->get('changed_window', v:false)
    return
  endif
  let dir = a:event.cwd->fnamemodify(':p')->substitute('.\zs/$', '', '')
  let line = s:quote(dir)
  let lines = s:file->filereadable() ? s:file->readfile() : []
  call filter(lines, { _, l -> l !=# line })
  call writefile(([line] + lines)[: s:max - 1], s:file)
endfunction

" As zsh's ${(qqqq)dir}.
function s:quote(dir) abort
  return "$'" .. a:dir->escape("\\'") .. "'"
endfunction
