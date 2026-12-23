# install.ps1 - set up myterm on windows (PowerShell 7, Windows PowerShell, CMD)
#
# easy way (it asks you a few questions). paste this into PowerShell:
#   irm https://raw.githubusercontent.com/Reinhart-py/myterm/main/install.ps1 | iex
#
# pro way (no questions), from a downloaded copy:
#   .\install.ps1 -Yes -Preset full -Name Alex
#
# options:
#   -Preset minimal|recommended|full   how much to install (default: recommended)
#   -Name NAME                         name for the dashboard
#   -Yes                               accept the defaults, don't ask anything
#   -DryRun                            show what would happen, change nothing
#   -NoCmd                             skip the CMD (clink) setup
#   -Local                             use this folder instead of downloading (for devs)
#
# want zsh or fish on windows? install WSL, then run install.sh inside it.
#
# note for editors: keep this file plain ASCII (Windows PowerShell 5.1 needs that).

param(
    [ValidateSet('', 'minimal', 'recommended', 'full')][string]$Preset = '',
    [string]$Name = '',
    [ValidateSet('', 'beginner', 'pro', 'advanced')][string]$Level = '',
    [switch]$Yes,
    [switch]$DryRun,
    [switch]$NoCmd,
    [switch]$Local
)

$ErrorActionPreference = 'Continue'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$RepoUrl = if ($env:MYTERM_REPO) { $env:MYTERM_REPO } else { 'https://github.com/Reinhart-py/myterm.git' }
$ZipUrl = 'https://github.com/Reinhart-py/myterm/archive/refs/heads/main.zip'
$MyHome = Join-Path $HOME '.myterm'
$State = Join-Path $HOME '.config\myterm'
$Stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$Backup = Join-Path $State "backup\$Stamp"
$Log = Join-Path $State "logs\install-$Stamp.log"
$okList = @(); $failList = @()

function Step($t) { Write-Host "`n==> " -ForegroundColor Blue -NoNewline; Write-Host $t }
function Good($t) { Write-Host '  ok ' -ForegroundColor Green -NoNewline; Write-Host $t }
function Bad($t) { Write-Host '  !! ' -ForegroundColor Yellow -NoNewline; Write-Host $t }
function Info($t) { Write-Host "  $t" }
function Has($n) { [bool](Get-Command $n -ErrorAction SilentlyContinue) }
function Run([scriptblock]$b, $what) { if ($DryRun) { Write-Host "  [dry-run] $what" -ForegroundColor DarkGray } else { & $b } }
function AskChoice($q, $def) {
    if ($Yes) { return $def }
    $a = Read-Host "  ? $q [$def]"
    if ($a) { $a } else { $def }
}
# after winget installs something, this window doesn't see it until PATH is re-read
function RefreshPath {
    $env:PATH = [Environment]::GetEnvironmentVariable('PATH', 'Machine') + ';' + [Environment]::GetEnvironmentVariable('PATH', 'User') + ";$HOME\.local\bin"
}

Clear-Host
Write-Host "`n  myterm installer for windows" -ForegroundColor White
Write-Host "  powershell 7, windows powershell and cmd - same look everywhere`n" -ForegroundColor DarkGray

# --- 1. questions ------------------------------------------------------------
if (-not $Preset) {
    Step 'how much do you want?'
    Info '1) minimal      prompt, smart cd, fuzzy menus'
    Info '2) recommended  + nicer ls/cat, file search, nerd font, cmd support  (best for most people)'
    Info '3) full         + neovim, lazygit, github cli, python, 7-zip'
    $Preset = switch (AskChoice 'pick 1, 2 or 3' '2') { '1' { 'minimal' } '3' { 'full' } default { 'recommended' } }
}
if (-not $Name) { $Name = AskChoice 'your name for the dashboard' $env:USERNAME }
if (-not $Level) {
    Write-Host '  how much do you know already?'
    Write-Host '    1) beginner  explains what is happening and asks first (default)'
    Write-Host '    2) pro       short messages, answers the easy questions for you'
    Write-Host '    3) advanced  quiet. details only when you ask (--help, learn)'
    $Level = switch (AskChoice 'pick 1, 2 or 3' '1') { { $_ -in '2', 'pro' } { 'pro' } { $_ -in '3', 'advanced' } { 'advanced' } default { 'beginner' } }
}
Info "preset: $Preset   name: $Name"
if ($DryRun) { Info 'dry run: nothing will be changed.' }
if (-not $DryRun) { New-Item -ItemType Directory -Force (Split-Path $Log), $Backup | Out-Null; Start-Transcript -Path $Log -Append | Out-Null }

