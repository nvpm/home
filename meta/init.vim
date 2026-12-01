" meta/init.vim
" plug {
fu! s:safe(...) "{

  so autoload/safe.vim
  so autoload/xhub.vim

  let safe = {}
  let safe.file = 'safe.gpg'
  let safe.func = 'safe#echo'
  let failed = safe#open(safe)

  if failed==-11
    echo "\n"..'callback function: "'..safe.func..'" does not exists'
  endif

endfu "}
fu! s:hail(...) "{

  so autoload/xhub.vim
  so autoload/hail.vim

  call hail#send()

endfu "}
fu! s:xhub(...) "{

  if a:0
    let xhub = a:1
    echo xhub
  else
    so autoload/xhub.vim

    let xhub = {}
    let xhub.exec = 'tree .git'
    let xhub.buff = 0
    let xhub.func = function("<SID>xhub")
    let xhub.func = function("CallBack")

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
"}
" exec {

if 1|call s:safe()|endif
finish

"}
