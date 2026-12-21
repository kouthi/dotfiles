# dotfiles

Personal dotfiles for macOS and Linux (including WSL), managed with [GNU Stow](https://www.gnu.org/software/stow/) (since 2024-07-04).

## Quick Start

Clone the repository into `~/.dotfiles`, preview the symlinks with a dry run, and apply them to `$HOME`:

```sh
git clone git@github.com:kouthi/dotfiles.git ~/.dotfiles
cd ~/.dotfiles
stow -n -v .
stow .
```

- Re-stow after updates: `stow -R .`
- Remove symlinks: `stow -D .`
- GNU Stow ignores `.git` and `README.md` by default.

## Contents

### Shell & Git

| Path         | Description                                                                                                                                              |
|--------------|----------------------------------------------------------------------------------------------------------------------------------------------------------|
| `.zshenv`    | Locale, `XDG_CONFIG_HOME`, `PATH`, Perl local::lib, `LD_LIBRARY_PATH`, and Linux/WSL environment variables                                               |
| `.zshrc`     | Zsh options, history, Git branch prompt, GNU Screen prompt indicator, `fzf`, `mrg` (`ripgrep` + `cmigemo`), and Emacs profile aliases (`dmacs`, `space`) |
| `.gitconfig` | Git defaults (`main` default branch, `autocrlf = input`, `quotepath = false`, `co` alias)                                                                |

### Emacs

| Path               | Description                                                                                           |
|--------------------|-------------------------------------------------------------------------------------------------------|
| `.config/chemacs/` | Chemacs profiles (`default`, `doom`, `spacemacs`)                                                     |
| `.config/doom/`    | Doom Emacs configuration (macOS Light/Dark theme sync, Evil, DDSKK, Migemo + Orderless, Org, Copilot) |
| `.spacemacs`       | Spacemacs configuration                                                                               |
| `.skk`             | DDSKK configuration and extra dictionary paths                                                        |

### Editors & Terminals

| Path                                                     | Description                                                                             |
|----------------------------------------------------------|-----------------------------------------------------------------------------------------|
| `.vim/`                                                  | Vim/gVim configuration (`vimrc`, `gvimrc`, `plugin/pack.vim`, `import/cellwidths/` — HackGen Console NF cell widths and `:PackSync` native package bootstrap) |
| `.config/helix/config.toml`                              | Helix editor configuration (`dracula` theme)                                            |
| `.config/ghostty/config`                                 | Ghostty terminal configuration (`HackGen Console NF`)                                   |
| `.tmux.conf`                                             | tmux configuration (`C-Space` prefix, vi mode keys, truecolor)                          |
| `.screenrc_common`, `.screenrc_macOS`, `.screenrc_linux` | GNU Screen configuration (shared and OS-specific)                                       |

### Other Tools

| Path                          | Description                       |
|-------------------------------|-----------------------------------|
| `.aspell.conf`                | Aspell language setting (`en_US`) |
| `.toprc`                      | `top` configuration               |
| `.nethackrc`                  | NetHack options                   |
| `.xcircuitrc`                 | XCircuit font settings            |
| `.claude/settings.local.json` | Claude Code local settings        |

## Prerequisites & Optional Tools

- **Required**: `git`, GNU `stow`
- **Fonts**: `HackGen Console NF` (plus `HackGen35 Console NF` and `Migu 1M` for Emacs fallback)
- **Shell & CLI**: `zsh`, `fzf`, `ripgrep` (`rg`), `cmigemo`, `aspell`
- **Editors & Multiplexers**: `emacs` (Doom Emacs / Spacemacs), `vim`, `helix`, `tmux`, `screen`, `ghostty`
- **Optional**: `node` (for `copilot.vim`)

## OS-Specific & Post-Setup Notes

- **GNU Screen**: Symlink the OS-specific file to `~/.screenrc`:
  - macOS: `ln -s ~/.screenrc_macOS ~/.screenrc`
  - Linux: `ln -s ~/.screenrc_linux ~/.screenrc`
- **Emacs profiles**: Install Doom Emacs and/or Spacemacs into `~/.config/chemacs/doom-emacs` and `~/.config/chemacs/spacemacs` (matching `.config/chemacs/profiles.el` and the `dmacs` / `space` aliases in `.zshrc`). Run `doom sync` after setting up Doom Emacs. DDSKK expects extra dictionaries under `skk-get-jisyo/`.
- **Vim packages & Windows setup**:
  - Run `:PackSync` inside Vim (or `vim --not-a-term +PackSync +qall`) to clone native packages (including the `Apprentice` colorscheme) into `pack/` and generate help tags. Expect `E185: Cannot find color scheme 'apprentice'` on the initial launch before `:PackSync` completes. Run `:PackUpdate` to pull updates. Backup and swap directories are created automatically under `$MYVIMDIR/{backup,swap}`.
  - On Windows, remove any `~/_vimrc` and `~/_gvimrc` so Vim reads `~/vimfiles/{vimrc,gvimrc}`, then create a Directory Junction (no admin rights required):
    ```powershell
    New-Item -ItemType Junction -Path "$HOME\vimfiles" -Target "$HOME\dotfiles\.vim"
    ```
- **macOS vs. Linux / WSL**:
  - `cmigemo` dictionary paths are selected per OS (`/opt/homebrew/share/migemo/utf-8/migemo-dict` on macOS, `/usr/share/cmigemo/utf-8/migemo-dict` on Linux).
  - `.zshenv` sets Linux/WSL-specific variables (`fcitx` IME variables, `DISPLAY`, `GALLIUM_DRIVER=d3d12`).
  - Doom Emacs automatically switches between `leuven` (light) and `doom-dracula` (dark) to match macOS appearance.
