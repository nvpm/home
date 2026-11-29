if !exists('NVPMTEST')&&exists('_AXIOAUTO_')|finish|endif
let _AXIOAUTO_=1
let s:nvim = has('nvim')

if empty($NVPMHOME)
  let $NVPMHOME = resolve(expand('~/.nvpm'))
endif
let s:home = $NVPMHOME..'/axio/'

fu! axio#exec(...) abort "{

  " Input validation
  if !a:0||!has_key(a:1,'exec')|return|else|let axio=a:1|endif

  let targ = get(axio,'targ','')
  let xhub = get(axio,'xhub','')

  call extend(axio,{'info':{'fail':0}},"keep")

  let info = axio.info

  let conf = {}
  let conf.on_stdout = function('axio#xhub',[info,xhub])
  let conf.on_stderr = function('axio#xhub',[info,xhub])
  let conf.stdout_buffered = v:true
  let conf.stderr_buffered = v:true

  let exec = [axio.exec]
  let id = jobstart(exec,conf)
  call chansend(id,targ)
  call chanclose(id,'stdin')

endfu"}
fu! axio#xhub(...) abort "{

  let info = a:1
  let user = a:2
  let id   = a:3
  let data = a:4
  let event= a:5

  let info.body = trim(join(data))
  if event=='stderr'
    let info.fail = 1
  endif

  call function(user)(info)

endfu"}
