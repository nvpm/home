if !exists('NVPMTEST')&&exists('_XHUBAUTO_')|finish|endif
let _XHUBAUTO_=1
let s:nvim = has('nvim')

if empty($NVPMHOME)
  let $NVPMHOME = resolve(expand('~/.nvpm'))
endif
let s:home = $NVPMHOME..'/xhub/'

fu! xhub#buff(...) dict "{

  " @PARAMS: chan-id,data,event 
  " on_exit: data carries exit code
  if a:0!=3|return|endif
  let [chan,data,event] = a:000

  " received data normalization 
  let data = type(data)==v:t_list?join(data,"\n"):data

  " self.exit normalization     
  if !has_key(self,'exit')|let self.exit = {}|endif

  " catches whichever event's data available
  let self.exit[event] = data

  " relays back colleted data once it's finished
  if event=='exit'
    let self.exit.exit = str2nr(self.exit.exit)
    if has_key(self,'func')
      return function(self.func)(self)
    endif
  endif

  return self

endfu "}
fu! xhub#pipe(...) abort"{

  let xhub = a:1

  let xhub.send = ''
  if has_key(xhub,'exit')
    if xhub.exit.exit
      return function(xhub._)(xhub)
    endif
    if has_key(xhub,'curr')&&has_key(xhub.curr,'feed')
      let xhub.send = xhub.exit.stdout
    endif
  endif

  let xhub.indx = get(xhub,'indx')

  if xhub.indx==0
    let xhub._ = xhub.func
    let xhub.func = 'xhub#pipe'
    let xhub.leng = len(xhub.pipe)
  elseif xhub.indx==xhub.leng-1
    let xhub.func = xhub._
    unlet xhub._ 
  endif

  let xhub.curr = remove(xhub.pipe,0)
  let xhub.exec = get(xhub.curr,'exec','')

  let xhub.indx+= 1
  call xhub#exec(xhub)

  if empty(xhub.pipe)
    unlet xhub.indx
    unlet xhub.curr
    unlet xhub.exec
    unlet xhub.leng
    unlet xhub.send
  endif

endfu "}
fu! xhub#exec(...) abort"{

  " requirements validation
  if !a:0|return -1|endif
  let xhub = a:1
  if !has_key(xhub,'exec')||empty(xhub.exec)|return -2|endif
  if type(xhub.exec)!=v:t_string&&type(xhub.exec)!=v:t_list|return -3|endif
  if !has_key(xhub,'func')|return -4|endif
  if type(xhub.func)==v:t_string&&!exists('*'..xhub.func)|return -5|endif

  " jobstart's configuration
  let conf = {}
  let conf.on_stdout = function('xhub#buff',xhub)
  let conf.on_stderr = function('xhub#buff',xhub)
  let conf.on_exit   = function('xhub#buff',xhub)
  let conf.stdout_buffered = 1
  let conf.stderr_buffered = 1

  " jobstart's execution
  let id = jobstart(xhub.exec,conf)
  if id<=0|return -6| endif

  if has_key(xhub,'send')
    call chansend(id,xhub.send)
    call chanclose(id,'stdin')
  endif

endfu "}
