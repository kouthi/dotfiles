# locale & editor
export LANG="ja_JP.UTF-8"
export LC_MESSAGES=C
export LC_TIME=C
export EDITOR=vim

# XDG
export XDG_CONFIG_HOME="$HOME/.config"

# 2025-08-19 grammatical modification (use zsh array)
typeset -U path
path=("$HOME/.bin" "$HOME/.cargo/bin" "$HOME/perl5/bin" $path)
path=(/usr/games /snap/bin $path)

# perl5 settings that I hate
typeset -TUx PERL5LIB perl5lib
perl5lib=("$HOME/perl5/lib/perl5" $perl5lib)
typeset -TUx PERL_LOCAL_LIB_ROOT perl_local_lib_root
perl_local_lib_root=("$HOME/perl5" $perl_local_lib_root)
export PERL_MB_OPT="--install_base \"$HOME/perl5\""
export PERL_MM_OPT="INSTALL_BASE=$HOME/perl5"

# 2024-07-04 settings for local libraries
# 2025-08-19 grammatical modification (handle empty/unset case)
LD_LIBRARY_PATH="/usr/local/lib${LD_LIBRARY_PATH:+:${LD_LIBRARY_PATH}}"
export LD_LIBRARY_PATH

# OS specific environment variables
case "${OSTYPE}" in
linux*)
    # 2023-07-25 settings for fcitx-mozc
    export GTK_IM_MODULE=fcitx
    export QT_IM_MODULE=fcitx
    export XMODIFIERS=@im=fcitx
    export DefaultIMModule=fcitx
    # 2024-01-23 X410 setting (in the case /etc/resolv.conf is not correct)
    if [ "${NAME:0:1}" = "L" ]; then
        export DISPLAY=$(ip route | awk '/default/ {print $3; exit}'):0.0
    fi
    # 2026-11-13 graphics settings for chromium
    export GALLIUM_DRIVER=d3d12
    ;;
esac
