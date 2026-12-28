# locale & editor
export LANG="ja_JP.UTF-8"
export LC_MESSAGES=C
export LC_TIME=C
export EDITOR=vim

# XDG
export XDG_CONFIG_HOME="$HOME/.config"

typeset -U path
path=(
    "$HOME/.local/bin"
    "$HOME/.bin"
    "$HOME/.cargo/bin"
    /usr/games
    /snap/bin
    $path
)

# perl5 settings that I hate
if [[ -d "$HOME/perl5" ]]; then
    path=("$HOME/perl5/bin" $path)
    typeset -TUx PERL5LIB perl5lib
    perl5lib=("$HOME/perl5/lib/perl5" $perl5lib)
    typeset -TUx PERL_LOCAL_LIB_ROOT perl_local_lib_root
    perl_local_lib_root=("$HOME/perl5" $perl_local_lib_root)
    export PERL_MB_OPT="--install_base \"$HOME/perl5\""
    export PERL_MM_OPT="INSTALL_BASE=$HOME/perl5"
fi

# settings for local libraries
LD_LIBRARY_PATH="/usr/local/lib${LD_LIBRARY_PATH:+:${LD_LIBRARY_PATH}}"
export LD_LIBRARY_PATH

# OS specific environment variables
case "${OSTYPE}" in
linux*)
    # settings for fcitx-mozc
    export GTK_IM_MODULE=fcitx
    export QT_IM_MODULE=fcitx
    export XMODIFIERS=@im=fcitx
    export DefaultIMModule=fcitx
    # graphics settings for chromium on WSLg
    if [[ -n "${WSL_DISTRO_NAME:-}${WSLENV:-}" ]]; then
        export GALLIUM_DRIVER=d3d12
    fi
    ;;
esac

[[ -f "$HOME/.zshenv.local" ]] && source "$HOME/.zshenv.local"
