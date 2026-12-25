" Declarative async manager for Vim native packages (:PackSync / :PackUpdate)
if exists('g:loaded_dotfiles_pack')
    finish
endif
let g:loaded_dotfiles_pack = 1

let s:packages = [
    \ {'vendor': 'romainl',   'name': 'Apprentice',      'url': 'https://github.com/romainl/Apprentice.git'},
    \ {'vendor': 'github',    'name': 'copilot.vim',     'url': 'https://github.com/github/copilot.vim.git',
    \  'cond': {-> has('patch-9.0.185') && executable('node')},
    \  'cond_desc': 'Vim 9.0.0185+ and node'},
    \ {'vendor': 'godlygeek', 'name': 'tabular',         'url': 'https://github.com/godlygeek/tabular.git'},
    \ {'vendor': 'preservim', 'name': 'vim-markdown',    'url': 'https://github.com/preservim/vim-markdown.git'},
    \ {'vendor': 'tpope',     'name': 'vim-repeat',      'url': 'https://github.com/tpope/vim-repeat.git'},
    \ {'vendor': 'tpope',     'name': 'vim-speeddating', 'url': 'https://github.com/tpope/vim-speeddating.git'},
    \ {'vendor': 'tpope',     'name': 'vim-surround',    'url': 'https://github.com/tpope/vim-surround.git'},
    \ ]

let s:state = {}

function! s:vimdir() abort
    return has('win32') ? expand('$HOME/vimfiles') : expand('$HOME/.vim')
endfunction

