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
    return function(self.func)(remove(self,'exit'))
  endif

endfu "}
fu! xhub#exec(...) abort"{

  " requirements validation
  if !a:0|return -1|endif
  let xhub = a:1
  if !has_key(xhub,'exec')|return -2|endif
  if type(xhub.exec)!=v:t_string&&type(xhub.exec)!=v:t_list|return -3|endif
  if !has_key(xhub,'func')|return -4|endif
  if type(xhub.func)==v:t_string&&!exists('*'..xhub.func)|return -5|endif

  let xhub.buff = has_key(xhub,'buff')&&xhub.buff

  " jobstart's configuration
  let conf = {}
  if xhub.buff 
    let conf.on_stdout = function('xhub#buff',xhub)
    let conf.on_stderr = function('xhub#buff',xhub)
    let conf.on_exit   = function('xhub#buff',xhub)
    let conf.stdout_buffered = xhub.buff
    let conf.stderr_buffered = xhub.buff
  else
    let conf.on_stdout = function(xhub.func)
    let conf.on_stderr = function(xhub.func)
    let conf.on_exit   = function(xhub.func)
  endif

  " jobstart's execution
  let id = jobstart(xhub.exec,conf)
  if id<=0|return -6| endif

  if has_key(xhub,'send')
    call chansend(id,xhub.send)
    call chanclose(id,'stdin')
  endif

endfu "}
