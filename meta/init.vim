" meta/init.vim
" init {

let s:test = {}

"}
" plug {
fu! CallBack(...) "{
  "let data = a:1.exit
  "echo  'code  :'.. trim(string(data.code)  ).."\n"
  "  \ ..'stdout:'.. trim(string(data.stdout)).."\n"
  "  \ ..'stderr:'.. trim(string(data.stderr))
endfu "}
fu! s:test.xhub(...) "{

  so autoload/xhub.vim

  "let xhub.exec = 'grep ello'
  "let xhub.send = "abc\ncdf\nhello world\nmnp\n"
  "let xhub.exec = 'grep hello'
  "let xhub.send = "hello world\nhello again\ngoodbye\n"
  "let xhub.exec = 'grep -i hello'
  "let xhub.send = "Hello\nHELLO\nworld\n"
  "let xhub.exec = 'grep missing'
  "let xhub.send = "hello\nworld\n"
  "let xhub.exec = 'grep -c hello'
  "let xhub.send = "hello\nworld\nhello again\n"
  "let xhub.exec = 'grep -v hello'
  "let xhub.send = "hello\nworld\ngoodbye\n"

  let xhub = {}
  let xhub.exec = 'ls autoload'
  "let xhub.func = 'CallBack'

  call xhub#exec(xhub)
  "echo xhub

endfu "}
fu! s:test.loro(...) "{

  so autoload/loro.vim
  "so autoload/safe.vim

  let latitude  = 50.00
  let longitude = 50.00
  let url = 'https://api.open-meteo.com/v1/forecast?'
  let url.= 'latitude=' ..latitude ..'&'
  let url.= 'longitude='..longitude..'&'
  let url.= 'current=temperature_2m,relative_humidity_2m,apparent_temperature,is_day,precipitation,weather_code,wind_speed_10m'

  let conf = {}
  "let conf['url']      = 'https://wttr.in/'           
  "let conf['url']      = url
  let conf['url']      = 'https://jsonplaceholder.typicode.com/posts/1'
  "let conf['output']   = 'file'           
  "let conf['max-time']   = '0.01'           
  let conf['callback'] = 'CallBack'

  let loro = loro#talk(conf)

endfu "}
fu! s:test.nail(...) "{

  so autoload/safe.vim
  so autoload/loro.vim
  so autoload/nail.vim
  "so plugin/nail.vim

  echo nail#send('hello world from user')

endfu "}
fu! s:test.gbox(...) "{

  so autoload/gbox.vim
  "so plugin/gbox.vim

  so autoload/safe.vim

  "let g:gbox_safefile = '/iasj/empty.gpg'
  "let g:gbox_safefile = '/iasj/cryp/git.gpg'
  "let g:gbox_pushcmd  = 'push --force'

  call gbox#push()

endfu "}
fu! s:test.arbo(...) "{

  so autoload/arbo.vim
  "so syntax/arbo.vim

  "let conf = {}
  "let conf.file    = 'test/arbo/normal.arbo'
  "let conf.syntax  = 'normal'
  "let conf.lexicon = 'bundle, data'
  "
  "let arbo = arbo#arbo(conf)
  "let data = s:test.eval('test/arbo/normal.expt')
  "
  "call arbo#show(arbo)

  let conf = {}
  let conf.file    = 'test/arbo/nvpm.arbo'
  let conf.syntax  = 'nvpm'
  let conf.lexicon = 'workspace,tab,file'

  let arbo = arbo#arbo(conf)
  let data = s:test.eval('test/arbo/nvpm.expt')

  echon "test/arbo: "
  let diff = arbo!=?data
  if diff|call self.fail()|call arbo#show(arbo)|return 1|endif
  call self.pass()

endfu "}
fu! s:test.nvpm(...) "{

  for key in keys(g:line)
    echo key g:line[key]
  endfor
  return
  "so meta/conf.vim
  so autoload/nvpm.vim
  "so plugin/nvpm.vim

  let node = nvpm#seek()
  call arbo#show(node)

endfu "}
fu! s:test.line(...) "{

  so autoload/line.vim

  call line#init()

  return
  ec &tabline
  ec &statusline
  return
  fu! s:data(...)
    let data = a:2
    if data!=['']
      echo join(data)
    endif
  endfu

  if exists('s:sock')
    call chanclose(s:sock)
    let s:indx=0
  endif
  let nvpmcode = 'sock/nvpm.c'
  let nvpmexec = 'sock/nvpm'
  "call system('gcc '.nvpmcode.' -o '.nvpmexec)
  "call system(nvpmexec.' 2 8080&')

  let addr   = 'localhost:8080'
  let s:sock = sockconnect('tcp',addr,{'on_data':function('s:data')})

endfu "}
fu! s:test.zoom(...) "{

  fu! Line() abort
    return "%#Normal#%l/%L"
  endfu
  let line = '%!Line()'
  call setbufvar(g:zoom.pads.t,'&statusline',line)

  return
  so autoload/zoom.vim

  let left = repeat(' ' ,g:zoom.size.l )
  ec left..string(g:zoom_height)..' '..string(g:zoom_width)
  ec left..'h: '.winheight(0).'/'.&lines ' ,  w: '.winwidth(0).'/'.&columns
  ec left..string(g:zoom.size)

endfu "}
fu! s:test.sell(...) "{

endfu "}
"}
" test {
fu! s:test.eval(...) "{
  let file = a:1
  if !filereadable(file)
    return []
  endif
  let file = readfile(file)
  let indx = match(file,'ft=')
  if 1+indx
    call remove(file,indx)
  endif
  return eval(join(file))

endfu "}
fu! s:test.pass(...) "{"
  echohl NVPMPassed
  echon "pass"
  echohl None
endfu "}
fu! s:test.fail(...) "{"
  echohl NVPMFailed
  echon "fail"
  echohl None
endfu "}
"}
" exec {

if 1|call s:test.xhub()|endif
if 0|call s:test.nail()|endif
if 0|call s:test.loro()|endif
if 0|call s:test.gbox()|endif
if 0|call s:test.arbo()|endif
if 0|call s:test.nvpm()|endif
if 0|call s:test.zoom()|endif
if 0|call s:test.line()|endif

"}