# --- 2. can powershell load profiles at all? ------------------------------------
$pol = Get-ExecutionPolicy -Scope CurrentUser
if ($pol -in 'Restricted', 'Undefined' -and (Get-ExecutionPolicy) -eq 'Restricted') {
    Step 'powershell script permission'
    Info "windows currently blocks profile scripts, so myterm couldn't load."
    Info "'RemoteSigned' for your user lets your own scripts run, downloaded ones still need to be signed."
    if ($Yes -or (AskChoice 'allow it for your user? (y/n)' 'y') -eq 'y') {
        Run { Set-ExecutionPolicy RemoteSigned -Scope CurrentUser -Force } 'Set-ExecutionPolicy RemoteSigned -Scope CurrentUser'
        Good 'done'
    } else { Bad 'skipped. myterm will only load after you allow scripts.' }
}

# --- 3. tools ----------------------------------------------------------------
# command name = winget id | scoop name
$tools = [ordered]@{
    git = 'Git.Git|git'; starship = 'Starship.Starship|starship'; fzf = 'junegunn.fzf|fzf'; zoxide = 'ajeetdsouza.zoxide|zoxide'
}
function AddTools($more) { foreach ($k in $more.Keys) { $tools[$k] = $more[$k] } }
if ($Preset -ne 'minimal') {
    AddTools ([ordered]@{ eza = 'eza-community.eza|eza'; bat = 'sharkdp.bat|bat'; rg = 'BurntSushi.ripgrep.MSVC|ripgrep'; fd = 'sharkdp.fd|fd'
        fastfetch = 'Fastfetch-cli.Fastfetch|fastfetch'; pwsh = 'Microsoft.PowerShell|pwsh' })
    if (-not $NoCmd) { $tools['clink'] = 'chrisant996.Clink|clink' }
}
if ($Preset -eq 'full') {
    AddTools ([ordered]@{ nvim = 'Neovim.Neovim|neovim'; lazygit = 'JesseDuffield.lazygit|lazygit'; gh = 'GitHub.cli|gh'
        '7z' = '7zip.7zip|7zip'; python = 'Python.Python.3.12|python' })
}

Step "installing tools ($Preset)"
$useWinget = Has winget; $useScoop = (-not $useWinget) -and (Has scoop)
if (-not $useWinget -and -not $useScoop) {
    Bad "no winget or scoop found. get 'App Installer' from the Microsoft Store (that's winget), then run this again."
}
foreach ($cmd in $tools.Keys) {
    $id, $scoopName = $tools[$cmd] -split '\|'
    if ((Has $cmd) -or ($cmd -eq 'clink' -and (Test-Path "${env:ProgramFiles(x86)}\clink\clink.bat"))) { Write-Host "  = $cmd" -ForegroundColor DarkGray; $okList += $cmd; continue }
    $done = $false
    if ($DryRun) { Write-Host "  [dry-run] install $id" -ForegroundColor DarkGray; continue }
    if ($useWinget) { winget install --id $id -e --silent --accept-source-agreements --accept-package-agreements | Out-Null; $done = $LASTEXITCODE -eq 0 -or $LASTEXITCODE -eq -1978335189 }
    elseif ($useScoop) { scoop install $scoopName | Out-Null; $done = $? }
    if ($done) { Write-Host "  + $cmd" -ForegroundColor Green; $okList += $cmd } else { Write-Host "  x $cmd" -ForegroundColor Yellow; $failList += $cmd }
}
RefreshPath
# clink installs into program files without always touching PATH
if (-not (Has clink) -and (Test-Path "${env:ProgramFiles(x86)}\clink\clink.bat")) { $env:PATH += ";${env:ProgramFiles(x86)}\clink" }

# PSReadLine 2.2+ gives the grey suggestions. windows powershell ships an old one.
if ((Get-Module -ListAvailable PSReadLine | Sort-Object Version -Descending | Select-Object -First 1).Version -lt [version]'2.2.0') {
    Run { Install-Module PSReadLine -Scope CurrentUser -Force -SkipPublisherCheck -AllowClobber -ErrorAction SilentlyContinue } 'Install-Module PSReadLine'
    Good 'psreadline updated (suggestions as you type)'
}

# windows 10 opens powershell in the old console window, which can't show the art and looks
# plain. windows terminal fixes all of that (windows 11 has it built in).
$wt = Test-Path (Join-Path $env:LOCALAPPDATA 'Microsoft\WindowsApps\wt.exe')
if (-not $wt -and (Has winget)) {
    Step 'windows terminal (tabs, colors, icons, the full look)'
    $ans = if ($Yes) { 'y' } else { Read-Host '  ? install windows terminal? it makes everything look right [Y/n]' }
    if ($ans -notmatch '^(n|no)$') {
        Run { winget install --id Microsoft.WindowsTerminal -e --silent --accept-source-agreements --accept-package-agreements | Out-Null } 'winget install Microsoft.WindowsTerminal'
        if (Test-Path (Join-Path $env:LOCALAPPDATA 'Microsoft\WindowsApps\wt.exe')) { Good "windows terminal installed. from now on open 'Terminal' from the start menu." } else { Bad 'could not install it. get "Windows Terminal" from the Microsoft Store.' }
    }
}

