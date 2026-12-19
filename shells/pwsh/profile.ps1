# shells/pwsh/profile.ps1 - myterm for PowerShell 7 and Windows PowerShell 5.1
#
# your $PROFILE just loads this file. don't edit it here, `myterm update`
# overwrites it. put your own stuff below the myterm block in $PROFILE.
#
# note for editors: keep this file plain ASCII. Windows PowerShell 5.1 reads
# files without a BOM as ANSI, so symbols are written as [char]0x... codes.

$ErrorActionPreference = 'Continue'
if (-not $env:MYTERM_HOME) { $env:MYTERM_HOME = Join-Path $HOME '.myterm' }
$env:MYTERM_STATE = Join-Path $HOME '.config\myterm'
$env:MYTERM_SHELL = if ($PSVersionTable.PSEdition -eq 'Core') { "pwsh $($PSVersionTable.PSVersion)" } else { "powershell $($PSVersionTable.PSVersion.Major).$($PSVersionTable.PSVersion.Minor)" }
New-Item -ItemType Directory -Force -Path $env:MYTERM_STATE | Out-Null
$script:ESC = [char]27

# ===========================================================================
# helpers
# ===========================================================================
function script:Has($name) { [bool](Get-Command $name -CommandType Application -ErrorAction SilentlyContinue) }
function script:Say($t)  { Write-Host ":: " -ForegroundColor Blue -NoNewline; Write-Host $t }
function script:Ok($t)   { Write-Host "ok " -ForegroundColor Green -NoNewline; Write-Host $t }
function script:Warn($t) { Write-Host "!! " -ForegroundColor Yellow -NoNewline; Write-Host $t }
function script:Cols { try { $Host.UI.RawUI.WindowSize.Width } catch { 80 } }
function script:PreviewPos { if ((Cols) -ge 100) { 'right:55%:wrap' } else { 'down:50%:wrap' } }
function script:ReadUtf8($p) { [IO.File]::ReadAllText($p, [Text.Encoding]::UTF8) }
function script:WriteUtf8($p, $t) { [IO.File]::WriteAllText($p, $t, (New-Object Text.UTF8Encoding $false)) }

