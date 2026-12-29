vim9script noclear
# Declarative parallel async manager for Vim native packages (:PackSync / :PackUpdate)
if exists('g:loaded_dotfiles_pack')
    finish
endif
g:loaded_dotfiles_pack = 1

# Use 'packpath' because <sfile> resolves to the repository when Stow links plugin/ itself
const PACK_ROOT: string = split(&packpath, ',')[0] .. '/pack'

const PACKAGES: list<dict<any>> = [
    {repo: 'romainl/Apprentice'},
    {
        repo: 'github/copilot.vim',
        cond: () => has('patch-9.0.185') && executable('node') == 1,
        cond_desc: 'Vim 9.0.0185+ and node',
    },
    {repo: 'godlygeek/tabular'},
    {repo: 'preservim/vim-markdown'},
    {repo: 'tpope/vim-repeat'},
    {repo: 'tpope/vim-speeddating'},
    {repo: 'tpope/vim-surround'},
]

var running: bool = false
var pending: number = 0
var failed: bool = false
var any_changed: bool = false
var run_label: string = ''

def LogError(msg: string)
    echohl ErrorMsg
    echom msg
    echohl None
enddef

def RemoveDir(path: string): bool
    delete(path, 'rf')
    if isdirectory(path) && has('win32')
        const winpath = substitute(path, '/', '\', 'g')
        system('cmd /c attrib -R -H -S /S /D "' .. winpath .. '\*"')
        delete(path, 'rf')
        if isdirectory(path)
            system('cmd /c rmdir /S /Q "' .. winpath .. '"')
        endif
    endif
    return !isdirectory(path)
enddef

def Prune(pack_root: string, enabled_map: dict<bool>, label: string): number
    if !isdirectory(pack_root)
        return 0
    endif

    var removed = 0
    for vendor_dir in glob(pack_root .. '/*', 1, 1)
        if !isdirectory(vendor_dir)
            continue
        endif
        const vendor = fnamemodify(vendor_dir, ':t')
        const start_dir = vendor_dir .. '/start'
        if isdirectory(start_dir)
            for pkg_dir in glob(start_dir .. '/*', 1, 1)
                if !isdirectory(pkg_dir)
                    continue
                endif
                const key = vendor .. '/' .. fnamemodify(pkg_dir, ':t')
                if !has_key(enabled_map, key)
                    if !RemoveDir(pkg_dir)
                        LogError(printf('[%s] Failed to remove %s', label, key))
                        return -1
                    endif
                    echom printf('[%s] Removed %s', label, key)
                    removed = 1
                endif
            endfor
            delete(start_dir, 'd')
        endif
        delete(vendor_dir, 'd')
    endfor

    return removed
enddef

def Finish()
    const label = run_label
    const changed = any_changed
    const had_error = failed
    running = false
    pending = 0
    failed = false
    any_changed = false
    run_label = ''

    if had_error
        return
    endif

    if changed
        packloadall!
        if !exists('g:colors_name')
            silent! colorscheme apprentice
        endif
    endif
    echom printf('[%s] Done.', label)
enddef

def StartTask(task: dict<any>)
    var output: list<string> = []
    var closed = false
    var exited = false
    var status = 0
    var finalized = false

    var Finalize = () => {
        if finalized || !closed || !exited
            return
        endif
        finalized = true
        if status != 0
            const msg = trim(join(output, "\n"))
            LogError(printf('[%s] git %s failed for %s: %s', run_label, task.op, task.id, msg))
            failed = true
        else
            any_changed = true
            const docdir = task.target .. '/doc'
            if isdirectory(docdir)
                execute 'helptags ' .. fnameescape(docdir)
            endif
        endif
        pending -= 1
        if pending <= 0
            Finish()
        endif
    }

    if task.op ==# 'clone' && !isdirectory(task.parent)
        mkdir(task.parent, 'p', 0o755)
    endif

    echom printf('[%s] %s %s ...', run_label, task.op ==# 'clone' ? 'Cloning' : 'Updating', task.id)
    const job = job_start(task.cmd, {
        err_io: 'out',
        mode: 'nl',
        out_cb: (_ch, msg) => {
            add(output, msg)
        },
        close_cb: (_ch) => {
            closed = true
            Finalize()
        },
        exit_cb: (_job, code) => {
            status = code
            exited = true
            Finalize()
        },
    })
    if job_status(job) ==# 'fail'
        LogError(printf('[%s] Failed to start git %s for %s', run_label, task.op, task.id))
        failed = true
        pending -= 1
        if pending <= 0
            Finish()
        endif
    endif
enddef

def Sync(update: bool, sync_wait: bool)
    const label = update ? 'PackUpdate' : 'PackSync'

    if running
        echom printf('[%s] Already running (%s).', label, run_label)
        return
    endif

    if !executable('git')
        LogError(label .. ': git executable not found in PATH')
        return
    endif

    if !has('job')
        LogError(label .. ': Vim job support (+job) is required for async package sync')
        return
    endif

    var enabled: list<dict<any>> = []
    var enabled_map: dict<bool> = {}

    for pkg in PACKAGES
        if has_key(pkg, 'cond') && !pkg.cond()
            const reason = has_key(pkg, 'cond_desc') ? ' (requires ' .. pkg.cond_desc .. ')' : ''
            echom printf('[%s] Skipping %s%s', label, pkg.repo, reason)
            continue
        endif
        add(enabled, pkg)
        enabled_map[pkg.repo] = true
    endfor

    const prune_result = Prune(PACK_ROOT, enabled_map, label)
    if prune_result < 0
        return
    endif

    var queue: list<dict<any>> = []
    for pkg in enabled
        const parts = split(pkg.repo, '/')
        const parent = PACK_ROOT .. '/' .. parts[0] .. '/start'
        const target = parent .. '/' .. parts[1]
        const url = 'https://github.com/' .. pkg.repo .. '.git'

        if !isdirectory(target)
            add(queue, {
                op: 'clone',
                cmd: ['git', 'clone', '--depth', '1', url, target],
                parent: parent,
                target: target,
                id: pkg.repo,
            })
        elseif update
            add(queue, {
                op: 'pull',
                cmd: ['git', '-C', target, 'pull', '--ff-only'],
                parent: parent,
                target: target,
                id: pkg.repo,
            })
        else
            const docdir = target .. '/doc'
            if isdirectory(docdir) && !filereadable(docdir .. '/tags')
                execute 'helptags ' .. fnameescape(docdir)
            endif
        endif
    endfor

    run_label = label
    any_changed = prune_result > 0
    failed = false

    if empty(queue)
        Finish()
        return
    endif

    running = true
    pending = len(queue)
    for task in queue
        StartTask(task)
    endfor

    if sync_wait
        while running
            sleep 50m
        endwhile
    endif
enddef

command! -bang PackSync   Sync(false, '<bang>' ==# '!')
command! -bang PackUpdate Sync(true, '<bang>' ==# '!')
