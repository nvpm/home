" meta/init.vim
" plug {
let s:data = {}
fu! CallBack(...)
  echo 'hello    ' a:1
endfu
fu! s:xhub(...) "{

  so autoload/xhub.vim

  "let xhub = {}
  "let xhub.exec = 'ls meta'
  "let xhub.func = 'CallBack'
  "call xhub#exec(xhub)
  
  let xhub = {}
  let xhub.pipe = []
  let xhub.pipe+= [{'exec':'mkdir -p folder/'}]
  let xhub.pipe+= [{'exec':'touch folder/{a,b,c}','feed':1}]
  let xhub.pipe+= [{'exec':'ls folder'}]
  let xhub.func = 'CallBack'

  call xhub#pipe(xhub)

endfu "}
fu! s:gbox(...) "{

  so autoload/gbox.vim
  so autoload/safe.vim

  call gbox#push()

endfu "}
fu! s:safe(...) "{

  so autoload/safe.vim
  so autoload/xhub.vim

  let s:data = {}
  let s:data.file = 'safe.gpg'
  let s:data.func = 'CallBack'
  echo safe#open(s:data)

endfu "}
fu! s:hail(...) "{

  so autoload/xhub.vim
  so autoload/hail.vim

  call hail#send()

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

call s:xhub()
finish
call s:safe()

"}