# the same fzf look as on linux/android
function script:Pick {
    if (-not (Has fzf)) { Warn "this needs fzf. install it: winget install junegunn.fzf"; return $null }
    $input | fzf --height=80% --layout=reverse --border=rounded --info=inline `
        --color='fg:7,bg:-1,hl:4,fg+:15,bg+:8,hl+:4,prompt:4,pointer:4,marker:2,border:8,header:8,info:8' @args
}

function script:Ask($q, $def = 'n') {
    $hint = if ($def -eq 'y') { '[Y/n]' } else { '[y/N]' }
    $r = Read-Host "?? $q $hint"
    if (-not $r) { $r = $def }
    return $r -match '^(y|yes)$'
}

# ===========================================================================
# prompt style (same prompt.conf + template as linux/android)
# ===========================================================================
$script:PromptConf = Join-Path $env:MYTERM_STATE 'prompt.conf'
$script:PromptOut  = Join-Path $env:MYTERM_STATE 'starship.toml'

function script:PromptDefaults {
    "ICON=$([char]0x276F)`nFRAME_TOP=$([char]0x256D)$([char]0x2500)`nFRAME_BOT=$([char]0x2570)$([char]0x2500)`nPILL_L=\ue0b6`nPILL_R=\ue0b4`n"
}
function script:PromptGet($key) {
    $text = if (Test-Path $PromptConf) { ReadUtf8 $PromptConf } else { PromptDefaults }
    foreach ($l in $text -split "`n") { if ($l.StartsWith("$key=")) { return $l.Substring($key.Length + 1).TrimEnd("`r") } }
    foreach ($l in (PromptDefaults) -split "`n") { if ($l.StartsWith("$key=")) { return $l.Substring($key.Length + 1) } }
}
function script:PromptEscape($v) {
    $v = $v.Replace('\', '\\\\')
    foreach ($c in '$', '[', ']', '(', ')') { $v = $v.Replace($c, '\\' + $c) }
    $v
}
function script:PromptSet($key, $val) {
    if (-not (Test-Path $PromptConf)) { WriteUtf8 $PromptConf (PromptDefaults) }
    $val = $val.Replace('"', '')
    $lines = @((ReadUtf8 $PromptConf) -split "`n" | Where-Object { $_ -and -not $_.StartsWith("$key=") })
    WriteUtf8 $PromptConf (($lines + "$key=$val") -join "`n")
}
function script:PromptBuild {
    if (-not (Test-Path $PromptConf)) { WriteUtf8 $PromptConf (PromptDefaults) }
    $t = ReadUtf8 (Join-Path $env:MYTERM_HOME 'config\starship.toml.in')
    foreach ($l in (ReadUtf8 $PromptConf) -split "`n") {
        $i = $l.IndexOf('='); if ($i -lt 1) { continue }
        $t = $t.Replace('{{' + $l.Substring(0, $i) + '}}', $l.Substring($i + 1).TrimEnd("`r"))
    }
    WriteUtf8 $PromptOut $t
}
function script:PromptDone { PromptBuild; Ok "prompt updated. press enter to see it." }

function global:seticon {
    $list = Join-Path $env:MYTERM_STATE 'icons.txt'
    if (-not (Test-Path $list)) { WriteUtf8 $list ((@(0x276F, 0x279C, 0x03BB, 0x24, 0xBB, 0x25B6, 0xAA5C, 0x2740, 0x22C6) | ForEach-Object { [string][char]$_ }) -join "`n") }
    switch ($args[0]) {
        { $_ -in '-d', '--default' } { PromptSet ICON ([string][char]0x276F); PromptDone; return }
        { $_ -in '-h', '--help' } { 'seticon [symbol] | -d (default) - change the prompt arrow'; return }
        $null { $c = Get-Content $list -Encoding UTF8 | Pick --prompt='icon > '; if ($c) { PromptSet ICON (PromptEscape $c); PromptDone }; return }
        default { if (-not (Select-String -Path $list -SimpleMatch -Pattern $args[0] -Quiet)) { Add-Content $list $args[0] -Encoding UTF8 }; PromptSet ICON (PromptEscape $args[0]); PromptDone }
    }
}
function global:setframe {
    $f = @{ rounded = @(0x256D, 0x2500, 0x2570, 0x2500); square = @(0x250C, 0x2500, 0x2514, 0x2500); heavy = @(0x250F, 0x2501, 0x2517, 0x2501); double = @(0x2554, 0x2550, 0x255A, 0x2550) }
    $c = if ($args[0] -in '-d', '--default') { 'rounded' } else { 'rounded', 'square', 'heavy', 'double', 'none' | Pick --prompt='frame > ' }
    if (-not $c) { return }
    if ($c -eq 'none') { PromptSet FRAME_TOP ''; PromptSet FRAME_BOT '' }
    else { $x = $f[$c] | ForEach-Object { [string][char]$_ }; PromptSet FRAME_TOP ($x[0] + $x[1]); PromptSet FRAME_BOT ($x[2] + $x[3]) }
    PromptDone
}
function global:setpill {
    $p = [ordered]@{ rounded = '\ue0b6', '\ue0b4'; sharp = '\ue0b2', '\ue0b0'; slanted = '\ue0ba', '\ue0bc'; flames = '\ue0c2', '\ue0c0'; pixels = '\ue0c6', '\ue0c4'; square = '', '' }
    $c = if ($args[0] -in '-d', '--default') { 'rounded' } else { $p.Keys | Pick --prompt='pill shape > ' }
    if (-not $c) { return }
    PromptSet PILL_L $p[$c][0]; PromptSet PILL_R $p[$c][1]; PromptDone
}
function global:setprompt {
    if ($args[0] -eq 'reset') { WriteUtf8 $PromptConf (PromptDefaults); PromptDone; return }
    switch ('icon', 'frame', 'pill', 'reset' | Pick --prompt='change > ') {
        'icon' { seticon } 'frame' { setframe } 'pill' { setpill } 'reset' { setprompt reset }
    }
}
function global:setname { if (-not $args) { 'usage: setname <your name>'; return }; WriteUtf8 (Join-Path $env:MYTERM_STATE 'name') ($args -join ' '); Ok "hi $($args -join ' ')." }

# ===========================================================================
# colors: setstyle + windows terminal "fragment" (adds the MyTerm color
# scheme and font to windows terminal without touching your settings.json)
# ===========================================================================
function script:ThemeFile($name) {
    foreach ($d in (Join-Path $env:MYTERM_STATE 'themes'), (Join-Path $env:MYTERM_HOME 'themes')) {
        $f = Join-Path $d "$name.properties"; if (Test-Path $f) { return $f }
    }
}
function script:ThemeValues($file) {
    $h = @{}; foreach ($l in Get-Content $file) { if ($l -match '^(\w+)=(#[0-9A-Fa-f]{6})') { $h[$Matches[1]] = $Matches[2] } }; $h
}
function script:WriteFragment {
    $t = ThemeValues (ThemeFile ((Get-Content (Join-Path $env:MYTERM_STATE 'theme') -ErrorAction SilentlyContinue) | Select-Object -First 1))
    if (-not $t.Count) { $t = ThemeValues (ThemeFile 'myterm') }
    $font = Get-Content (Join-Path $env:MYTERM_STATE 'font') -ErrorAction SilentlyContinue | Select-Object -First 1
    if (-not $font) { $font = 'MesloLGM Nerd Font' }
    $names = 'black', 'red', 'green', 'yellow', 'blue', 'purple', 'cyan', 'white'
    $scheme = [ordered]@{ name = 'MyTerm'; background = $t.background; foreground = $t.foreground; cursorColor = $(if ($t.cursor) { $t.cursor } else { $t.foreground }); selectionBackground = $t.color8 }
    for ($i = 0; $i -lt 8; $i++) {
        $scheme[$names[$i]] = $t["color$i"]
        $scheme['bright' + $names[$i].Substring(0, 1).ToUpper() + $names[$i].Substring(1)] = $t["color$($i + 8)"]
    }
    # windows powershell, cmd, powershell 7 - the built-in profile ids
    $ids = '{61c54bbd-c2c6-5271-96e7-009a87ff44bf}', '{0caa0dad-35be-5f56-a8ff-afceeeaa6101}', '{574e775e-4f2a-5b96-ac1e-a2962a402336}'
    $profiles = @($ids | ForEach-Object { [ordered]@{ updates = $_; colorScheme = 'MyTerm'; font = @{ face = $font } } })
    $dir = Join-Path $env:LOCALAPPDATA 'Microsoft\Windows Terminal\Fragments\MyTerm'
    New-Item -ItemType Directory -Force -Path $dir | Out-Null
    WriteUtf8 (Join-Path $dir 'myterm.json') (@{ profiles = $profiles; schemes = @($scheme) } | ConvertTo-Json -Depth 5)
}
function global:setstyle {
    $a = $args[0]
    if ($a -in '-h', '--help') { "setstyle [name] | list | reset - pick a color theme (360+)"; return }
    $all = @(foreach ($d in (Join-Path $env:MYTERM_STATE 'themes'), (Join-Path $env:MYTERM_HOME 'themes')) { if (Test-Path $d) { Get-ChildItem $d -Filter *.properties | ForEach-Object BaseName } }) | Select-Object -Unique
    if ($a -eq 'list') { return $all }
    if ($a -in 'reset', 'default') { $a = 'myterm' }
    if (-not $a) {
        $ps = if (Has pwsh) { 'pwsh' } else { 'powershell' }
        $sw = Join-Path $env:MYTERM_HOME 'shells\pwsh\swatch.ps1'
        $a = $all | Pick --prompt='theme > ' --header='type to search, enter to apply' --preview="$ps -NoProfile -NoLogo -File `"$sw`" {}" "--preview-window=$(PreviewPos)"
        if (-not $a) { return }
    }
    $f = ThemeFile $a; if (-not $f) { Warn "no theme called '$a'. try: setstyle list"; return }
    $t = ThemeValues $f
    $osc = ''
    for ($i = 0; $i -lt 16; $i++) { $osc += "$ESC]4;$i;$($t["color$i"])$([char]7)" }
    $osc += "$ESC]10;$($t.foreground)$([char]7)$ESC]11;$($t.background)$([char]7)"
    if ($t.cursor) { $osc += "$ESC]12;$($t.cursor)$([char]7)" }
    WriteUtf8 (Join-Path $env:MYTERM_STATE 'colors.osc') $osc
    WriteUtf8 (Join-Path $env:MYTERM_STATE 'theme') $a
    [Console]::Write($osc)
    WriteFragment
    Ok "colors set to '$a'. windows terminal keeps it for new tabs too (scheme 'MyTerm')."
}

# ===========================================================================
# font
# ===========================================================================
function global:setlook {
    $fonts = 'Meslo', 'JetBrainsMono', 'FiraCode', 'CascadiaCode', 'Hack', 'Iosevka', 'UbuntuMono', 'SourceCodePro'
    $name = if ($args[0]) { $args[0] } else { $fonts | Pick --prompt='font > ' --header='all of these are nerd fonts' }
    if (-not $name) { return }
    $tmp = Join-Path $env:TEMP "myterm-font-$name"
    Say "downloading $name nerd font..."
    try {
        [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
        Invoke-WebRequest "https://github.com/ryanoasis/nerd-fonts/releases/latest/download/$name.zip" -OutFile "$tmp.zip" -UseBasicParsing
    } catch { Warn "download failed: $($_.Exception.Message)"; return }
    Expand-Archive "$tmp.zip" $tmp -Force
    $dest = Join-Path $env:LOCALAPPDATA 'Microsoft\Windows\Fonts'
    New-Item -ItemType Directory -Force -Path $dest | Out-Null
    $reg = 'HKCU:\Software\Microsoft\Windows NT\CurrentVersion\Fonts'
    $family = $null
    Get-ChildItem $tmp -Recurse -Include *.ttf, *.otf | Where-Object { $_.Name -notmatch 'Propo' -and $_.Name -match 'NerdFont-' } | ForEach-Object {
        Copy-Item $_.FullName $dest -Force
        New-ItemProperty -Path $reg -Name "$($_.BaseName) (TrueType)" -Value (Join-Path $dest $_.Name) -PropertyType String -Force | Out-Null
        if (-not $family -and $_.BaseName -match '^(.+?)NerdFont-') { $family = "$($Matches[1]) Nerd Font" }
    }
    Remove-Item "$tmp.zip", $tmp -Recurse -Force -ErrorAction SilentlyContinue
    if (-not $family) { $family = "$name Nerd Font" }
    WriteUtf8 (Join-Path $env:MYTERM_STATE 'font') $family
    WriteFragment
    Ok "installed '$family'. windows terminal uses it in new tabs. other apps: pick it in their font settings."
}

# ===========================================================================
# dashboard (same idea as bin/dash: fits itself to the window)
# ===========================================================================
function global:dash {
    switch ($args[0]) {
        'off' { New-Item -ItemType File -Force (Join-Path $env:MYTERM_STATE 'no-dash') | Out-Null; Ok "dashboard won't show on startup. 'dash on' brings it back."; return }
        'on' { Remove-Item (Join-Path $env:MYTERM_STATE 'no-dash') -ErrorAction SilentlyContinue; Ok 'dashboard is back on startup.'; return }
        '--startup' { if (Test-Path (Join-Path $env:MYTERM_STATE 'no-dash')) { return } }
    }
    $nt = Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion' -ErrorAction SilentlyContinue
    $sys = "$($nt.ProductName) $($nt.DisplayVersion)"
    if ([int]$nt.CurrentBuild -ge 22000) { $sys = $sys -replace 'Windows 10', 'Windows 11' }
    $ms = if ([Environment].GetProperty('TickCount64')) { [Environment]::TickCount64 } else { [uint32][Environment]::TickCount }
    $up = [TimeSpan]::FromMilliseconds($ms)
    $upText = $(if ($up.Days) { "$($up.Days)d " }) + "$($up.Hours)h $($up.Minutes)m"
    $ram = ''
    try { $os = Get-CimInstance Win32_OperatingSystem -ErrorAction Stop; $ram = '{0:N1}G / {1:N1}G' -f (($os.TotalVisibleMemorySize - $os.FreePhysicalMemory) / 1MB), ($os.TotalVisibleMemorySize / 1MB) } catch {}
    $drive = [IO.DriveInfo]::new([IO.Path]::GetPathRoot($HOME))
    $disk = '{0:N0}G / {1:N0}G' -f (($drive.TotalSize - $drive.AvailableFreeSpace) / 1GB), ($drive.TotalSize / 1GB)
    $name = Get-Content (Join-Path $env:MYTERM_STATE 'name') -Encoding UTF8 -ErrorAction SilentlyContinue | Select-Object -First 1
    if (-not $name) { $name = $env:USERNAME }
    $info = @(
        @('user', $name), @('device', $env:COMPUTERNAME), @('system', $sys), @('build', $nt.CurrentBuild),
        @('uptime', $upText), @('ram', $ram), @('storage', $disk), @('shell', $env:MYTERM_SHELL)
    ) | Where-Object { $_[1] }

    $artFile = Join-Path $env:MYTERM_STATE 'art.txt'
    if (-not (Test-Path $artFile)) { $artFile = Join-Path $env:MYTERM_HOME 'assets\ascii\default.txt' }
    $art = @(); if (Test-Path $artFile) { $art = @(Get-Content $artFile -Encoding UTF8) }
    $A = ($art | Measure-Object -Property Length -Maximum).Maximum; if (-not $A) { $A = 0 }
    $W = Cols; $L = 10
    $layout = if ($A -and $W -ge (2 + $A + 3 + $L + 22)) { 'side' } elseif ($A -and $W -ge ($A + 2)) { 'stack' } else { 'info' }
    $room = if ($layout -eq 'side') { $W - 2 - $A - 3 - $L - 1 } else { $W - 2 - $L - 1 }; if ($room -lt 8) { $room = 8 }
    function InfoLine($pair) {
        $v = [string]$pair[1]; if ($v.Length -gt $room) { $v = $v.Substring(0, $room - 1) + '~' }
        "$ESC[90m{0,-$L}$ESC[0m{1}" -f $pair[0], $v
    }
    Write-Host ''
    if ($layout -eq 'side') {
        $n = [Math]::Max($art.Count, $info.Count); $col = 2 + $A + 4
        for ($i = 0; $i -lt $n; $i++) {
            $line = "  $ESC[34m$(if ($i -lt $art.Count) { $art[$i] })$ESC[0m"
            if ($i -lt $info.Count) { $line += "`r$ESC[$($col)G" + (InfoLine $info[$i]) }
            [Console]::WriteLine($line)
        }
    } else {
        if ($layout -eq 'stack') { $art | ForEach-Object { [Console]::WriteLine("  $ESC[34m$_$ESC[0m") }; Write-Host '' }
        $info | ForEach-Object { [Console]::WriteLine('  ' + (InfoLine $_)) }
    }
    $tips = @("'myterm' opens the menu (or press alt+m).", "'setstyle' changes all the colors.", "'kawai' swaps this ascii art.",
        "'cd proj' jumps to a folder you visited before.", "'peek' browses files with a preview.", "'ninja' installs handy tools.",
        "'dash off' hides this screen on startup.", 'ctrl+r searches your command history.', "'ftext word' finds text inside files.")
    Write-Host ''
    Write-Host "  > tip: $($tips | Get-Random)" -ForegroundColor DarkGray
    # weekly update hint: git fetch runs hidden in the background, the next dashboard shows the result
    if ((Test-Path (Join-Path $env:MYTERM_HOME '.git')) -and -not (Test-Path (Join-Path $env:MYTERM_STATE 'no-update-check')) -and (Has git)) {
        if (Test-Path (Join-Path $env:MYTERM_STATE 'update-available')) { Write-Host "  > update available: run 'myterm update'" -ForegroundColor Yellow }
        $stamp = Join-Path $env:MYTERM_STATE 'last-update-check'
        if (-not (Test-Path $stamp) -or (Get-Item $stamp).LastWriteTime -lt (Get-Date).AddDays(-7)) {
            New-Item -ItemType File -Force $stamp | Out-Null
            $flag = Join-Path $env:MYTERM_STATE 'update-available'
            $cmd = "git -C `"$env:MYTERM_HOME`" fetch -q 2>nul && for /f %i in ('git -C `"$env:MYTERM_HOME`" rev-list HEAD..@{u} --count') do @if not %i==0 type nul > `"$flag`""
            Start-Process cmd -ArgumentList '/c', $cmd -WindowStyle Hidden
        }
    }
    Write-Host ''
}

function global:kawai {
    $mine = Join-Path $env:MYTERM_STATE 'ascii'; New-Item -ItemType Directory -Force $mine | Out-Null
    if ($args[0] -in '-a', '--add') {
        if (-not $args[1]) { 'usage: kawai -a <name>'; return }
        Say 'paste your art, then type a line with just END and press enter:'
        $lines = @(); while (($l = Read-Host) -ne 'END') { $lines += $l }
        WriteUtf8 (Join-Path $mine "$($args[1]).txt") ($lines -join "`n"); Ok "saved '$($args[1])'"; return
    }
    $files = @(Get-ChildItem $mine, (Join-Path $env:MYTERM_HOME 'assets\ascii') -Filter *.txt -ErrorAction SilentlyContinue | ForEach-Object FullName)
    $cat = if (Has bat) { 'bat -pp --color=always {}' } else { 'type {}' }
    $sel = $files | Pick --prompt='art > ' --delimiter='\\' --with-nth=-1 "--preview=$cat" "--preview-window=$(PreviewPos)"
    if ($sel) { Copy-Item $sel (Join-Path $env:MYTERM_STATE 'art.txt') -Force; Ok "art set to $([IO.Path]::GetFileNameWithoutExtension($sel))"; dash }
}

# ===========================================================================
# everyday commands
# ===========================================================================
function global:peek {
    $viewer = if (Has bat) { 'bat --color=always --style=numbers {}' } else { 'type {}' }
    $list = if (Has fd) { fd --type f --max-depth 3 . $(if ($args[0]) { $args[0] } else { '.' }) } else { Get-ChildItem -Recurse -Depth 2 -File -Name }
    $f = $list | Pick --prompt='peek > ' "--preview=$viewer" "--preview-window=$(PreviewPos)"
    if ($f) { if (Has bat) { bat --paging=always $f } else { Get-Content $f } }
}
function global:ftext {
    if (-not $args[0]) { 'usage: ftext <text> [folder] - search text inside files'; return }
    if (-not (Has rg)) { Warn 'needs ripgrep: winget install BurntSushi.ripgrep.MSVC'; return }
    $sel = rg --line-number --column --color=always --smart-case $args[0] $(if ($args[1]) { $args[1] } else { '.' }) |
        Pick --ansi --delimiter=: --prompt='match > ' --preview='bat --color=always --style=numbers --highlight-line {2} {1}' "--preview-window=$(PreviewPos),+{2}/2"
    if ($sel) { $p = $sel -split ':'; $ed = if ($env:EDITOR) { $env:EDITOR } else { 'notepad' }; if ($ed -match 'code') { & $ed -g "$($p[0]):$($p[1])" } else { & $ed $p[0] } }
}
function global:findbig {
    $size = if ($args[0]) { $args[0] } else { '100M' }
    if ($size -notmatch '^(\d+)\s*([KMG])?B?$') { 'usage: findbig [size like 100M or 2G] [folder]'; return }
    $min = [int64]$Matches[1] * @{ '' = 1; K = 1KB; M = 1MB; G = 1GB }[[string]$Matches[2]]
    Get-ChildItem $(if ($args[1]) { $args[1] } else { '.' }) -Recurse -File -ErrorAction SilentlyContinue |
        Where-Object Length -gt $min | Sort-Object Length -Descending |
        Select-Object @{n = 'size'; e = { '{0:N1}MB' -f ($_.Length / 1MB) } }, FullName | Format-Table -AutoSize
}
function global:duf {
    Get-ChildItem $(if ($args[0]) { $args[0] } else { '.' }) -Force -ErrorAction SilentlyContinue | ForEach-Object {
        $s = if ($_.PSIsContainer) { (Get-ChildItem $_.FullName -Recurse -File -Force -ErrorAction SilentlyContinue | Measure-Object Length -Sum).Sum } else { $_.Length }
        [pscustomobject]@{ size = '{0:N1}MB' -f ($s / 1MB); bytes = $s; name = $_.Name }
    } | Sort-Object bytes -Descending | Select-Object -First 20 size, name | Format-Table -AutoSize
}
function global:extract {
    $f = $args[0]; if (-not $f -or -not (Test-Path $f)) { 'usage: extract <archive> [folder]'; return }
    $out = if ($args[1]) { $args[1] } else { '.' }
    if ($f -match '\.zip$') { Expand-Archive $f $out -Force }
    elseif ($f -match '\.(tar|tgz|tar\.gz|tar\.bz2|tar\.xz)$') { New-Item -ItemType Directory -Force $out | Out-Null; tar -xf $f -C $out }
    elseif (Has 7z) { 7z x $f "-o$out" }
    else { Warn 'for 7z/rar install 7-zip: winget install 7zip.7zip'; return }
    Ok "unpacked $f"
}
function global:backup { foreach ($i in $args) { $d = "$($i.TrimEnd('\','/')).backup.$(Get-Date -Format yyyyMMdd-HHmmss)"; Copy-Item $i $d -Recurse; Ok "$i -> $d" } }
function global:checksum {
    $file = $args[0]; $expected = $args[1]   # $args is empty inside the pipeline below, so grab them first
    if (-not $file) { 'usage: checksum <file> [expected-hash]'; return }
    $h = 'MD5', 'SHA1', 'SHA256' | ForEach-Object { [pscustomobject]@{ algo = $_.ToLower(); hash = (Get-FileHash $file -Algorithm $_).Hash.ToLower() } }
    $h | Format-Table -AutoSize
    if ($expected) { if ($h.hash -contains $expected.ToLower()) { Ok 'matches.' } else { Warn 'does NOT match.' } }
}
function global:note {
    $file = Join-Path $env:MYTERM_STATE 'notes.txt'
    switch ($args[0]) {
        $null { if (Test-Path $file) { Get-Content $file -Encoding UTF8 } else { Say 'no notes yet. add one: note something' } }
        '-e' { notepad $file }
        '-c' { if (Ask 'delete all notes?') { Clear-Content $file } }
        default { Add-Content $file "$(Get-Date -Format 'yyyy-MM-dd HH:mm')  $($args -join ' ')" -Encoding UTF8; Ok 'noted.' }
    }
}
function global:copyclip { if ($args[0]) { Get-Content $args[0] -Raw | Set-Clipboard } else { $input | Set-Clipboard }; Ok 'copied to clipboard.' }
function global:rep { if (-not $args[0]) { 'usage: rep <file> - save the clipboard into a file'; return }; if ((Test-Path $args[0]) -and -not (Ask "'$($args[0])' exists. overwrite?")) { return }; Get-Clipboard -Raw | Set-Content $args[0] -Encoding UTF8; Ok "saved clipboard into $($args[0])" }
function global:runclip {
    $code = Get-Clipboard -Raw; if (-not $code) { Warn 'clipboard is empty.'; return }
    Write-Host $code -ForegroundColor DarkGray
    if (Ask 'run this as python?' 'y') { $t = Join-Path $env:TEMP 'runclip.py'; WriteUtf8 $t $code; python $t; Remove-Item $t }
}
function global:reveal {
    $local = (Get-NetIPAddress -AddressFamily IPv4 -ErrorAction SilentlyContinue | Where-Object { $_.InterfaceAlias -notmatch 'Loopback|vEthernet|WSL' -and $_.PrefixOrigin -ne 'WellKnown' } | Select-Object -First 1).IPAddress
    try { $pub = (Invoke-RestMethod https://api.ipify.org -TimeoutSec 5) } catch { $pub = 'offline?' }
    Write-Host "  local   $local"; Write-Host "  public  $pub"
}
function global:host {
    $port = if ($args[0]) { $args[0] } else { 8080 }
    Say "open: http://localhost:$port"
    if (Test-Path package.json) { $env:PORT = $port; npm start }
    elseif (Has python) { python -m http.server $port }
    else { Warn 'install python to serve files: winget install Python.Python.3.12' }
}
function global:fkill {
    $sel = Get-Process | Sort-Object WorkingSet64 -Descending | ForEach-Object { '{0,7} {1,8:N0}MB  {2}' -f $_.Id, ($_.WorkingSet64 / 1MB), $_.ProcessName } |
        Pick --multi --header='tab = mark, enter = stop, sorted by memory' --prompt='stop > '
    foreach ($l in $sel) { $id = [int]($l.Trim() -split '\s+')[0]; Stop-Process -Id $id -ErrorAction SilentlyContinue; Ok "stopped $id" }
}
function global:up {
    if (Has winget) { winget upgrade --all --include-unknown --accept-source-agreements }
    if (Has scoop) { scoop update *; }
    Ok 'done.'
}
function global:scrub {
    Say "this clears your temp folder ($env:TEMP)."
    if (-not (Ask 'go ahead?' 'y')) { return }
    Get-ChildItem $env:TEMP -Force -ErrorAction SilentlyContinue | Remove-Item -Recurse -Force -ErrorAction SilentlyContinue
    Ok 'clean (files in use were skipped).'
}
function global:gfix {
    $s = [ordered]@{ 'push.autoSetupRemote' = 'true'; 'pull.rebase' = 'true'; 'rebase.autoStash' = 'true'; 'merge.conflictStyle' = 'zdiff3'; 'init.defaultBranch' = 'main'; 'fetch.prune' = 'true'; 'diff.algorithm' = 'histogram'; 'core.autocrlf' = 'input' }
    $s.GetEnumerator() | ForEach-Object { "    $($_.Key) $($_.Value)" }
    if (Ask 'apply these to your global git config?' 'y') { $s.GetEnumerator() | ForEach-Object { git config --global $_.Key $_.Value }; Ok 'git is set up.' }
}
function global:ninja {
    if (-not (Has winget)) { Warn 'ninja on windows needs winget (App Installer from the Microsoft Store).'; return }
    $tools = [ordered]@{
        'Git.Git' = 'git - version control'; 'GitHub.cli' = 'gh - github from the terminal'; 'JesseDuffield.lazygit' = 'lazygit - friendly git screen'
        'Neovim.Neovim' = 'neovim - powerful editor'; 'zyedidia.micro' = 'micro - easy editor'; 'Python.Python.3.12' = 'python 3'
        'OpenJS.NodeJS.LTS' = 'nodejs - javascript + npm'; 'GoLang.Go' = 'go language'; 'Rustlang.Rustup' = 'rust language'
        'jqlang.jq' = 'jq - read json'; 'MikeFarah.yq' = 'yq - read yaml'; 'aria2.aria2' = 'aria2 - fast downloads'
        'Rclone.Rclone' = 'rclone - sync with cloud drives'; 'yt-dlp.yt-dlp' = 'yt-dlp - download videos'; 'Gyan.FFmpeg' = 'ffmpeg - convert video/audio'
        'ImageMagick.ImageMagick' = 'imagemagick - edit images'; 'aristocratos.btop4win' = 'btop - system monitor'; '7zip.7zip' = '7-zip - archives'
        'Insecure.Nmap' = 'nmap - scan your own network'; 'sharkdp.hyperfine' = 'hyperfine - benchmark commands'; 'Microsoft.PowerToys' = 'powertoys - windows extras'
        'glzr-io.glazewm' = 'glazewm - tiling windows (i3-like), desktop'; 'LGUG2Z.komorebi' = 'komorebi - tiling windows, desktop'
        'LGUG2Z.whkd' = 'whkd - hotkeys for komorebi, desktop'; 'AmN.yasb' = 'yasb - custom top status bar, desktop'
        'lazyvim' = 'lazyvim - turns neovim into a full IDE'; 'winutil' = 'winutil - chris titus windows toolbox (apps, tweaks)'
    }
    $sel = $tools.GetEnumerator() | ForEach-Object { '{0,-28} {1}' -f $_.Key, $_.Value } | Pick --multi --prompt='install > ' --header='tab = mark, enter = install'
    foreach ($l in $sel) {
        $id = ($l -split '\s+')[0]
        if ($id -eq 'lazyvim') {
            # LazyVim's own steps: back up any old neovim config, then clone the starter
            if (-not (Has nvim)) { winget install --id Neovim.Neovim -e --silent --accept-source-agreements --accept-package-agreements }
            $d = Join-Path $env:LOCALAPPDATA 'nvim'; $stamp = Get-Date -Format yyyyMMdd-HHmmss
            if (Test-Path $d) {
                if (-not (Ask "move your current neovim config to nvim.backup.$stamp and install LazyVim?" 'y')) { continue }
                Move-Item $d "$d.backup.$stamp"
                if (Test-Path "$d-data") { Move-Item "$d-data" "$d-data.backup.$stamp" }
            }
            git clone -q --depth 1 https://github.com/LazyVim/starter $d; Remove-Item (Join-Path $d '.git') -Recurse -Force
            Ok 'lazyvim ready. open nvim, the first start installs the plugins.'
        } elseif ($id -eq 'winutil') {
            Say "winutil is chris titus's toolbox. it runs his script from christitus.com/win and needs admin."
            if (Ask 'run it now?' 'y') { Start-Process powershell -Verb RunAs -ArgumentList '-NoProfile', '-Command', 'irm https://christitus.com/win | iex' }
        } else {
            Say "installing $id..."; winget install --id $id -e --silent --accept-source-agreements --accept-package-agreements
        }
    }
}

# ===========================================================================
# shortcuts (powershell has some built-in aliases with the same names; we
# swap them out so it behaves like the linux/android version)
# ===========================================================================
foreach ($a in 'ls', 'cat', 'h', 'gc', 'gp', 'gl', 'gs', 'gd', 'g', 'q', 'c', 'v', 'cls') {
    if (Test-Path "Alias:$a") { Remove-Item "Alias:$a" -Force -ErrorAction SilentlyContinue }
}
function global:q { exit }
function global:c { Clear-Host }
function global:cls { Clear-Host }
function global:h { Set-Location $HOME }
function global:.. { Set-Location .. }
function global:... { Set-Location ..\.. }
function global:.... { Set-Location ..\..\.. }
function global:mkcd($d) { New-Item -ItemType Directory -Force $d | Out-Null; Set-Location $d }
function global:touch { foreach ($f in $args) { if (Test-Path $f) { (Get-Item $f).LastWriteTime = Get-Date } else { New-Item -ItemType File $f | Out-Null } } }
function global:which($n) { (Get-Command $n -ErrorAction SilentlyContinue).Source }
function global:off { myterm uninstall }
function global:g { git @args }
function global:ga { git add . }
function global:gc { git commit -m @args }
function global:gp { git push @args }
function global:gl { git pull @args }
function global:gs { git status @args }
function global:gd { git diff @args }
function global:py { python @args }
function global:gco { git checkout @args }
function global:gb { git branch @args }
function global:glog { git log --oneline --graph --decorate -20 }
function global:gundo { git reset --soft HEAD~1 }
function global:lg { lazygit @args }
function global:x { extract @args }
function global:bk { backup @args }
function global:serve { host @args }
function global:ff { fastfetch @args }
function global:path { $env:PATH -split ';' }
function global:now { Get-Date -Format 'yyyy-MM-dd HH:mm:ss' }
function global:weather { (Invoke-WebRequest 'https://wttr.in?format=3' -UseBasicParsing).Content }
function global:cheat($cmd) { (Invoke-WebRequest "https://cheat.sh/$cmd" -UseBasicParsing -UserAgent 'curl').Content }
function global:pwshrc { & $env:EDITOR $PROFILE }
function global:reload! { . $PROFILE }
function global:myip { reveal }
function global:ft { ftext @args }
if (Has eza) {
    function global:ls { eza --icons=auto --group-directories-first @args }
    function global:la { eza --icons=auto -la --group-directories-first --git @args }
    function global:l { la @args }
    function global:lt { eza --icons=auto --tree --level=2 @args }
} else {
    function global:ls { Get-ChildItem @args }
    function global:la { Get-ChildItem -Force @args }
    function global:l { la @args }
}
if (Has bat) { function global:cat { bat -pp @args } } else { function global:cat { Get-Content @args } }
if (Has nvim) { function global:v { nvim @args }; function global:vi { nvim @args }; function global:vim { nvim @args } }
else { function global:v { notepad @args } }

# ===========================================================================
# myterm: menu, help, update, doctor, uninstall
# ===========================================================================
function global:myterm {
    $menu = [ordered]@{
        'style    colors - pick a color theme' = { setstyle }
        'style    font - install a nerd font' = { setlook }
        'style    prompt - arrow, frame, pill shape' = { setprompt }
        'style    ascii art on the dashboard' = { kawai }
        'style    your name on the dashboard' = { $n = Read-Host 'your name'; if ($n) { setname $n } }
        'style    dashboard on startup: off' = { dash off }
        'style    dashboard on startup: on' = { dash on }
        'style    reset colors and prompt' = { setstyle reset; setprompt reset }
        'install  tools - pick from the list' = { ninja }
        'install  update windows apps (winget)' = { up }
        'install  update myterm itself' = { myterm update }
        'install  check what is installed' = { myterm doctor }
        'files    browse files with preview' = { peek }
        'files    search text inside files' = { $t = Read-Host 'text to find'; if ($t) { ftext $t } }
        'files    find big files' = { findbig }
        'files    biggest things in this folder' = { duf }
        'files    quick notes - show' = { note }
        'files    quick notes - add' = { $t = Read-Host 'note'; if ($t) { note $t } }
        'network  my ip addresses' = { reveal }
        'network  share this folder' = { host }
        'system   stop running programs' = { fkill }
        'system   clean temp files' = { scrub }
        'system   git good defaults' = { gfix }
        'help     all commands' = { myterm help }
        'help     keyboard shortcuts' = { myterm keys }
        'help     uninstall myterm' = { myterm uninstall }
    }
    switch ($args[0]) {
        { $_ -in $null, 'menu' } {
            $k = $menu.Keys | Pick --prompt='myterm > ' --header='type to search   enter = open   esc = close'
            if ($k) { & $menu[$k] }
        }
        { $_ -in 'help', '-h', '--help' } {
            Write-Host "`n  myterm on windows - the menu: type 'myterm' or press alt+m`n"
            $menu.Keys | ForEach-Object { "  $_" }
            "`n  shortcuts: q c h .. ... mkcd touch which  ls la lt cat  g ga gc gp gl gs gd  v py"
            "  full guide: $env:MYTERM_HOME\docs\COMMANDS.md`n"
        }
        'keys' {
            "`n  alt+m       open the myterm menu`n  ctrl+r      search history`n  ctrl+t      pick a file (needs PSFzf, optional)`n  right arrow accept the grey suggestion`n  tab         complete, with a menu`n  ctrl+l      clear screen`n  in menus: type = search, tab = mark, enter = choose, esc = cancel`n"
        }
        'update' {
            Say 'pulling the latest version...'
            git -C $env:MYTERM_HOME pull --ff-only
            if ($LASTEXITCODE -eq 0) { PromptBuild; WriteFragment; Remove-Item (Join-Path $env:MYTERM_STATE 'update-available') -ErrorAction SilentlyContinue; Ok 'updated. open a new tab to load it.' } else { Warn 'update failed. did you edit files inside the myterm folder?' }
        }
        'doctor' {
            foreach ($t in 'git', 'starship', 'fzf', 'zoxide', 'eza', 'bat', 'rg', 'fd', 'fastfetch', 'clink', 'nvim') {
                if (Has $t) { Write-Host "  ok       $t" -ForegroundColor Green } else { Write-Host "  missing  $t" -ForegroundColor Yellow }
            }
            "  psreadline $((Get-Module PSReadLine).Version)"
        }
        'version' { git -C $env:MYTERM_HOME log -1 --format='myterm %h, %cd' --date=short }
        'uninstall' { & (Join-Path $env:MYTERM_HOME 'uninstall.ps1') }
        default { Warn "don't know '$($args[0])'. try: myterm help" }
    }
}

# ===========================================================================
# interactive setup. the installer loads this file with MYTERM_LIBONLY=1 to
# reuse the functions above without doing any of this.
# ===========================================================================
if ($env:MYTERM_LIBONLY) { return }

[Console]::OutputEncoding = [Text.Encoding]::UTF8
$env:PATH = "$HOME\.local\bin;$env:PATH"
if (-not $env:EDITOR) { $env:EDITOR = if (Has nvim) { 'nvim' } elseif (Has code) { 'code --wait' } else { 'notepad' } }

# colors chosen with setstyle
$osc = Join-Path $env:MYTERM_STATE 'colors.osc'
if (Test-Path $osc) { [Console]::Write((ReadUtf8 $osc)) }

# suggestions as you type + nicer completion
if (Get-Module -ListAvailable PSReadLine) {
    Import-Module PSReadLine
    Set-PSReadLineOption -EditMode Windows -BellStyle None -HistoryNoDuplicates
    try { Set-PSReadLineOption -PredictionSource History -Colors @{ InlinePrediction = "$ESC[90m"; Command = "$ESC[34m"; Parameter = "$ESC[37m"; String = "$ESC[32m" } } catch {}
    Set-PSReadLineKeyHandler -Key Tab -Function MenuComplete
    Set-PSReadLineKeyHandler -Key UpArrow -Function HistorySearchBackward
    Set-PSReadLineKeyHandler -Key DownArrow -Function HistorySearchForward
    Set-PSReadLineKeyHandler -Chord 'Alt+m' -ScriptBlock { [Microsoft.PowerShell.PSConsoleReadLine]::RevertLine(); [Microsoft.PowerShell.PSConsoleReadLine]::Insert('myterm'); [Microsoft.PowerShell.PSConsoleReadLine]::AcceptLine() }
}

if (Has zoxide) { Invoke-Expression (& { (zoxide init powershell --cmd cd | Out-String) }) }

$userToml = Join-Path $env:MYTERM_STATE 'starship.user.toml'
$env:STARSHIP_CONFIG = if (Test-Path $userToml) { $userToml } else { $PromptOut }
if (-not (Test-Path $PromptOut)) { PromptBuild }
if (Has starship) { Invoke-Expression (& starship init powershell --print-full-init | Out-String) }

dash --startup