# --- 4. get myterm ---------------------------------------------------------------
Step 'getting myterm'
if ($Local) {
    $MyHome = $PSScriptRoot; Good "using your local copy: $MyHome"
} elseif (Test-Path (Join-Path $MyHome '.git')) {
    Run { git -C $MyHome pull --ff-only -q } 'git pull'; Good "updated $MyHome"
} elseif (Has git) {
    if (Test-Path $MyHome) { Run { Move-Item $MyHome (Join-Path $Backup 'myterm-old') } 'move old copy to backup' }
    Run { git clone --depth 1 -q $RepoUrl $MyHome } "git clone $RepoUrl"; Good "downloaded to $MyHome"
} else {
    Run {
        $zip = Join-Path $env:TEMP 'myterm.zip'
        Invoke-WebRequest $ZipUrl -OutFile $zip -UseBasicParsing
        Expand-Archive $zip $env:TEMP -Force
        Move-Item (Join-Path $env:TEMP 'myterm-main') $MyHome -Force
        Remove-Item $zip
    } 'download zip'
    Good "downloaded to $MyHome (no git, so 'myterm update' won't work until you install git and reinstall)"
}
if ($DryRun) { Step 'dry run finished'; return }
$env:MYTERM_HOME = $MyHome

# load myterm's functions (prompt builder, fonts, colors) without starting it
$env:MYTERM_LIBONLY = '1'; . (Join-Path $MyHome 'shells\pwsh\profile.ps1'); Remove-Item Env:MYTERM_LIBONLY

# --- 5. settings ---------------------------------------------------------------
Step 'saving your settings'
[IO.File]::WriteAllText((Join-Path $State 'name'), $Name)
[IO.File]::WriteAllText((Join-Path $State 'level'), $Level)
if (-not (Test-Path (Join-Path $State 'theme'))) { [IO.File]::WriteAllText((Join-Path $State 'theme'), 'myterm') }
PromptBuild
Good 'name, prompt, theme'

if ($Preset -ne 'minimal' -and -not (Test-Path (Join-Path $State 'font'))) {
    Step 'nerd font (so icons show up)'
    font Meslo
}
WriteFragment
Good "windows terminal: added the 'MyTerm' colors + font to your PowerShell and CMD tabs"
$fam = Get-Content (Join-Path $State 'font') -ErrorAction SilentlyContinue | Select-Object -First 1
if ($fam -and -not $DryRun) { FixWtFont $fam }

# --- 6. hook into PowerShell profiles (both 7 and 5.1) --------------------------------
Step 'powershell profiles'
$block = "# >>> myterm >>>`r`n`$env:MYTERM_HOME = '$MyHome'`r`n. (Join-Path `$env:MYTERM_HOME 'shells\pwsh\profile.ps1')`r`n# <<< myterm <<<"
$docs = [Environment]::GetFolderPath('MyDocuments')
foreach ($p in (Join-Path $docs 'PowerShell\Microsoft.PowerShell_profile.ps1'), (Join-Path $docs 'WindowsPowerShell\Microsoft.PowerShell_profile.ps1')) {
    New-Item -ItemType Directory -Force (Split-Path $p) | Out-Null
    $text = ''
    if (Test-Path $p) {
        Copy-Item $p (Join-Path $Backup ((Split-Path (Split-Path $p) -Leaf) + '-profile.ps1'))
        $text = [IO.File]::ReadAllText($p)
        $text = [regex]::Replace($text, '(?s)# >>> myterm >>>.*?# <<< myterm <<<', '').Trim()
    }
    [IO.File]::WriteAllText($p, ($block + "`r`n`r`n" + $text).Trim() + "`r`n")
    Good $p
}

# --- 7. cmd ------------------------------------------------------------------------
if (-not $NoCmd -and (Has clink)) {
    Step 'cmd (clink)'
    clink installscripts (Join-Path $MyHome 'shells\cmd') | Out-Null
    $auto = (clink autorun show 2>$null) -join ' '
    if ($auto -notmatch 'clink') {
        if ($Yes -or (AskChoice 'start clink automatically in every cmd window? (y/n)' 'y') -eq 'y') { clink autorun install -- --quiet | Out-Null }
    }
    Good 'cmd has the prompt, aliases and myterm commands now'
}

# --- 8. summary ----------------------------------------------------------------------
if (-not $DryRun) { Stop-Transcript | Out-Null }
Step 'all done'
if ($okList) { Info "ready: $($okList -join ' ')" }
if ($failList) { Bad "couldn't install: $($failList -join ' '). everything still works, try 'winget install <name>' later." }
Info "backup of your old profiles: $Backup"
Info "install log: $Log"
Write-Host "`n  next: close this window and open a new Windows Terminal tab." -ForegroundColor White
Write-Host "  then type 'myterm' for the menu, or press alt+m.`n" -ForegroundColor White
