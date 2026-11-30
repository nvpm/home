if !exists('NVPMTEST')&&exists('_XHUBAUTO_')|finish|endif
let _XHUBAUTO_=1
let s:nvim = has('nvim')

if empty($NVPMHOME)
  let $NVPMHOME = resolve(expand('~/.nvpm'))
endif
let s:home = $NVPMHOME..'/xhub/'

fu! xhub#chan(...) dict "{
  " @PARAMS: chan-id,data,event
  let [chan,data,event] = a:000

  " data normalization
  let data = type(data)==v:t_list?join(data,"\n"):data

  if !has_key(self,'exit')
    let self.exit = {}
  endif
  if event=='exit'
    " data holds exit code
    let self.exit.code = str2nr(data)
      if type(self.func)==v:t_string
        return call(self.func,[self])
      elseif type(self.func)==v:t_func
        return function(self.func)(self)
      else
        return
      endif
  endif
  let self.exit[event] = data

endfu "}
fu! xhub#exec(...) abort"{

  let xhub = a:1
  let conf = {}
  let conf.on_stdout = function('xhub#chan',xhub)
  let conf.on_stderr = function('xhub#chan',xhub)
  let conf.on_exit   = function('xhub#chan',xhub)
  let conf.stdout_buffered = v:true
  let conf.stderr_buffered = v:true

  let id = jobstart(xhub.exec,conf)
  if id>0&&has_key(xhub,'send')
    call chansend(id,xhub.send)
    call chanclose(id,'stdin')
  endif

endfu"}
