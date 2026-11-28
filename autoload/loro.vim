if !exists('NVPMTEST')&&exists('_LOROAUTO_')|finish|endif
let _LOROAUTO_=1
let s:nvim = has('nvim')

if empty($NVPMHOME)
  let $NVPMHOME = resolve(expand('~/.nvpm'))
endif
let s:home = $NVPMHOME..'/loro/'

fu! loro#curl(...) abort "{

  " Prerequisite validation 
  if !executable('curl')
    return {'fail':-1,'body': 'curl executable not found'}
  endif

  " Input validation 
  if !a:0|return {'fail':-1,'body':'loro#curl: config argument required'}|endif
  let conf = loro#conf(a:1)
  if empty(conf)
    return {'fail':-1,'body': 'loro#curl: curl configuration is empty'}
  endif

  " Transport execution 
  let body = system('curl -s --config -',conf)
  let fail = v:shell_error

  if fail|return {'fail':fail,'body':body}|endif

  return {'fail':0,'body':body}

endfu "}
fu! loro#conf(...) abort "{

  if !a:0||type(a:1)==v:t_string|return a:1|endif

  let input = a:1
  let conf = ''
  if type(input)==v:t_dict
    let breakline = 0
    for key in keys(input)
      let item = input[key]
      if type(item)==v:t_number&&item "{
        let conf.= key.."\n"
        let breakline+=1
        continue
      endif "}
      if type(item)==v:t_string       "{
        let conf.= key..'="'..item..'"'.."\n"
        let breakline+=1
        continue
      endif "}
      if type(item)==v:t_list         "{
        for elem in item
          "let elem = substitute(elem, '"', '\\"', 'g')
          let conf.= key..'="'..elem..'"'.."\n"
        endfor
        let breakline+=1
      endif "}
    endfor
    let conf.=breakline?"\n":''
  endif
  if type(input)==v:t_list
    let conf = join(conf,"\n")."\n"
  endif

  return conf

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
