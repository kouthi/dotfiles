# dotfiles

Personal dotfiles for macOS and Linux (including WSL), managed with [GNU Stow](https://www.gnu.org/software/stow/) (since 2024-07-04), plus shared Vim/gVim (`.vim/`) and PowerShell 7 (`.config/powershell/`) configuration for Windows.

## Setup (Linux / macOS)

Assumes a clean environment. Clone the repository into `~/.dotfiles`, preview the symlinks with a dry run, and apply them to `$HOME`:

```sh
git clone git@github.com:kouthi/dotfiles.git ~/.dotfiles
cd ~/.dotfiles
stow -n -v .
stow .
```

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
   New-Item -ItemType Junction -Path "$HOME\vimfiles" -Target "$HOME\dotfiles\.vim"
   ```
3. Launch gVim and run `:PackSync`. Expect `E185: Cannot find color scheme 'apprentice'` on the very first launch before `:PackSync` completes; Apprentice is applied automatically once `:PackSync` finishes.

## Contents

### Shell & Git

| Path                           | Description                                                                                                                                              |
|--------------------------------|----------------------------------------------------------------------------------------------------------------------------------------------------------|
| `.zshenv`                      | Locale, `XDG_CONFIG_HOME`, `PATH`, Perl local::lib, `LD_LIBRARY_PATH`, and Linux/WSL environment variables                                               |
| `.zshrc`                       | Zsh options, history, Git branch prompt, GNU Screen prompt indicator, `fzf`, `mrg` (`ripgrep` + `cmigemo`), and Emacs profile aliases (`dmacs`, `space`) |
| `.config/powershell/profile.ps1` | PowerShell 7 profile (Emacs PSReadLine mode, UTF-8 console encoding on Windows, Oh My Posh `zash` theme)                                                 |
| `.gitconfig`                   | Git defaults (`main` default branch, `autocrlf = input`, `quotepath = false`, `co` alias)                                                                |

### Emacs

| Path               | Description                                                                                           |
|--------------------|-------------------------------------------------------------------------------------------------------|
| `.config/chemacs/` | Chemacs profiles (`default`, `doom`, `spacemacs`)                                                     |
| `.config/doom/`    | Doom Emacs configuration (macOS Light/Dark theme sync, Evil, DDSKK, Migemo + Orderless, Org, Copilot) |
| `.spacemacs`       | Spacemacs configuration                                                                               |
| `.skk`             | DDSKK configuration and extra dictionary paths                                                        |

### Editors & Terminals

| Path                                                     | Description                                                                                                                                                           |
|----------------------------------------------------------|-----------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| `.vim/`                                                  | Vim/gVim configuration (`vimrc`, `gvimrc`, `plugin/pack.vim`, `import/cellwidths/` — HackGen Console NF cell widths and async `:PackSync`/`:PackUpdate` with pruning) |
| `.config/helix/config.toml`                              | Helix editor configuration (`dracula` theme)                                                                                                                          |
| `.config/ghostty/config`                                 | Ghostty terminal configuration (`HackGen Console NF`)                                                                                                                 |
| `.tmux.conf`                                             | tmux configuration (`C-Space` prefix, vi mode keys, truecolor)                                                                                                        |
| `.screenrc_common`, `.screenrc_macOS`, `.screenrc_linux` | GNU Screen configuration (shared and OS-specific)                                                                                                                     |

### Other Tools

| Path           | Description                       |
|----------------|-----------------------------------|
| `.aspell.conf` | Aspell language setting (`en_US`) |
| `.toprc`       | `top` configuration               |
| `.nethackrc`   | NetHack options                   |
| `.xcircuitrc`  | XCircuit font settings            |

## Prerequisites & Optional Tools

- **Linux / macOS**: `git`, GNU `stow`
- **Windows**: `git`, PowerShell 7 (`pwsh`), gVim **9.0.0189+**
- **Fonts**: `HackGen Console NF` (plus `HackGen35 Console NF` and `Migu 1M` for Emacs fallback)
- **Shell & CLI**: `zsh`, `fzf`, `ripgrep` (`rg`), `cmigemo`, `aspell`
- **Editors & Multiplexers**: `emacs` (Doom Emacs / Spacemacs), `vim` / `gvim` **9.0.0189+** (required for `gvimrc`'s `vim9script` / `setcellwidths()` and `copilot.vim`'s Vim 9.0.0185+ requirement), `helix`, `tmux`, `screen`, `ghostty`
- **Optional**: `node` (for `copilot.vim`), `oh-my-posh` (for the PowerShell prompt theme)

## OS-Specific & Post-Setup Notes

- **GNU Screen**: Symlink the OS-specific file to `~/.screenrc`:
  - macOS: `ln -s ~/.screenrc_macOS ~/.screenrc`
  - Linux: `ln -s ~/.screenrc_linux ~/.screenrc`
- **Emacs profiles**: Install Doom Emacs and/or Spacemacs into `~/.config/chemacs/doom-emacs` and `~/.config/chemacs/spacemacs` (matching `.config/chemacs/profiles.el` and the `dmacs` / `space` aliases in `.zshrc`). Run `doom sync` after setting up Doom Emacs. DDSKK expects extra dictionaries under `skk-get-jisyo/`.
- **Vim packages & runtime directories**:
  - `:PackSync` and `:PackUpdate` run asynchronously (using Vim `+job` support) to clone/update native packages into `pack/` and generate help tags. Append `!` (`:PackSync!` / `:PackUpdate!`) to wait synchronously for CLI usage such as `vim --not-a-term +PackSync! +qall`.
  - Any package under `pack/*/start/` that is not in the enabled declaration list is automatically removed during `:PackSync` / `:PackUpdate`.
  - `copilot.vim` is only installed when Vim 9.0.0185+ and `node` are available; run `:Copilot setup` on first use.
  - Backup and swap directories are created automatically under `~/.vim/{backup,swap}` (Linux/macOS) or `~/vimfiles/{backup,swap}` (Windows).
- **PowerShell 7**:
  - `.config/powershell/profile.ps1` is deployed directly to `~/.config/powershell/profile.ps1` by `stow .` on Linux/macOS and dot-sourced via `$PROFILE.CurrentUserAllHosts` on Windows (keeping `Documents\PowerShell\Modules` outside the repo and avoiding OneDrive Junction issues).
  - `oh-my-posh` (`zash` theme) is initialized automatically when installed; machine-local Windows settings can be placed in `$PROFILE.CurrentUserCurrentHost` (`Microsoft.PowerShell_profile.ps1`).
- **macOS vs. Linux / WSL**:
  - `cmigemo` dictionary paths are selected per OS (`/opt/homebrew/share/migemo/utf-8/migemo-dict` on macOS, `/usr/share/cmigemo/utf-8/migemo-dict` on Linux).
  - `.zshenv` sets Linux/WSL-specific variables (`fcitx` IME variables, `DISPLAY`, `GALLIUM_DRIVER=d3d12`).
  - Doom Emacs automatically switches between `leuven` (light) and `doom-dracula` (dark) to match macOS appearance.
