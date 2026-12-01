if !exists('NVPMTEST')&&exists('_SAFEAUTO_')|finish|endif
let _SAFEAUTO_=1

fu! safe#open(...) abort "{

  if !a:0               | return -1 | endif
  if !executable('gpg') | return -2 | endif

  let safe = a:1
  if !has_key(safe,'file')||!filereadable(safe.file)|return -3|endif

  let msg = ''
  if exists('g:zoom.size.l')
    let msg = repeat(' ',g:zoom.size.l)
  endif
  let msg.= 'Input safe key: ' 
  let key = inputsecret(msg)

  if empty(key)|return -4|endif

  let open = 'gpg --quiet --no-symkey-cache --batch '
        \ . '--pinentry-mode loopback --passphrase-fd 0 '
        \ . '--decrypt ' . shellescape(safe.file)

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
fu! safe#echo(...) abort "{

  echo a:1

endfu "}
