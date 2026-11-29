if !exists('NVPMTEST')&&exists('_LOROAUTO_')|finish|endif
let _LOROAUTO_=1
let s:nvim = has('nvim')

if empty($NVPMHOME)
  let $NVPMHOME = resolve(expand('~/.nvpm'))
endif
let s:home = $NVPMHOME..'/loro/'

fu! loro#init(...) abort "{

  let g:loro = {}

endfu "}
fu! loro#talk(...) abort "{

  " prerequisite validation
  if !executable('curl')
    return {'fail':-1,'body': 'curl executable not found'}
  endif

  " Input validation
  if !a:0|return {'fail':-1,'body':'loro#curl: config argument required'}|endif

  " config padronization
  let conf = loro#conf(a:1)
  if conf.fail|return conf|endif

  " sets callback function in jobstart options
  let joboptions = {}
  let CALLBACK = remove(conf,'callback')
  let joboptions.on_stdout = CALLBACK
  let joboptions.on_stderr = CALLBACK

  " starts curl request
  let loro = {'fail':0,'body':'curl request sent. Waiting...'}
  let curl = ['curl','-s','--config','-']
  let loro.job_id = jobstart(curl,joboptions)

  if loro.job_id==-1
    return {'fail':1,'body':'curl not executable'}
  elseif loro.job_id==0
    return {'fail':1,'body':'invalid arguments for curl. Or job table is full'}
  endif
  if !chansend(loro.job_id,conf.body)
    return {'fail':1,'body':'could not write config string to curl job'}
  else
    call chanclose(loro.job_id,'stdin')
  endif

  return loro

  " vim implementation
  "let loro.job = job_start(['curl','-s','--config','-'],joboptions)
  "call ch_sendraw(job_getchannel(loro.job),conf)
  "call ch_close_in(job_getchannel(loro.job))

endfu "}
fu! loro#conf(...) abort "{

  " input validation
  if !a:0|return {'fail':-1,'body':'loro#conf: no arguments passed'}|endif
  if type(a:1)!=v:t_dict||empty(a:1)
    return {'fail':-1,'body':'curl config must be a non-empty dictionary'}
  endif

  let loro = {'fail':0,'body':'','callback':function('loro#callback')}

  let conf = a:1

  " intercepts user's callback funtion if present
  if has_key(conf,'callback')
    let loro.callback = remove(conf,'callback')
  endif

  " stringyfies conf dictionary according to curl --config requirements
  for key in keys(conf)
    let item = conf[key]
    if type(item)==v:t_number&&item
      let loro.body.= key.."\n"
    elseif type(item)==v:t_string
      let loro.body.= key..'="'..item..'"'.."\n"
    elseif type(item)==v:t_list
      for elem in item
        let loro.body.= key..'="'..elem..'"'.."\n"
      endfor
    endif
  endfor
  let loro.body.="\n"

  return loro

endfu "}

" default callback
fu! loro#callback(...) abort "{

  echo 'hello'

endfu "}

finish

fu! line#data(...) abort "{

  if type(a:2)==1 " string in vim
    let data = a:2
  elseif type(a:2)==3 " list in neovim
    let data = join(a:2)
  else
    return
  endif
  if !empty(data)
    let data = split(data,',',1)
    let g:line.git.branch   = empty(data[0])?'gitless':data[0]
    let g:line.git.modified = data[1]+0
    let g:line.git.staged   = data[2]+0
    if g:line.git.bone!=line#gitb()
      call line#draw()
    endif
  endif

endfu "}
    let opt = {}
    if s:nvim
      if g:line.git.job|return|endif
      let opt.on_stdout = function('line#data')
      let g:line.git.job = jobstart(g:line.bash,opt)
    else
      if g:line.git.job=~'.*run'|return|endif
      let opt.out_cb = function('line#data')
      let g:line.git.job = job_start(g:line.bash,opt)
    endif
