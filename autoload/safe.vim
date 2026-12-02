if !exists('NVPMTEST')&&exists('_SAFEAUTO_')|finish|endif
let _SAFEAUTO_=1

fu! safe#open(...) abort "{

  if !executable('gpg') | return -1 | endif
  if !a:0 | return -2 | endif
  let safe = type(a:1)==v:t_string ? {'file':a:1} : a:1
  if type(safe)!=v:t_dict|return -3|endif
  if !has_key(safe,'file')||!filereadable(safe.file)|return -4|endif

  let key = safe#user()
  if empty(key)|return -5|endif

  let open = safe#comm(safe.file)

  if !has_key(safe,'func')
    let content = system(open, key . "\n")
    if v:shell_error|return -5|endif
    return content
  endif

  " async operation
  let opensafe = {}
  let opensafe.exec = open
  let opensafe.send = key
  let opensafe.func = safe.func
  let opensafe.buff = 1

  let failed = xhub#exec(opensafe)
  return (failed!=0)*(-6+failed)

endfu "}
fu! safe#user(...) abort "{

  let msg = ''
  if exists('g:zoom.size.l')
    let msg = repeat(' ',g:zoom.size.l)
  endif
  let msg.= 'Input safe key: ' 
  return inputsecret(msg)

endfu "}
fu! safe#comm(...) abort "{

  return 'gpg --quiet --no-symkey-cache --batch '
        \ . '--pinentry-mode loopback --passphrase-fd 0 '
        \ . '--decrypt ' . shellescape(a:1)

endfu "}
