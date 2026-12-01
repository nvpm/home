
fu! hail#send(...) abort "{

  let file = '/iasj/cryp/gpt.gpg'
  let credentials = safe#open(file)
  if credentials.fail
    return
  endif
  let credentials = credentials.body
  let request = {}
  let request.model = 'gpt-5'
  let request.input = 'hello world'
  let request.max_output_tokens = 1000
  let request = json_encode(request)
  let url = 'https://api.openai.com/v1/responses'

  let curl = {}
  let curl.exec = split('curl --config -')
  let curl.send = hail#conf(url,request,credentials)
  let curl.func = 'hail#xhub'
  let curl.buff = 1

  call xhub#exec(curl)
  unlet curl.send

  return

endfu "}
fu! hail#conf(...) abort "{

  let [url,request,credentials]=a:000

  let url         = hail#norm(url)
  let request     = hail#norm(request)
  let credentials = hail#norm(credentials)

  let config  = ['silent']
  let config += ['show-error']
  let config += ['fail-with-body']
  let config += ['request="POST"']
  let config += ['header="Content-Type: application/json"']
  let config += ['header="Authorization: Bearer '..credentials..'"']
  let config += ['url="'..url..'"']
  let config += ['json="'..request..'"']

  return join(config,"\n").."\n"

endfu "}
fu! hail#norm(...) abort "{
  let value = a:1
  let value = substitute(value , '\\' , '\\\\' , 'g')
  let value = substitute(value , '"'  , '\\"'  , 'g')
  let value = substitute(value , '\n' , '\\n'  , 'g')
  let value = substitute(value , '\r' , '\\r'  , 'g')
  let value = substitute(value , '\t' , '\\t'  , 'g')
  return value
endfu "}
fu! hail#xhub(...) abort "{
  echo a:1

endfu "}

"fu! hail#conf(...) abort "{
"
"  " input validation
"  if !a:0|return {'fail':-1,'body':'loro#conf: no arguments passed'}|endif
"  if type(a:1)!=v:t_dict||empty(a:1)
"    return {'fail':-1,'body':'curl config must be a non-empty dictionary'}
"  endif
"
"  let conf = a:1
"  let hail = {'fail':0,'body':''}
"
"  " intercepts user's callback funtion if present
"  if has_key(conf,'callback')
"    let CALLBACK = remove(conf,'callback')
"    if type(CALLBACK)==v:t_string
"      let hail.CALLBACK = function(CALLBACK)
"    elseif type(CALLBACK)==v:t_func
"      let hail.CALLBACK = CALLBACK
"    endif
"  endif
"
"  " stringyfies conf dictionary according to curl --config requirements
"  for key in keys(conf)
"    let item = conf[key]
"    if type(item)==v:t_number&&item
"      let hail.body.= key.."\n"
"    elseif type(item)==v:t_string
"      let hail.body.= key..'="'..item..'"'.."\n"
"    elseif type(item)==v:t_list
"      for elem in item
"        let hail.body.= key..'="'..elem..'"'.."\n"
"      endfor
"    endif
"  endfor
"  "let hail.body.="\n"
"
"  return hail
"
"endfu "}
