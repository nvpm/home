" meta/init.vim
" plug {
fu! CallBack(...) "{

  let data = a:1.exit
  echo  'code  :'.. trim(string(data.code)  ).."\n"
    \ ..'stdout:'.. trim(string(data.stdout)).."\n"
    \ ..'stderr:'.. trim(string(data.stderr))

endfu "}
fu! s:xhub(...) "{

  if a:0
    let xhub = a:1
    echo xhub
  else
    so autoload/xhub.vim

    let xhub = {}
    let xhub.exec = 'ls autoload'
    let xhub.func = function("CallBack")
    let xhub.func = 'CallBack'
    let xhub.func = function("<SID>xhub")

    call xhub#exec(xhub)

  endif

endfu "}
fu! s:loro(...) "{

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
fu! s:nail(...) "{

  so autoload/safe.vim
  so autoload/loro.vim
  so autoload/nail.vim
  "so plugin/nail.vim

  echo nail#send('hello world from user')

endfu "}
fu! s:gbox(...) "{

  so autoload/gbox.vim
  "so plugin/gbox.vim

  so autoload/safe.vim

  "let g:gbox_safefile = '/iasj/empty.gpg'
  "let g:gbox_safefile = '/iasj/cryp/git.gpg'
  "let g:gbox_pushcmd  = 'push --force'

  call gbox#push()

endfu "}
"}
" exec {

if 1|call s:xhub()|endif
if 0|call s:nail()|endif
if 0|call s:loro()|endif
if 0|call s:gbox()|endif

"}
