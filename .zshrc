# env
export DATE=$(date +%F)
# general
autoload -U compinit; compinit
autoload -U colors; colors
setopt transient_rprompt prompt_subst \
    auto_pushd pushd_ignore_dups correct \
    list_packed nolistbeep noautoremoveslash complete_aliases
# history
HISTFILE=~/.zsh_history
HISTSIZE=100000
SAVEHIST=100000
setopt hist_ignore_dups share_history hist_no_store hist_reduce_blanks
bindkey -e
# history search
autoload history-search-end
zle -N history-beginning-search-backward-end history-search-end
zle -N history-beginning-search-forward-end history-search-end
bindkey "^P" history-beginning-search-backward-end
bindkey "^N" history-beginning-search-forward-end
# change prompt color based on whether gnu screen is active
if [ $STY ]
then
    PROMPT=$'%{\e[31m%}%%%{\e[0m%} '
else
    PROMPT=$'%% '
fi
# d.hatena.ne.jp/uasi/20091017/1255712789
function rprompt-git-current-branch {
    local name st color
    [[ "$PWD" =~ '/(\.git|lnk)(/.*)?$' ]] && return
    name=$(git symbolic-ref --short HEAD 2>/dev/null)
    [[ -z $name ]] && return
    st=$(git status --porcelain 2>/dev/null)
    if [[ -z $st ]]; then
        color=${fg[green]}
    elif [[ $st =~ '(^|'$'\n'')\?\? ' ]]; then
        color=${fg[red]}
    elif [[ $st =~ '(^|'$'\n'')[MADRC]' ]]; then
        color=${fg[blue]}
    else
        color=${fg[yellow]}
    fi
    echo "%{$color%}$name%{$reset_color%} "
}
RPROMPT='[`rprompt-git-current-branch`%~]'
# alias
alias less="less -iR"
alias pureless="command less"
alias grep="grep --color=auto"
alias tmux="tmux -2"
export GREP_COLORS="fn=32:mt=01;31"
# 2015-08-30
alias nap="sudo shutdown -s"
# 2015-10-20
alias xdssh="ssh nethack@xd.cm"
# colorized man
man() {
    LESS_TERMCAP_mb=$'\e[1;36m' \
    LESS_TERMCAP_md=$'\e[1;32m' \
    LESS_TERMCAP_me=$'\e[0m' \
    LESS_TERMCAP_se=$'\e[0m' \
    LESS_TERMCAP_so=$'\e[1;44;33m' \
    LESS_TERMCAP_ue=$'\e[0m' \
    LESS_TERMCAP_us=$'\e[1;36m' \
    GROFF_NO_SGR=1 \
    command man "$@"
}
# OS specific settings
case "${OSTYPE}" in
darwin*)
    # cf. $brew install coreutils
    alias ls="ls -G"
    MIGEMO_DICT="/opt/homebrew/share/migemo/utf-8/migemo-dict"
    # 2026-12-26 prefer Homebrew ncurses (keg-only): the old tput in macOS
    # reports 24 lines to doom, which then opens less needlessly
    path=(/opt/homebrew/opt/ncurses/bin $path)
    ;;
linux*)
    alias ls="ls --color"
    MIGEMO_DICT="/usr/share/cmigemo/utf-8/migemo-dict"
    ;;
esac

# 2017-09-27 setup for geant4
if [ -d $HOME/g4home ]; then
	g4init() {
		G4HOME=${HOME}/g4home/version/geant4
		cd ${G4HOME}/bin ; source geant4.sh ; cd -
	}
fi

# Emacs profiles (Emacs 29+ --init-directory)
alias dmacs="emacs --init-directory $HOME/.local/share/doom-emacs"
alias space="emacs --init-directory $HOME/.local/share/spacemacs"
alias vmacs="emacs --init-directory $HOME/.local/share/vanilla"

# 2022-09-29 ripgrep with cmigemo
# 2023-05-08 strict files to text documents
mrg() {
    if [[ -z "${MIGEMO_DICT}" ]]; then
        echo "mrg: unsupported OS: ${OSTYPE}" >&2
        return 1
    fi
    local pattern
    pattern=$(cmigemo -q -d "${MIGEMO_DICT}" -w "$1") || return 1
    [[ -z "${pattern}" ]] && return 1
    rg -p -g '*.txt' -g '*.md' -g '*.org' -e "${pattern}" | less -R
}

# 2024-02-03 color setting for WinTerminal/Alacritty
export COLORTERM=truecolor

# 2026-11-10 fzf
(( $+commands[fzf] )) && source <(fzf --zsh)
export FZF_DEFAULT_OPTS='--layout=reverse --info=inline-right'

[[ -f "$HOME/.zshrc.local" ]] && source "$HOME/.zshrc.local"
