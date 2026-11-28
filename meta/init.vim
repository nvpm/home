" meta/init.vim
" init {

let s:test = {}

"}
" plug {
fu! s:test.nexu(...) "{

  so autoload/nexu.vim
  "so autoload/safe.vim

  "let config = join([
  "    \ 'url = "https://jsonplaceholder.typicode.com/posts/1"',
  "    \ 'request = "GET"',
  "    \ 'header = "Accept: application/json"',
  "    \ ], "\n")
  "let result = nexu#curl(config)
  "if result.fail
  "  echo result.error
  "else
  "  echo result.response
  "endif

   let config = join([
        \ 'url = "https://wttr.in/florianopolis"',
        \ 'request = "GET"',
        \ ], "\n")

  let config = 'url=https://wttr.in/'
  let config = 'url=https://api.testingapi.com'
  let config = 'url=https://jsonplaceholder.typicode.com/posts/1'
  echo '    '  join([],"\n")
                 
  let nexu = nexu#curl(config)
  echo nexu

endfu "}
fu! s:test.gbox(...) "{

  so autoload/gbox.vim
  "so plugin/gbox.vim

  so autoload/safe.vim

  let g:gbox_safefile = '/iasj/empty.gpg'
  let g:gbox_safefile = '/iasj/cryp/git.gpg'
  let g:gbox_pushcmd  = 'push --force'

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

if 1|call s:test.nexu()|endif
if 0|call s:test.gbox()|endif
if 0|call s:test.arbo()|endif
if 0|call s:test.nvpm()|endif
if 0|call s:test.zoom()|endif
if 0|call s:test.line()|endif

"}
