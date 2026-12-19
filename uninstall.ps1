# uninstall.ps1 - remove myterm from windows and put your old profile back.
#
# usage:  myterm uninstall   (or: off)
#
# what it undoes: the myterm block in your PowerShell profiles, the clink script,
# the windows terminal color/font add-on. tools installed with winget stay,
# remove them with `winget uninstall <name>` if you want.

$home_ = if ($env:MYTERM_HOME) { $env:MYTERM_HOME } else { Join-Path $HOME '.myterm' }
$state = Join-Path $HOME '.config\myterm'

$r = Read-Host '?? remove myterm? [y/N]'
if ($r -notmatch '^(y|yes)$') { return }

# 1. take our block out of every PowerShell profile (your own lines stay)
$docs = [Environment]::GetFolderPath('MyDocuments')
foreach ($p in (Join-Path $docs 'PowerShell\Microsoft.PowerShell_profile.ps1'), (Join-Path $docs 'WindowsPowerShell\Microsoft.PowerShell_profile.ps1')) {
    if (-not (Test-Path $p)) { continue }
    $text = [IO.File]::ReadAllText($p)
    $clean = [regex]::Replace($text, '(?s)\r?\n?# >>> myterm >>>.*?# <<< myterm <<<\r?\n?', "`n").Trim()
    if ($clean) { [IO.File]::WriteAllText($p, $clean + "`n") } else { Remove-Item $p }
    Write-Host "ok cleaned $p" -ForegroundColor Green
}

# 2. clink (cmd)
if (Get-Command clink -ErrorAction SilentlyContinue) {
    clink installscripts --remove (Join-Path $home_ 'shells\cmd') 2>$null | Out-Null
    Write-Host 'ok removed the cmd (clink) setup' -ForegroundColor Green
}

# 3. windows terminal add-on (scheme + font). your settings.json was never touched.
Remove-Item (Join-Path $env:LOCALAPPDATA 'Microsoft\Windows Terminal\Fragments\MyTerm') -Recurse -Force -ErrorAction SilentlyContinue
Write-Host 'ok removed the windows terminal add-on' -ForegroundColor Green

# 4. settings and the repo
$r = Read-Host "?? also delete your settings (name, notes, art) in $state? [y/N]"
if ($r -match '^(y|yes)$') { Remove-Item $state -Recurse -Force -ErrorAction SilentlyContinue }
Set-Location $HOME
Remove-Item $home_ -Recurse -Force -ErrorAction SilentlyContinue
Write-Host 'ok myterm is gone. open a new terminal. thanks for trying it!' -ForegroundColor Green
