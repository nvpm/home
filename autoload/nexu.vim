if !exists('NVPMTEST')&&exists('_NEXUAUTO_')|finish|endif
let _NEXUAUTO_=1

fu! nexu#curl(...) abort "{

  " Input validation 
  if !a:0|return {'fail':1,'echo':'nexu#curl: config argument required'}|endif
  let config = a:1
  if type(config)!= type('')||empty(trim(config))
    return {'fail': 1,'echo': 'Configuration must be a non-empty String'}
  endif

  " Prerequisite validation 
  if !executable('curl')
    return {'fail': 1,'echo': 'curl executable not found'}
  endif

  " Transport execution 
  let file = tempname()
  let curl = 'curl -s --show-error --fail-with-body -w "\n%{http_code}"'
  let curl.= ' --config - 2> '..file

  let nexu = {}
  let nexu.body = system(curl,config)
  let nexu.code = v:shell_error
  let nexu.fail = nexu.code.curl!=0
  let nexu.echo = ''

  " Response diagnostics acquisition 
  if filereadable(file)
    let nexu.echo = readfile(file)
  endif
  call delete(file)

  return nexu

endfu "}
