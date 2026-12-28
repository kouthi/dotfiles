# General Settings
if (Get-Command Set-PSReadLineOption -ErrorAction SilentlyContinue) {
    Set-PSReadLineOption -EditMode Emacs
}

# https://github.com/PowerShell/PowerShell/issues/7233
if ($IsWindows) {
    [Console]::InputEncoding = [Console]::OutputEncoding = [System.Text.UTF8Encoding]::new()
}

# initialize oh-my-posh (zash theme)
if (Get-Command oh-my-posh -ErrorAction SilentlyContinue) {
    oh-my-posh init pwsh --config 'zash' | Invoke-Expression
}
