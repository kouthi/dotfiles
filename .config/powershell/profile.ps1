# General Settings
if (Get-Command Set-PSReadLineOption -ErrorAction SilentlyContinue) {
    Set-PSReadLineOption -EditMode Emacs
}

# 2026-12-04 commented out. unusual behavior is observed.
### If (-Not (Test-Path Variable:PSise)) {  # Only run this in the console and not in the ISE
###     Import-Module Get-ChildItemColor
###     Set-Alias ls Get-ChildItemColorFormatWide -option AllScope
###     $GetChildItemColorExtensions['OfficeList'] = @(
###         ".docx",
###         ".pdf",
###         ".pptx",
###         ".xlsx"
###     )
###     ForEach ($Extension in $GetChildItemColorExtensions['OfficeList']) {
###         $GetChildItemColorTable.File.Add($Extension, "Green")
###     }
### }

# https://github.com/PowerShell/PowerShell/issues/7233
if ($IsWindows) {
    [Console]::InputEncoding = [Console]::OutputEncoding = [System.Text.UTF8Encoding]::new()
}

# initialize oh-my-posh
# 2026-12-09 change to zash theme, because zash is the most clear and readable one for me!
if (Get-Command oh-my-posh -ErrorAction SilentlyContinue) {
    oh-my-posh init pwsh --config 'zash' | Invoke-Expression
}