function! s:remove_dir(path) abort
    call delete(a:path, 'rf')
    if isdirectory(a:path) && has('win32')
        let l:winpath = substitute(a:path, '/', '\', 'g')
        call system(['cmd', '/c', 'attrib', '-R', '-H', '-S', '/S', '/D', l:winpath . '\*'])
        call delete(a:path, 'rf')
        if isdirectory(a:path)
            call system(['cmd', '/c', 'rmdir', '/S', '/Q', l:winpath])
        endif
    endif
    return !isdirectory(a:path)
endfunction

function! s:prune(pack_root, enabled_map, label) abort
    if !isdirectory(a:pack_root)
        return 0
    endif

    let l:removed = 0
    for l:vendor_dir in glob(a:pack_root . '/*', 1, 1)
        if !isdirectory(l:vendor_dir)
            continue
        endif
        let l:vendor = fnamemodify(l:vendor_dir, ':t')
        let l:start_dir = l:vendor_dir . '/start'
        if isdirectory(l:start_dir)
            for l:pkg_dir in glob(l:start_dir . '/*', 1, 1)
                if !isdirectory(l:pkg_dir)
                    continue
                endif
                let l:key = l:vendor . '/' . fnamemodify(l:pkg_dir, ':t')
                if !has_key(a:enabled_map, l:key)
                    if !s:remove_dir(l:pkg_dir)
                        echoerr printf('[%s] Failed to remove %s', a:label, l:key)
                        return -1
                    endif
                    echom printf('[%s] Removed %s', a:label, l:key)
                    let l:removed = 1
                endif
            endfor
            call delete(l:start_dir, 'd')
        endif
        call delete(l:vendor_dir, 'd')
    endfor

    return l:removed
endfunction

function! s:finish(failed) abort
    let l:label = s:state.label
    let l:any_changed = s:state.any_changed
    let s:state = {}

    if a:failed
        return
    endif

    if l:any_changed
        packloadall!
        if !exists('g:colors_name')
            silent! colorscheme apprentice
        endif
    endif
    echom printf('[%s] Done.', l:label)
endfunction

function! s:on_task_complete() abort
    let l:task = s:state.current
    if l:task.exit_status != 0
        let l:msg = trim(join(l:task.output, "\n"))
        echoerr printf('[%s] git %s failed for %s: %s', s:state.label, l:task.op, l:task.id, l:msg)
        call s:finish(1)
        return
    endif

    let s:state.any_changed = 1
    let l:docdir = l:task.target . '/doc'
    if isdirectory(l:docdir)
        execute 'helptags ' . fnameescape(l:docdir)
    endif
    call s:run_next()
endfunction

function! s:on_out(channel, msg) abort
    if !empty(s:state) && has_key(s:state, 'current')
        call add(s:state.current.output, a:msg)
    endif
endfunction

function! s:on_close(channel) abort
    if !empty(s:state) && has_key(s:state, 'current')
        let s:state.current.closed = 1
        if s:state.current.exited
            call s:on_task_complete()
        endif
    endif
endfunction

function! s:on_exit(job, status) abort
    if !empty(s:state) && has_key(s:state, 'current')
        let s:state.current.exit_status = a:status
        let s:state.current.exited = 1
        if s:state.current.closed
            call s:on_task_complete()
        endif
    endif
endfunction

function! s:run_next() abort
    if empty(s:state.queue)
        call s:finish(0)
        return
    endif

    let l:task = remove(s:state.queue, 0)
    let l:task.output = []
    let l:task.exited = 0
    let l:task.closed = 0
    let l:task.exit_status = 0
    let s:state.current = l:task

    if l:task.op ==# 'clone' && !isdirectory(l:task.parent)
        call mkdir(l:task.parent, 'p', 0755)
    endif

    echom printf('[%s] %s %s ...', s:state.label, l:task.op ==# 'clone' ? 'Cloning' : 'Updating', l:task.id)
    let l:job = job_start(l:task.cmd, {
        \ 'err_io': 'out',
        \ 'mode': 'nl',
        \ 'out_cb': function('s:on_out'),
        \ 'close_cb': function('s:on_close'),
        \ 'exit_cb': function('s:on_exit'),
        \ })
    if job_status(l:job) ==# 'fail'
        echoerr printf('[%s] Failed to start git %s for %s', s:state.label, l:task.op, l:task.id)
        call s:finish(1)
    endif
endfunction

function! s:sync(update, sync_wait) abort
    let l:label = a:update ? 'PackUpdate' : 'PackSync'

    if !empty(s:state)
        echom printf('[%s] Already running (%s).', l:label, s:state.label)
        return
    endif

    if !executable('git')
        echoerr l:label . ': git executable not found in PATH'
        return
    endif

    if !has('job')
        echoerr l:label . ': Vim job support (+job) is required for async package sync'
        return
    endif

    let l:pack_root = s:vimdir() . '/pack'
    let l:enabled = []
    let l:enabled_map = {}

    for l:pkg in s:packages
        let l:id = l:pkg.vendor . '/' . l:pkg.name
        if has_key(l:pkg, 'cond') && !l:pkg.cond()
            let l:reason = has_key(l:pkg, 'cond_desc') ? ' (requires ' . l:pkg.cond_desc . ')' : ''
            echom printf('[%s] Skipping %s%s', l:label, l:id, l:reason)
            continue
        endif
        call add(l:enabled, l:pkg)
        let l:enabled_map[l:id] = 1
    endfor

    let l:prune_result = s:prune(l:pack_root, l:enabled_map, l:label)
    if l:prune_result < 0
        return
    endif

    let l:queue = []
    for l:pkg in l:enabled
        let l:id = l:pkg.vendor . '/' . l:pkg.name
        let l:parent = l:pack_root . '/' . l:pkg.vendor . '/start'
        let l:target = l:parent . '/' . l:pkg.name

        if !isdirectory(l:target)
            call add(l:queue, {
                \ 'op': 'clone',
                \ 'cmd': ['git', 'clone', '--depth', '1', l:pkg.url, l:target],
                \ 'parent': l:parent,
                \ 'target': l:target,
                \ 'id': l:id,
                \ })
        elseif a:update
            call add(l:queue, {
                \ 'op': 'pull',
                \ 'cmd': ['git', '-C', l:target, 'pull', '--ff-only'],
                \ 'parent': l:parent,
                \ 'target': l:target,
                \ 'id': l:id,
                \ })
        else
            let l:docdir = l:target . '/doc'
            if isdirectory(l:docdir) && !filereadable(l:docdir . '/tags')
                execute 'helptags ' . fnameescape(l:docdir)
            endif
        endif
    endfor

    let s:state = {
        \ 'label': l:label,
        \ 'queue': l:queue,
        \ 'any_changed': l:prune_result > 0 ? 1 : 0,
        \ }

    call s:run_next()

    if a:sync_wait
        while !empty(s:state)
            sleep 50m
        endwhile
    endif
endfunction

command! -bang PackSync   call s:sync(0, <bang>0)
command! -bang PackUpdate call s:sync(1, <bang>0)
