" タブページごとの一意なID（タブの並び替えや途中への:tabeで変わらない）
let s:next_id = 0

function tabid#get(tabnr = tabpagenr()) abort
  let id = gettabvar(a:tabnr, 'tabid', 0)
  if id == 0
    let s:next_id += 1
    let id = s:next_id
    call settabvar(a:tabnr, 'tabid', id)
  endif
  return id
endfunction
