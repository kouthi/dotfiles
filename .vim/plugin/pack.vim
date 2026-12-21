" Declarative manager for Vim native packages (:PackSync / :PackUpdate)
if exists('g:loaded_dotfiles_pack')
    finish
endif
let g:loaded_dotfiles_pack = 1

let s:packages = [
    \ ['romainl',   'Apprentice',      'https://github.com/romainl/Apprentice.git'],
    \ ['github',    'copilot.vim',     'https://github.com/github/copilot.vim.git'],
    \ ['godlygeek', 'tabular',         'https://github.com/godlygeek/tabular.git'],
    \ ['preservim', 'vim-markdown',    'https://github.com/preservim/vim-markdown.git'],
    \ ['tpope',     'vim-repeat',      'https://github.com/tpope/vim-repeat.git'],
    \ ['tpope',     'vim-speeddating', 'https://github.com/tpope/vim-speeddating.git'],
    \ ['tpope',     'vim-surround',    'https://github.com/tpope/vim-surround.git'],
    \ ]

function! s:vimdir() abort
    if !empty($MYVIMDIR)
        return substitute($MYVIMDIR, '[/\\]$', '', '')
    endif
    return has('win32') ? expand('$HOME/vimfiles') : expand('$HOME/.vim')
endfunction

function! s:sync(update) abort
    if !executable('git')
        echoerr 'PackSync: git executable not found in PATH'
        return
    endif

    let l:pack_root = s:vimdir() . '/pack'
    let l:any_changed = 0

    for [l:vendor, l:name, l:url] in s:packages
        let l:parent = l:pack_root . '/' . l:vendor . '/start'
        let l:target = l:parent . '/' . l:name
        let l:pkg_changed = 0

        if !isdirectory(l:target)
            if !isdirectory(l:parent)
                call mkdir(l:parent, 'p', 0755)
            endif
            echom printf('[PackSync] Cloning %s/%s ...', l:vendor, l:name)
            let l:out = system('git clone --depth 1 ' . shellescape(l:url) . ' ' . shellescape(l:target))
            if v:shell_error != 0
                echoerr printf('[PackSync] git clone failed for %s/%s: %s', l:vendor, l:name, trim(l:out))
                return
            endif
            let l:pkg_changed = 1
        elseif a:update
            echom printf('[PackUpdate] Updating %s/%s ...', l:vendor, l:name)
            let l:out = system('git -C ' . shellescape(l:target) . ' pull --ff-only')
            if v:shell_error != 0
                echoerr printf('[PackUpdate] git pull failed for %s/%s: %s', l:vendor, l:name, trim(l:out))
                return
            endif
            let l:pkg_changed = 1
        endif

        if l:pkg_changed
            let l:any_changed = 1
        endif

        let l:docdir = l:target . '/doc'
        if isdirectory(l:docdir) && (l:pkg_changed || !filereadable(l:docdir . '/tags'))
            execute 'helptags ' . fnameescape(l:docdir)
        endif
    endfor

    if l:any_changed
        packloadall!
    endif
    echom a:update ? '[PackUpdate] Done.' : '[PackSync] Done.'
endfunction

command! PackSync   call s:sync(0)
command! PackUpdate call s:sync(1)
