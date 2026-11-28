if !exists('NVPMTEST')&&exists('_NAILAUTO_')|finish|endif
let _NAILAUTO_=1


fu! nail#send(...) abort " sends a question to ai agent {
  " @RETURNS: the answer given by agent
  "
  "           +-> plugin/nail.vim
  "           |             [2]
  "           |              |  
  "          [1]             v  
  "         user <-----  nail.vim <---> safe.vim <---> gpg token
  "                       ^     |
  "                       |     |
  "                       |  config
  "                       |     |
  "                       |     v
  "       ai agent <---> loro.vim 

  " arguments validation
  if !a:0|return {'fail':1,'echo':'nail: ai request argument required'}|endif
  let user = a:1
  if type(user)!= type('')||empty(trim(user))
    return {'fail': 1,'echo': 'nail: user resquest must be a non-empty string'}
  endif
  " retrives credentials from gpg file (nvpm.safe)
  let safefile = '/iasj/cryp/ai.gpg'
  let safe = safe#open(safefile)
  " TODO: check failure
  let safe = substitute(safe.body, '"', '\\"', 'g') 

  " builds ai model's specific body inquiry (model,body,max_tokens,etc)
  let body = {
        \ 'model': 'gpt-4.1-mini',
        \ 'input': user,
        \ 'max_output_tokens': 2048,
        \ }
  let bodyfile = tempname() 
  let response = tempname()
  if writefile([json_encode(body)], bodyfile, 'b') != 0
    call delete(bodyfile)
    return {'fail': 1, 'echo': 'nail: could not write temporary request body'}
  endif
  let bodyfile = substitute(bodyfile, '"', '\\"', 'g') 
  let response = substitute(response, '"', '\\"', 'g') 
  " builds curl's config string to be inputed into nvpm.loro
  let url = 'https://api.openai.com/v1/responses'
  let url = substitute(url, '"', '\\"', 'g')
  let url = 'url="'..url..'"'
  let config = [
        \ 'silent',
        \ 'show-error',
        \ 'fail-with-body',
        \ 'request="POST"',
        \ url,
        \ 'header="Content-Type: application/json"',
        \ 'header="Authorization: Bearer '..safe..'"',
        \ 'data-binary="@'.. bodyfile. '"',
        \ 'output = "' . response. '"'
        \ ]

  return config
  "let config = join(config, "\n").."\n"
  "let l:curl_output = system('curl --config -', l:config)
  "let l:curl_status = v:shell_error
  "let l:credential.token = ''
  "call delete(l:body_file)

  " calls nvpm.loro with config


endfu "}
fu! nail#echo(...) abort "{

  let obj = a:1

  echo "\n"
  exec 'echohl '.(obj.fail ? 'WarningMsg' : 'Normal')
  echon obj.echo
  echohl None

  return obj.fail

endfu "}

