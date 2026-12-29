# dotfiles

Personal dotfiles for macOS and Linux (including WSL), managed with [GNU Stow](https://www.gnu.org/software/stow/) (since 2024-07-04), plus shared Vim/gVim (`.config/vim/`) and PowerShell 7 (`.config/powershell/`) configuration for Windows.

## Setup (Linux / macOS)

Assumes a clean environment. Clone the repository into `~/.dotfiles`, preview the symlinks with a dry run, and apply them to `$HOME`:

```sh
git clone git@github.com:kouthi/dotfiles.git ~/.dotfiles
cd ~/.dotfiles
mkdir -p ~/.config
stow -n -v .
stow .
```

- `mkdir -p ~/.config` keeps `~/.config` a real directory. Without it, Stow links the whole directory into this repository, and other tools would write their files (including credentials) here.
- Re-stow after updates: `stow -R .`
- Remove symlinks: `stow -D .`
- `.stow-local-ignore` excludes `.git`, `.gitignore`, `.gitmodules`, `.gitattributes`, `.stow-local-ignore`, `README.*`, `LICENSE.*`, and `COPYING`.
- Bootstrap Vim packages by running `:PackSync` inside Vim (or `vim --not-a-term +PackSync! +qall` for non-interactive sync).

## Setup (Windows)

Windows setup covers **PowerShell 7 (`pwsh`)** and **gVim** with no admin rights required.

1. Clone the repository into `$HOME\dotfiles`:
   ```powershell
   git clone git@github.com:kouthi/dotfiles.git "$HOME\dotfiles"
   ```

### PowerShell 7

1. If `Get-ExecutionPolicy` is `Restricted` on a fresh machine, allow local scripts for the current user:
   ```powershell
   Set-ExecutionPolicy -Scope CurrentUser RemoteSigned
   ```
2. Create a 1-line loader at `$PROFILE.CurrentUserAllHosts` (dynamically resolves `Documents\PowerShell\profile.ps1` even under OneDrive Known Folder Move):
   ```powershell
   $profilePath = $PROFILE.CurrentUserAllHosts
   New-Item -ItemType Directory -Force -Path (Split-Path $profilePath) | Out-Null
   Set-Content -Path $profilePath -Encoding utf8NoBOM -Value '. "$HOME\dotfiles\.config\powershell\profile.ps1"'
   ```
3. If migrating an existing `Microsoft.PowerShell_profile.ps1`, remove its duplicated contents to avoid running twice; `$PROFILE.CurrentUserCurrentHost` (`Microsoft.PowerShell_profile.ps1`) remains available for machine-local overrides.

### gVim

1. Remove any `~/_vimrc` and `~/_gvimrc` so gVim reads `~/vimfiles/{vimrc,gvimrc}`.
2. Create the Directory Junction:
   ```powershell
   New-Item -ItemType Junction -Path "$HOME\vimfiles" -Target "$HOME\dotfiles\.config\vim"
   ```
3. Launch gVim and run `:PackSync`. Expect `E185: Cannot find color scheme 'apprentice'` on the very first launch before `:PackSync` completes; Apprentice is applied automatically once `:PackSync` finishes.

### Git

Git for Windows natively reads `$HOME\.config\git\config` when `$HOME\.gitconfig` is absent (or you can include `~/dotfiles/.config/git/config` from a machine-local `$HOME\.gitconfig`).

## Contents

### Shell & Git

| Path                             | Description                                                                                                                                                                  |
|----------------------------------|------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| `.zshenv`                        | Locale, `XDG_CONFIG_HOME`, `PATH`, conditional Perl local::lib, `LD_LIBRARY_PATH`, Linux/WSL environment variables, and `~/.zshenv.local` hook                               |
| `.zshrc`                         | Zsh options, history, Git branch prompt (`--porcelain`), GNU Screen indicator, `fzf`, `mrg` (`ripgrep` + `cmigemo`), Emacs aliases (`dmacs`, `space`, `vmacs`), local hook   |
| `.config/powershell/profile.ps1` | PowerShell 7 profile (Emacs PSReadLine mode, UTF-8 console encoding on Windows, Oh My Posh `zash` theme)                                                                     |
| `.config/git/config`             | Git defaults (`main` default branch, `autocrlf = input`, `quotepath = false`, `co` alias, `config.local` include)                                                            |

### Emacs

| Path                    | Description                                                                                                                                              |
|-------------------------|----------------------------------------------------------------------------------------------------------------------------------------------------------|
| `.config/emacs-common/` | Pure-Elisp shared modules (`my-core`, `my-ui`, `my-evil`, `my-japanese`, `my-spell`, `my-org`, `my-markdown`, `my-copilot`) reused across all profiles   |
| `.config/doom/`         | Doom Emacs configuration (macOS Light/Dark theme sync, Vertico dotfile hiding, Migemo + Orderless, Spotlight search, Org, Copilot)                       |
| `.spacemacs`            | Spacemacs configuration                                                                                                                                  |
| `.skk`                  | DDSKK configuration reading dictionaries from `~/.local/share/skk/` (`$XDG_DATA_HOME/skk/`)                                                              |

### Editors & Terminals

| Path                                                     | Description                                                                                                                                                                       |
|----------------------------------------------------------|-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| `.config/vim/`                                           | Vim/gVim configuration (`vimrc`, `gvimrc`, `vim9script` parallel async `plugin/pack.vim`, `import/cellwidths/` — HackGen Console NF cell widths)                                  |
| `.config/helix/config.toml`                              | Helix editor configuration (`dracula` theme)                                                                                                                                      |
| `.config/ghostty/config`                                 | Ghostty terminal configuration (`HackGen Console NF`)                                                                                                                             |
| `.config/tmux/tmux.conf`                                 | tmux configuration (`C-Space` prefix, vi mode keys, truecolor, `local.conf` hook)                                                                                                 |
| `.screenrc_common`, `.screenrc_macOS`, `.screenrc_linux` | GNU Screen configuration (shared and OS-specific)                                                                                                                                 |

### Other Tools

| Path                   | Description                       |
|------------------------|-----------------------------------|
| `.aspell.conf`         | Aspell language setting (`en_US`) |
| `.config/procps/toprc` | `top` configuration               |
| `.nethackrc`           | NetHack options                   |
| `.xcircuitrc`          | XCircuit font settings            |

## Prerequisites & Optional Tools

- **Linux / macOS**: `git`, GNU `stow`
- **Windows**: `git`, PowerShell 7 (`pwsh`), gVim **9.0.0189+**
- **Fonts**: `HackGen Console NF` (plus `HackGen35 Console NF` and `Migu 1M` for Emacs fallback)
- **Shell & CLI**: `zsh`, `fzf`, `ripgrep` (`rg`), `cmigemo`, `aspell`
- **Editors & Multiplexers**: `emacs` **29.1+** (for `--init-directory`), `vim` / `gvim` **9.1.0327+** on Linux/macOS (native `~/.config/vim/` XDG support) or gVim **9.0.0189+** on Windows (required for `gvimrc`'s `vim9script` / `setcellwidths()` and `copilot.vim`'s Vim 9.0.0185+ requirement), `helix`, `tmux` **3.1+** (native `~/.config/tmux/tmux.conf`), `screen`, `ghostty`
- **Optional**: `node` (for `copilot.vim`), `oh-my-posh` (for the PowerShell prompt theme)

## OS-Specific & Post-Setup Notes

- **GNU Screen**: Symlink the OS-specific file to `~/.screenrc`:
  - macOS: `ln -s ~/.screenrc_macOS ~/.screenrc`
  - Linux: `ln -s ~/.screenrc_linux ~/.screenrc`
- **Emacs profiles (`--init-directory`)**: Install or maintain each Emacs profile under `~/.local/share/` (matching the aliases in `.zshrc`):
  - `~/.local/share/doom-emacs` (`dmacs` — reads `~/.config/doom/`; run `doom sync` after setup)
  - `~/.local/share/spacemacs` (`space` — reads `~/.spacemacs`)
  - `~/.local/share/vanilla` (`vmacs` — personal hands-on Emacs sandbox). Example `~/.local/share/vanilla/init.el` loading a subset of `.config/emacs-common/`:
    ```elisp
    ;;; -*- lexical-binding: t; -*-
    (add-to-list 'load-path
                 (expand-file-name "emacs-common"
                                   (or (getenv "XDG_CONFIG_HOME")
                                       (expand-file-name "~/.config"))))
    (mapc #'require '(my-core my-ui my-spell my-org my-markdown))
    (add-hook 'window-setup-hook #'my/setup-japanese-fonts)
    ```
  - **DDSKK dictionaries**: Place `SKK-JISYO.L` and optional extra dictionaries under `~/.local/share/skk/` (`$XDG_DATA_HOME/skk/`).
- **Vim packages & runtime directories**:
  - `:PackSync` and `:PackUpdate` run asynchronously in parallel (using Vim 9 `vim9script` + `+job`) to clone/update native packages into `pack/` and generate help tags. Append `!` (`:PackSync!` / `:PackUpdate!`) to wait synchronously for CLI usage such as `vim --not-a-term +PackSync! +qall`.
  - Any package under `pack/*/start/` that is not in the enabled declaration list is automatically removed during `:PackSync` / `:PackUpdate`.
  - `copilot.vim` is only installed when Vim 9.0.0185+ and `node` are available; run `:Copilot setup` on first use.
  - Backup and swap directories are created automatically under `~/.config/vim/{backup,swap}` (Linux/macOS) or `~/vimfiles/{backup,swap}` (Windows).
- **Machine-local overrides**:
  - Untracked local override hooks are loaded when present: `~/.zshenv.local`, `~/.zshrc.local`, `~/.config/git/config.local`, `~/.config/tmux/local.conf`, `~/.config/vim/local.vim`, `~/.config/emacs-common/local.el`, `~/.config/doom/local.el`, `~/.spacemacs.local.el`, and Windows `$PROFILE.CurrentUserCurrentHost` (`Microsoft.PowerShell_profile.ps1`).
- **PowerShell 7**:
  - `.config/powershell/profile.ps1` is deployed directly to `~/.config/powershell/profile.ps1` by `stow .` on Linux/macOS and dot-sourced via `$PROFILE.CurrentUserAllHosts` on Windows (keeping `Documents\PowerShell\Modules` outside the repo and avoiding OneDrive Junction issues).
  - `oh-my-posh` (`zash` theme) is initialized automatically when installed.
- **macOS vs. Linux / WSL**:
  - `cmigemo` dictionary paths are selected per OS (`/opt/homebrew/share/migemo/utf-8/migemo-dict` on macOS, `/usr/share/cmigemo/utf-8/migemo-dict` on Linux).
  - `.zshenv` sets Linux `fcitx` IME variables and guards `GALLIUM_DRIVER=d3d12` behind WSL detection (`WSL_DISTRO_NAME` / `WSLENV`).
  - Doom Emacs automatically switches between `leuven` (light) and `leuven-dark` (dark) to match macOS appearance.
