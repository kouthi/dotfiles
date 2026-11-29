# env
export LANG="ja_JP.UTF-8"
export LC_MESSAGES=C
export LC_TIME=C
export DATE=`date +%F`
export EDITOR=vim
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
    st=$(git status 2>/dev/null)
    case "$st" in
        *"nothing to commit"*)    color=${fg[green]} ;;
        *"Untracked files"*)      color=${fg[red]} ;;
        *"Changes to be commit"*) color=${fg[blue]} ;;
        *)                        color=${fg[yellow]} ;;
    esac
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
# perl5 settings that I hate
export PERL5LIB="$HOME/perl5/lib/perl5${PERL5LIB:+:${PERL5LIB}}"
export PERL_LOCAL_LIB_ROOT="$HOME/perl5${PERL_LOCAL_LIB_ROOT:+:${PERL_LOCAL_LIB_ROOT}}"
export PERL_MB_OPT="--install_base \"$HOME/perl5\""
export PERL_MM_OPT="INSTALL_BASE=$HOME/perl5"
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
    ;;
linux*)
    alias ls="ls --color"
    MIGEMO_DICT="/usr/share/cmigemo/utf-8/migemo-dict"
    # 2024-01-23 X410 setting (in the case /etc/resolv.conf is not correct)
    if [ "${NAME:0:1}" = "L" ]; then
        export DISPLAY=$(ip route | awk '/default/ {print $3; exit}'):0.0
    fi
    # 2026-11-13 graphics settings for chromium
    export GALLIUM_DRIVER=d3d12
    ;;
esac

# 2017-09-27 setup for geant4
if [ -d $HOME/g4home ]; then
	g4init() {
		G4HOME=${HOME}/g4home/version/geant4
		cd ${G4HOME}/bin ; source geant4.sh ; cd -
	}
fi

# 2022-02-08 chemacs aliases
alias space="emacs --init-directory $HOME/.config/chemacs/spacemacs"
alias dmacs="emacs --init-directory $HOME/.config/chemacs/doom"

# 2022-09-29 ripgrep with cmigemo
# 2023-05-08 strict files to text documents
mrg() {
    if [[ -z "${MIGEMO_DICT}" ]]; then
        echo "mrg: unsupported OS: ${OSTYPE}" >&2
        return 1
    fi
    cmigemo -q -d "${MIGEMO_DICT}" -w "$1" | xargs rg -p -g '*.txt' -g '*.md' -g '*.org' | less -R
    # cmigemo -q -d /usr/share/cmigemo/utf-8/migemo-dict -w $1 | xargs rg --glob '!*.html' --glob '!*.css'
}

# 2024-02-03 color setting for WinTerminal/Alacritty
export COLORTERM=truecolor

# 2026-11-10 fzf
(( $+commands[fzf] )) && source <(fzf --zsh)
