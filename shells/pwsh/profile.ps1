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
# asking powershell 'is X installed?' is slow (~150ms each). instead we check the folders on PATH
# for the exact file name (a few ms) and remember the answer. ResetHas after installing something.
$script:Bins = @{}
function script:ResetHas { $script:Bins = @{} }
function script:BinPath($name) {
    if ($script:Bins.ContainsKey($name)) { return $script:Bins[$name] }
    $exts = if ($env:OS -eq 'Windows_NT') { '.exe', '.cmd', '.bat', '.com' } else { '' }
    $found = $null
    foreach ($d in @([IO.Path]::Combine($HOME, '.local', 'bin')) + ($env:PATH -split [IO.Path]::PathSeparator)) {
        if (-not $d) { continue }
        foreach ($e in $exts) { $f = [IO.Path]::Combine($d, "$name$e"); if ([IO.File]::Exists($f)) { $found = $f; break } }
        if ($found) { break }
    }
    $script:Bins[$name] = $found
    $found
}
function script:Has($name) { [bool](BinPath $name) }
# can this window draw icons and the dot art? windows terminal, vs code, wezterm... yes.
# the old blue console window can't (no font fallback), so it'd show '?' everywhere.
# 'myterm icons on/off' overrides the guess.
# like powerlevel10k's wizard: show the icons once and ask if they look right.
# the answer is saved, so it's asked only once. 'myterm icons' asks again.
function script:IconCheck {
    $g = @(0xE0B6, 0x276F, 0xF07B, 0xE0B4) | ForEach-Object { [string][char]$_ }
    Write-Host ''
    Write-Host '  quick check, so your prompt looks right:' -ForegroundColor Blue
    Write-Host "      $($g[0])" -ForegroundColor Blue -NoNewline; Write-Host ' myterm ' -BackgroundColor DarkBlue -NoNewline; Write-Host $g[3] -ForegroundColor DarkBlue -NoNewline; Write-Host "   $($g[1])   $($g[2])"
    $a = Read-Host '  do you see a rounded tag, an arrow and a folder (not ? or boxes)? [Y/n]'
    $v = if ($a -match '^(n|no)$') { 'off' } else { 'on' }
    WriteUtf8 (Join-Path $env:MYTERM_STATE 'icons') $v
    if ($v -eq 'off') { Ok "no problem. you get a plain prompt that works with any font. try 'font', then 'myterm icons' to check again." }
    else { Ok 'great, icons on.' }
    $v
}
function script:Fancy {
    $f = Join-Path $env:MYTERM_STATE 'icons'
    if (Test-Path $f) { return ((Get-Content $f -First 1) -ne 'off') }
    if ($env:OS -ne 'Windows_NT') { return $env:TERM -ne 'linux' }
    if (ModernTerm) { return $true }
    # the old console window: icons work only if its font is a nerd font (font sets that)
    $face = (Get-ItemProperty 'HKCU:\Console' -Name FaceName -ErrorAction SilentlyContinue).FaceName
    [bool]($face -match 'Nerd')
}
# windows terminal, vs code, wezterm... these borrow missing characters from other fonts
function script:ModernTerm { [bool]($env:WT_SESSION -or $env:TERM_PROGRAM -or $env:WEZTERM_EXECUTABLE -or $env:ConEmuANSI -eq 'ON' -or $env:ALACRITTY_LOG -or $env:TABBY_CONFIG_DIRECTORY) }
# the dot art needs a terminal that borrows characters (the old console can't, with any font)
function script:ArtOk {
    $f = Join-Path $env:MYTERM_STATE 'icons'
    if ((Test-Path $f) -and (Get-Content $f -First 1) -eq 'off') { return $false }
    if ($env:OS -ne 'Windows_NT') { return $env:TERM -ne 'linux' }
    ModernTerm
}
# tools like starship and zoxide print their setup code each time you ask (slow). save it once,
# and only make it again when the tool itself gets updated.
function script:CachedInit($exe, [string[]]$initArgs) {
    $src = BinPath $exe; if (-not $src) { return $null }
    $dir = Join-Path $env:MYTERM_STATE 'cache'
    $f = Join-Path $dir "$exe-init.ps1"
    $stamp = "# from: $src $((Get-Item $src).LastWriteTimeUtc.Ticks) $($initArgs -join ' ')"
    if ((Test-Path $f) -and ([IO.File]::ReadLines($f) | Select-Object -First 1) -eq $stamp) { return $f }
    New-Item -ItemType Directory -Force -Path $dir | Out-Null
    $code = & $src @initArgs | Out-String
    if (-not $code.Trim()) { return $null }
    [IO.File]::WriteAllText($f, "$stamp`n$code", [Text.UTF8Encoding]::new($false))
    $f
}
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

# your level: beginner, pro or advanced (myterm level). same rules as linux:
# pro/advanced skip the easy yes-by-default questions, risky ones always ask.
function script:Level {
    $l = if ($env:MYTERM_LEVEL) { $env:MYTERM_LEVEL } else { Get-Content (Join-Path $env:MYTERM_STATE 'level') -ErrorAction SilentlyContinue | Select-Object -First 1 }
    if ($l -in 'beginner', 'pro', 'advanced') { $l } else { 'beginner' }
}
function script:Explain($t) {
    if ((Level) -ne 'beginner') { return }
    $w = [Math]::Max(20, (Cols) - 4); $line = ''
    foreach ($word in ($t -split ' ')) {
        if (($line + ' ' + $word).Length -gt $w) { Write-Host "  | $line" -ForegroundColor DarkGray; $line = $word } else { $line = ($line + ' ' + $word).Trim() }
    }
    if ($line) { Write-Host "  | $line" -ForegroundColor DarkGray }
}
function script:Ask($q, $def = 'n', [switch]$Risky) {
    if ($def -eq 'y' -and -not $Risky -and (Level) -ne 'beginner') {
        if ((Level) -eq 'pro') { Write-Host "?? $q yes (auto)" -ForegroundColor DarkGray }
        return $true
    }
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
function global:style {
    if ($args[0] -eq 'reset') { WriteUtf8 $PromptConf (PromptDefaults); PromptDone; return }
    switch ('icon', 'frame', 'pill', 'reset' | Pick --prompt='change > ') {
        'icon' { seticon } 'frame' { setframe } 'pill' { setpill } 'reset' { style reset }
    }
}
function global:myname { if (-not $args) { 'usage: myname <your name>'; return }; WriteUtf8 (Join-Path $env:MYTERM_STATE 'name') ($args -join ' '); Ok "hi $($args -join ' ')." }

# ===========================================================================
# colors: theme + windows terminal "fragment" (adds the MyTerm color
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
function global:theme {
    $a = $args[0]
    if ($a -in '-h', '--help') { "theme [name] | list | reset - pick a color theme (360+)"; return }
    $all = @(foreach ($d in (Join-Path $env:MYTERM_STATE 'themes'), (Join-Path $env:MYTERM_HOME 'themes')) { if (Test-Path $d) { Get-ChildItem $d -Filter *.properties | ForEach-Object BaseName } }) | Select-Object -Unique
    if ($a -eq 'list') { return $all }
    if ($a -in 'reset', 'default') { $a = 'myterm' }
    if (-not $a) {
        $ps = if (Has pwsh) { 'pwsh' } else { 'powershell' }
        $sw = Join-Path $env:MYTERM_HOME 'shells\pwsh\swatch.ps1'
        $a = $all | Pick --prompt='theme > ' --header='type to search, enter to apply' --preview="$ps -NoProfile -NoLogo -File `"$sw`" {}" "--preview-window=$(PreviewPos)"
        if (-not $a) { return }
    }
    $f = ThemeFile $a; if (-not $f) { Warn "no theme called '$a'. try: theme list"; return }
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
# windows terminal: a font named in your own settings.json wins over the one myterm adds,
# so the new font never shows. find those and offer to switch them (with a backup).
function script:FixWtFont($family) {
    $paths = @(
        (Join-Path $env:LOCALAPPDATA 'Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState\settings.json'),
        (Join-Path $env:LOCALAPPDATA 'Packages\Microsoft.WindowsTerminalPreview_8wekyb3d8bbwe\LocalState\settings.json'),
        (Join-Path $env:LOCALAPPDATA 'Microsoft\Windows Terminal\settings.json'))
    foreach ($sf in $paths) {
        if (-not (Test-Path $sf)) { continue }
        $txt = [IO.File]::ReadAllText($sf)
        $faces = [regex]::Matches($txt, '"face"\s*:\s*"([^"]*)"') | ForEach-Object { $_.Groups[1].Value } | Where-Object { $_ -ne $family } | Select-Object -Unique
        $old = [regex]::Matches($txt, '"fontFace"\s*:\s*"([^"]*)"') | ForEach-Object { $_.Groups[1].Value } | Where-Object { $_ -ne $family } | Select-Object -Unique
        # tabs opened straight from pwsh.exe / cmd.exe (windows 11 does that) use the "defaults"
        # section, not the PowerShell/CMD profiles. no font there = the normal font = boxes.
        if ($txt -match '"defaults"\s*:\s*\{' -and $txt -notmatch '"defaults"\s*:\s*\{[^{}]*"font') {
            if (Ask "windows terminal: use '$family' for every tab (also ones opened from pwsh.exe)?" 'y') {
                Copy-Item $sf "$sf.myterm-bak" -Force
                $txt = [regex]::Replace($txt, '"defaults"\s*:\s*\{', "`"defaults`": {`n            `"font`": { `"face`": `"$family`" },", 1)
                $txt = $txt -replace '(\{ "face": "[^"]+" \},)(\s*\})', '{ "face": "PLACEHOLDER" }$2'
                $txt = $txt.Replace('{ "face": "PLACEHOLDER" }', "{ `"face`": `"$family`" }")
                [IO.File]::WriteAllText($sf, $txt, [Text.UTF8Encoding]::new($false))
                Ok "windows terminal: every tab uses '$family' now (backup: settings.json.myterm-bak)"
                $faces = [regex]::Matches($txt, '"face"\s*:\s*"([^"]*)"') | ForEach-Object { $_.Groups[1].Value } | Where-Object { $_ -ne $family } | Select-Object -Unique
            }
        }
        if (-not $faces -and -not $old) { continue }
        Warn "windows terminal has its own font set ($((@($faces) + @($old)) -join ', ')), so it ignores the new one."
        if (-not (Ask "switch windows terminal to '$family'?" 'y')) { continue }
        Copy-Item $sf "$sf.myterm-bak" -Force
        $txt = [regex]::Replace($txt, '("face"\s*:\s*)"[^"]*"', "`$1`"$family`"")
        $txt = [regex]::Replace($txt, '("fontFace"\s*:\s*)"[^"]*"', "`$1`"$family`"")
        [IO.File]::WriteAllText($sf, $txt, [Text.UTF8Encoding]::new($false))
        Ok "windows terminal now uses '$family' (backup: settings.json.myterm-bak)"
    }
}
# the old console window (windows 10 opens everything there) has its own font setting
function script:ConsoleFont($family) {
    $mono = "$family Mono"
    $file = Get-ChildItem (Join-Path $env:LOCALAPPDATA 'Microsoft\Windows\Fonts') -Filter "$($family -replace ' ', '')Mono-Regular.*" -ErrorAction SilentlyContinue
    if (-not $file) { return }
    $cur = (Get-ItemProperty 'HKCU:\Console' -Name FaceName -ErrorAction SilentlyContinue).FaceName
    $sysFile = Join-Path $env:windir "Fonts\$($file[0].Name)"
    if ($cur -eq $mono -and (Test-Path $sysFile)) { return }
    if (-not (Ask "the old console window: use '$mono' too, so icons show there?" 'y')) { return }
    # the old console only sees fonts installed for the whole pc (C:\Windows\Fonts), not the
    # per-user ones. that needs admin once, so windows will ask you.
    if (-not (Test-Path $sysFile)) {
        $src = Join-Path $env:LOCALAPPDATA 'Microsoft\Windows\Fonts'
        $pat = "$($family -replace ' ', '')Mono-*"
        $script = Join-Path $env:TEMP 'myterm-sysfont.ps1'
        [IO.File]::WriteAllText($script, @"
`$fonts = 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Fonts'
Get-ChildItem '$src' -Filter '$pat' | ForEach-Object {
    `$to = Join-Path `$env:windir ('Fonts\' + `$_.Name)
    if (-not (Test-Path `$to)) { Copy-Item `$_.FullName `$to -ErrorAction SilentlyContinue }
    New-ItemProperty `$fonts -Name (`$_.BaseName + ' (TrueType)') -Value `$_.Name -PropertyType String -Force | Out-Null
}
`$tt = 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Console\TrueTypeFont'
`$p = Get-ItemProperty `$tt
if ((`$p.PSObject.Properties | ForEach-Object Value) -notcontains '$mono') {
    `$n = '0'; while (`$p.PSObject.Properties.Name -contains `$n) { `$n += '0' }
    New-ItemProperty `$tt -Name `$n -Value '$mono' -PropertyType String -Force | Out-Null
}
"@)
        Say 'installing the font for the whole pc (windows asks for admin)...'
        $ps = if (Has pwsh) { 'pwsh' } else { 'powershell' }
        try { Start-Process $ps -Verb RunAs -Wait -WindowStyle Hidden -ArgumentList '-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', "`"$script`"" } catch { Warn 'no admin, so the old console window keeps its old font. windows terminal still works.'; return }
        Remove-Item $script -ErrorAction SilentlyContinue
        if (-not (Test-Path $sysFile)) { Warn "couldn't install it for the whole pc. the old console keeps its font; use windows terminal."; return }
    }
    $keys = 'HKCU:\Console', 'HKCU:\Console\%SystemRoot%_System32_WindowsPowerShell_v1.0_powershell.exe', 'HKCU:\Console\%SystemRoot%_System32_cmd.exe'
    $pw = BinPath pwsh; if ($pw) { $keys += 'HKCU:\Console\' + ($pw -replace '\\', '_') }
    foreach ($k in $keys) {
        if (-not (Test-Path $k)) { New-Item -Path $k -Force | Out-Null }
        Set-ItemProperty $k FaceName $mono; Set-ItemProperty $k FontFamily 0x36 -Type DWord; Set-ItemProperty $k FontWeight 400 -Type DWord
        Set-ItemProperty $k FontSize 0x00100000 -Type DWord
    }
    Ok "old console font set. close this window and open a new one."
    Say "start menu shortcuts can keep their own font: right-click the title bar > properties > font, pick '$mono'."
}
function global:font {
    $fonts = 'Meslo', 'JetBrainsMono', 'FiraCode', 'CascadiaCode', 'Hack', 'Iosevka', 'UbuntuMono', 'SourceCodePro'
    $name = if ($args[0]) { $args[0] } else { $fonts | Pick --prompt='font > ' --header='all of these are nerd fonts' }
    if (-not $name) { return }
    # meslo comes in 6 flavors. we only want the normal one (LGM), not all 24 files
    $prefix = if ($name -eq 'Meslo') { 'MesloLGM' } else { $name }
    $dest = Join-Path $env:LOCALAPPDATA 'Microsoft\Windows\Fonts'
    $reg = 'HKCU:\Software\Microsoft\Windows NT\CurrentVersion\Fonts'
    $family = $null
    # already installed (for you or for everyone)? use it. never replace a font that apps are using:
    # windows locks those files, and swapping them can crash windows terminal.
    $have = foreach ($k in $reg, 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Fonts') {
        (Get-Item $k -ErrorAction SilentlyContinue).Property | Where-Object { $_ -match "^$prefix\s?Nerd\s?Font[^P]*\(TrueType\)$" -or $_ -match "^$($prefix)NerdFont-Regular" }
    }
    $haveMono = Test-Path (Join-Path $dest "$($prefix)NerdFontMono-Regular.ttf")
    if ($have -and $haveMono) { $family = "$prefix Nerd Font"; Ok "$family is already installed, using it." }
    else {
        $tmp = Join-Path $env:TEMP "myterm-font-$name"
        Say "downloading $name nerd font..."
        try {
            [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
            Invoke-WebRequest "https://github.com/ryanoasis/nerd-fonts/releases/latest/download/$name.zip" -OutFile "$tmp.zip" -UseBasicParsing
        } catch { Warn "download failed: $($_.Exception.Message)"; return }
        Expand-Archive "$tmp.zip" $tmp -Force
        New-Item -ItemType Directory -Force -Path $dest | Out-Null
        # NerdFont-* for windows terminal, NerdFontMono-* for the old console (it only takes strict fixed-width fonts)
        $files = Get-ChildItem $tmp -Recurse -Include *.ttf, *.otf | Where-Object { $_.Name -match "^$($prefix)NerdFont(Mono)?-" }
        if (-not $files) { $files = Get-ChildItem $tmp -Recurse -Include *.ttf, *.otf | Where-Object { $_.Name -notmatch 'Propo|Mono-' -and $_.Name -match 'NerdFont-' } }
        foreach ($f in $files) {
            $to = Join-Path $dest $f.Name
            if (-not (Test-Path $to)) {
                try { Copy-Item $f.FullName $to -ErrorAction Stop } catch { continue }   # in use = already there, fine
            }
            New-ItemProperty -Path $reg -Name "$($f.BaseName) (TrueType)" -Value $to -PropertyType String -Force | Out-Null
            if (-not $family -and $f.BaseName -match '^(.+?)NerdFont-') { $family = "$($Matches[1]) Nerd Font" }
        }
        Remove-Item "$tmp.zip", $tmp -Recurse -Force -ErrorAction SilentlyContinue
    }
    if (-not $family) { $family = "$name Nerd Font" }
    # editors (vs code, cursor) don't use the system terminal font. tell them about it too,
    # but only if you haven't picked a terminal font there yourself.
    foreach ($ed in 'Code', 'Cursor', 'VSCodium') {
        $sf = Join-Path $env:APPDATA "$ed\User\settings.json"
        if (-not (Test-Path $sf)) { continue }
        $txt = [IO.File]::ReadAllText($sf)
        if ($txt -match 'terminal\.integrated\.fontFamily') { continue }
        if (-not (Ask "set '$family' as the terminal font in $ed too?" 'y')) { continue }
        Copy-Item $sf "$sf.myterm-bak" -Force
        $i = $txt.IndexOf('{')
        if ($i -ge 0) {
            $txt = $txt.Insert($i + 1, "`n    `"terminal.integrated.fontFamily`": `"'$family'`",")
            [IO.File]::WriteAllText($sf, $txt, [Text.UTF8Encoding]::new($false)); Ok "$ed terminal font set (backup: settings.json.myterm-bak)"
        }
    }
    WriteUtf8 (Join-Path $env:MYTERM_STATE 'font') $family
    WriteFragment
    FixWtFont $family
    ConsoleFont $family
    Ok "'$family' is ready. close all terminal windows and open a new one to see it."
    if (-not (ModernTerm)) { Say "you're in the old console window. if icons are still boxes: right-click the title bar > properties > font, pick '$family Mono'." }
}

# ===========================================================================
# dashboard (same idea as bin/welcome: fits itself to the window)
# ===========================================================================
function global:welcome {
    switch ($args[0]) {
        'off' { New-Item -ItemType File -Force (Join-Path $env:MYTERM_STATE 'no-dash') | Out-Null; Ok "dashboard won't show on startup. 'welcome on' brings it back."; return }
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
    # fast way first (powershell 7). the WMI way below takes ~300ms
    try { [GC]::Collect(0); $gi = [GC]::GetGCMemoryInfo(); if ($gi.TotalAvailableMemoryBytes) { $ram = '{0:N1}G / {1:N1}G' -f ($gi.MemoryLoadBytes / 1GB), ($gi.TotalAvailableMemoryBytes / 1GB) } } catch {}
    if (-not $ram) { try { $os = Get-CimInstance Win32_OperatingSystem -ErrorAction Stop; $ram = '{0:N1}G / {1:N1}G' -f (($os.TotalVisibleMemorySize - $os.FreePhysicalMemory) / 1MB), ($os.TotalVisibleMemorySize / 1MB) } catch {} }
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
    $art = @(); if ((ArtOk) -and (Test-Path $artFile)) { $art = @(Get-Content $artFile -Encoding UTF8) }
    $A = ($art | Measure-Object -Property Length -Maximum).Maximum; if (-not $A) { $A = 0 }
    $W = Cols; $L = 8; $G = 2
    # reserve only as much as the values need (max 12 before cutting), so art + info fit side by side on narrow screens
    $V = ($info | ForEach-Object { ([string]$_[1]).Length } | Measure-Object -Maximum).Maximum; $need = [Math]::Min([int]$V, 12)
    $layout = if ($A -and $W -ge (2 + $A + $G + $L + $need)) { 'side' } elseif ($A -and $W -ge ($A + 2)) { 'stack' } else { 'info' }
    $room = if ($layout -eq 'side') { $W - 2 - $A - $G - $L } else { $W - 2 - $L - 1 }; if ($room -lt 8) { $room = 8 }
    function InfoLine($pair) {
        $v = [string]$pair[1]; if ($v.Length -gt $room) { $v = $v.Substring(0, $room - 1) + '~' }
        "$ESC[90m{0,-$L}$ESC[0m{1}" -f $pair[0], $v
    }
    Write-Host ''
    if ($layout -eq 'side') {
        $n = [Math]::Max($art.Count, $info.Count); $col = 2 + $A + $G + 1
        for ($i = 0; $i -lt $n; $i++) {
            $line = "  $ESC[34m$(if ($i -lt $art.Count) { $art[$i] })$ESC[0m"
            if ($i -lt $info.Count) { $line += "`r$ESC[$($col)G" + (InfoLine $info[$i]) }
            [Console]::WriteLine($line)
        }
    } else {
        if ($layout -eq 'stack') { $art | ForEach-Object { [Console]::WriteLine("  $ESC[34m$_$ESC[0m") }; Write-Host '' }
        $info | ForEach-Object { [Console]::WriteLine('  ' + (InfoLine $_)) }
    }
    $tips = @("'myterm' opens the menu (or press alt+m).", "'theme' changes all the colors.", "'art' swaps this ascii art.",
        "'cd proj' jumps to a folder you visited before.", "'files' browses files with a preview.", "'tools' installs handy tools.",
        "'welcome off' hides this screen on startup.", 'ctrl+r searches your command history.', "'search word' finds text inside files.")
    Write-Host ''
    if (-not (ModernTerm) -and $env:OS -eq 'Windows_NT') { Write-Host "  > old console window: no art here. open 'Windows Terminal' for the full look." -ForegroundColor DarkGray }
    elseif ((Level) -ne 'advanced') { Write-Host "  > tip: $($tips | Get-Random)" -ForegroundColor DarkGray }
    # weekly update hint: git fetch runs hidden in the background, the next dashboard shows the result
    if ((Test-Path (Join-Path $env:MYTERM_HOME '.git')) -and -not (Test-Path (Join-Path $env:MYTERM_STATE 'no-update-check')) -and (Has git)) {
        if (Test-Path (Join-Path $env:MYTERM_STATE 'update-available')) { $n = (Get-Content (Join-Path $env:MYTERM_STATE 'update-available') -ErrorAction SilentlyContinue) -join ''; Write-Host "  > update available$(if ($n) { " ($n new)" }): run 'myterm update'" -ForegroundColor Yellow }
        $stamp = Join-Path $env:MYTERM_STATE 'last-update-check'
        if (-not (Test-Path $stamp) -or (Get-Item $stamp).LastWriteTime -lt (Get-Date).AddDays(-1)) {
            New-Item -ItemType File -Force $stamp | Out-Null
            $flag = Join-Path $env:MYTERM_STATE 'update-available'
            $cmd = "git -C `"$env:MYTERM_HOME`" fetch -q 2>nul && for /f %i in ('git -C `"$env:MYTERM_HOME`" rev-list HEAD..@{u} --count') do @if not %i==0 echo %i> `"$flag`""
            Start-Process cmd -ArgumentList '/c', $cmd -WindowStyle Hidden
        }
    }
    Write-Host ''
}

function global:art {
    $mine = Join-Path $env:MYTERM_STATE 'ascii'; New-Item -ItemType Directory -Force $mine | Out-Null
    if ($args[0] -in '-a', '--add') {
        if (-not $args[1]) { 'usage: art -a <name>'; return }
        Say 'paste your art, then type a line with just END and press enter:'
        $lines = @(); while (($l = Read-Host) -ne 'END') { $lines += $l }
        WriteUtf8 (Join-Path $mine "$($args[1]).txt") ($lines -join "`n"); Ok "saved '$($args[1])'"; return
    }
    $files = @(Get-ChildItem $mine, (Join-Path $env:MYTERM_HOME 'assets\ascii') -Filter *.txt -ErrorAction SilentlyContinue | ForEach-Object FullName)
    $cat = if (Has bat) { 'bat -pp --color=always {}' } else { 'type {}' }
    $sel = $files | Pick --prompt='art > ' --delimiter='\\' --with-nth=-1 "--preview=$cat" "--preview-window=$(PreviewPos)"
    if ($sel) { Copy-Item $sel (Join-Path $env:MYTERM_STATE 'art.txt') -Force; Ok "art set to $([IO.Path]::GetFileNameWithoutExtension($sel))"; welcome }
}

# ===========================================================================
# everyday commands
# ===========================================================================
function global:files {
    $viewer = if (Has bat) { 'bat --color=always --style=numbers {}' } else { 'type {}' }
    $list = if (Has fd) { fd --type f --max-depth 3 . $(if ($args[0]) { $args[0] } else { '.' }) } else { Get-ChildItem -Recurse -Depth 2 -File -Name }
    $f = $list | Pick --prompt='files > ' "--preview=$viewer" "--preview-window=$(PreviewPos)"
    if ($f) { if (Has bat) { bat --paging=always $f } else { Get-Content $f } }
}
function global:search {
    if (-not $args[0]) { 'usage: search <text> [folder] - search text inside files'; return }
    if (-not (Has rg)) { Warn 'needs ripgrep: winget install BurntSushi.ripgrep.MSVC'; return }
    $sel = rg --line-number --column --color=always --smart-case $args[0] $(if ($args[1]) { $args[1] } else { '.' }) |
        Pick --ansi --delimiter=: --prompt='match > ' --preview='bat --color=always --style=numbers --highlight-line {2} {1}' "--preview-window=$(PreviewPos),+{2}/2"
    if ($sel) { $p = $sel -split ':'; $ed = if ($env:EDITOR) { $env:EDITOR } else { 'notepad' }; if ($ed -match 'code') { & $ed -g "$($p[0]):$($p[1])" } else { & $ed $p[0] } }
}
function global:bigfiles {
    $size = if ($args[0]) { $args[0] } else { '100M' }
    if ($size -notmatch '^(\d+)\s*([KMG])?B?$') { 'usage: bigfiles [size like 100M or 2G] [folder]'; return }
    $min = [int64]$Matches[1] * @{ '' = 1; K = 1KB; M = 1MB; G = 1GB }[[string]$Matches[2]]
    Get-ChildItem $(if ($args[1]) { $args[1] } else { '.' }) -Recurse -File -ErrorAction SilentlyContinue |
        Where-Object Length -gt $min | Sort-Object Length -Descending |
        Select-Object @{n = 'size'; e = { '{0:N1}MB' -f ($_.Length / 1MB) } }, FullName | Format-Table -AutoSize
}
function global:disk {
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
# backup: folders -> small name__tag__date.tar.gz files (same format as linux/android, uses windows' own tar)
# windows' own tar (git's tar reads 'C:' as a network host)
function script:Tar { $t = Join-Path $env:SystemRoot 'System32\tar.exe'; if (Test-Path $t) { & $t @args } else { & tar @args } }
function script:SizeText($b) { if ($b -ge 1GB) { '{0:N1}G' -f ($b / 1GB) } elseif ($b -ge 1MB) { '{0:N1}M' -f ($b / 1MB) } else { '{0:N0}K' -f [Math]::Max(1, $b / 1KB) } }
function script:BackupDir { $f = Join-Path $env:MYTERM_STATE 'backup-dir'; if ($env:MYTERM_BACKUPS) { $env:MYTERM_BACKUPS } elseif (Test-Path $f) { (Get-Content $f -First 1) } else { Join-Path $HOME 'backups' } }
function script:BackupRows {
    $d = BackupDir; if (-not (Test-Path $d)) { return }
    Get-ChildItem $d -Filter *.tar.gz | Sort-Object LastWriteTime | ForEach-Object {
        $b = $_.Name -replace '\.tar\.gz$', ''; $p = $b -split '__'
        $tag = if ($p.Count -ge 3) { $p[1] } else { '-' }
        "{0,-22} {1,-18} {2,-14} {3,6}`t{4}" -f $p[0], $tag, $p[-1], (SizeText $_.Length), $_.FullName
    }
}
function global:backup {
    $skip = 'node_modules', '.venv', 'venv', '__pycache__', '.next', '.nuxt', '.cache', '.parcel-cache', '.turbo', '.gradle'
    $all = $args -contains '--all'; $tag = ''; $rest = @()
    for ($i = 0; $i -lt $args.Count; $i++) { if ($args[$i] -in '-t', '--tag') { $tag = $args[$i + 1]; $i++ } elseif ($args[$i] -ne '--all') { $rest += $args[$i] } }
    $tag = ($tag -replace '[^A-Za-z0-9._-]+', '-').Trim('-')
    $dest = BackupDir
    $save = {
        param($paths)
        New-Item -ItemType Directory -Force -Path $dest | Out-Null
        $ex = if ($all) { @() } else { $skip | ForEach-Object { "--exclude=$_" } }
        foreach ($p in $paths) {
            if (-not (Test-Path $p)) { Warn "'$p' doesn't exist, skipping"; continue }
            $full = (Resolve-Path $p).Path.TrimEnd('\', '/'); $name = Split-Path $full -Leaf
            $out = Join-Path $dest ("{0}__{1}__{2}.tar.gz" -f $name, $(if ($tag) { $tag } else { 'none' }), (Get-Date -Format yyyyMMdd-HHmm))
            Say "saving $name ..."
            Tar -czf $out @ex -C (Split-Path $full) $name 2>$null
            if ($LASTEXITCODE -eq 0) { Ok "$name -> $out ($(SizeText (Get-Item $out).Length))" } else { Remove-Item $out -ErrorAction SilentlyContinue; Warn "couldn't save '$p'" }
        }
    }
    switch ($rest[0]) {
        { $_ -in '-h', '--help', 'help' } {
            'backup                        pick folders/files here (tab marks several), add a tag, save'
            'backup mysite -t v1           save mysite with a tag'
            'backup list | restore | rm    see, unpack (into a new folder) or delete backups'
            'backup where D:\bk            change where backups are kept'
            'backup -c file                quick copy next to the file'
            return
        }
        { $_ -in '-c', 'copy' } { foreach ($i in ($rest | Select-Object -Skip 1)) { $d = "$($i.TrimEnd('\','/')).backup.$(Get-Date -Format yyyyMMdd-HHmmss)"; Copy-Item $i $d -Recurse; Ok "$i -> $d" }; return }
        { $_ -in 'list', 'ls' } { $r = @(BackupRows); if (-not $r) { Say "no backups yet in $dest. make one: backup"; return }; '{0,-22} {1,-18} {2,-14} {3,6}' -f 'name', 'tag', 'date', 'size'; $r | ForEach-Object { ($_ -split "`t")[0] }; return }
        'where' { if (-not $rest[1]) { Say "backups are kept in: $dest"; return }; New-Item -ItemType Directory -Force -Path $rest[1] | Out-Null; WriteUtf8 (Join-Path $env:MYTERM_STATE 'backup-dir') (Resolve-Path $rest[1]).Path; Ok "backups now go to $((Resolve-Path $rest[1]).Path)"; return }
        'restore' {
            $f = $rest[1]
            if (-not $f) { $f = (BackupRows | Pick --prompt 'restore > ' --header 'pick a backup to unpack' --delimiter "`t" --with-nth 1) -split "`t" | Select-Object -Last 1 }
            if (-not $f -or -not (Test-Path $f)) { return }
            $to = Join-Path (Get-Location) ('restored-' + ((Split-Path $f -Leaf) -replace '\.tar\.gz$', ''))
            Explain 'this unpacks the backup into a new folder, so nothing you have now gets overwritten.'
            if (-not (Ask "unpack into $to ?" 'y')) { return }
            New-Item -ItemType Directory -Force -Path $to | Out-Null; Tar -xzf $f -C $to; if ($LASTEXITCODE -eq 0) { Ok "restored to $to" }; return
        }
        { $_ -in 'rm', 'remove', 'delete' } {
            $sel = @(BackupRows | Pick --multi --prompt 'delete > ' --header 'tab marks several. enter deletes them' --delimiter "`t" --with-nth 1 | ForEach-Object { ($_ -split "`t")[-1] })
            if (-not $sel) { return }; $sel | ForEach-Object { "  $_" }
            if (Ask "delete these $($sel.Count) backup(s) for good?" 'n') { $sel | Remove-Item -Force; Ok 'deleted.' }; return
        }
        $null {
            Explain "pick what to save with tab, then enter. it's saved as one small compressed file in $dest."
            $sel = @(Get-ChildItem -Force -Name | Pick --multi --prompt 'backup > ' --header 'tab marks several. enter saves them')
            if (-not $sel) { return }
            if (-not $tag) { $tag = ((Read-Host '  tag (like "before-update", enter to skip)') -replace '[^A-Za-z0-9._-]+', '-').Trim('-') }
            & $save $sel; return
        }
        default { & $save $rest }
    }
}
# delete: many files/folders at once. they go to the recycle bin, so you can get them back
function global:delete {
    $now = $args -contains '--now'; $rest = @($args | Where-Object { $_ -ne '--now' })
    switch ($rest[0]) {
        { $_ -in '-h', '--help', 'help' } {
            'delete                 pick files/folders here (tab marks several, biggest first)'
            'delete a b c           send these to the recycle bin'
            'delete undo / trash    open the recycle bin to get things back'
            'delete empty           empty the recycle bin for good'
            'delete --now x         skip the recycle bin (asks first)'
            return
        }
        { $_ -in 'undo', 'trash' } { Start-Process 'shell:RecycleBinFolder'; Say 'opened the recycle bin. right click -> restore puts things back.'; return }
        'empty' { if (Ask 'empty the recycle bin? this cannot be undone' 'n') { Clear-RecycleBin -Force -ErrorAction SilentlyContinue; Ok 'recycle bin emptied.' }; return }
    }
    if (-not $rest) {
        Explain "pick with tab, then enter. things go to the recycle bin, so you can get them back."
        $rows = Get-ChildItem -Force | ForEach-Object {
            $len = if ($_.PSIsContainer) { (Get-ChildItem $_.FullName -Recurse -File -Force -ErrorAction SilentlyContinue | Measure-Object Length -Sum).Sum } else { $_.Length }
            [pscustomobject]@{ Size = [double]$len; Name = $_.Name }
        } | Sort-Object Size -Descending | ForEach-Object { "{0,8}`t{1}" -f (SizeText $_.Size), $_.Name }
        $rest = @($rows | Pick --multi --prompt 'delete > ' --header 'biggest first. tab marks several. enter deletes them' | ForEach-Object { ($_ -split "`t")[-1] })
        if (-not $rest) { return }
    }
    $rest | ForEach-Object { "  $_" }
    if ($now) {
        if (-not (Ask "delete these $($rest.Count) for good? this cannot be undone" 'n')) { return }
        foreach ($p in $rest) { Remove-Item -LiteralPath $p -Recurse -Force; Ok "deleted $p" }; return
    }
    if (-not (Ask "send these $($rest.Count) to the recycle bin?" 'y' -Risky)) { return }
    Add-Type -AssemblyName Microsoft.VisualBasic
    foreach ($p in $rest) {
        if (-not (Test-Path -LiteralPath $p)) { Warn "'$p' doesn't exist"; continue }
        $full = (Resolve-Path -LiteralPath $p).Path
        if ($full.TrimEnd('\') -eq $HOME.TrimEnd('\') -or $full.Length -le 3) { Warn "not deleting $p"; continue }
        $ui = [Microsoft.VisualBasic.FileIO.UIOption]::OnlyErrorDialogs; $bin = [Microsoft.VisualBasic.FileIO.RecycleOption]::SendToRecycleBin
        if (Test-Path -LiteralPath $full -PathType Container) { [Microsoft.VisualBasic.FileIO.FileSystem]::DeleteDirectory($full, $ui, $bin) } else { [Microsoft.VisualBasic.FileIO.FileSystem]::DeleteFile($full, $ui, $bin) }
        Ok "recycled $p"
    }
    Say 'changed your mind? delete undo'
}
function global:checksum {
    $file = $args[0]; $expected = $args[1]   # $args is empty inside the pipeline below, so grab them first
    if (-not $file) { 'usage: checksum <file> [expected-hash]'; return }
    $h = 'MD5', 'SHA1', 'SHA256' | ForEach-Object { [pscustomobject]@{ algo = $_.ToLower(); hash = (Get-FileHash $file -Algorithm $_).Hash.ToLower() } }
    $h | Format-Table -AutoSize
    if ($expected) { if ($h.hash -contains $expected.ToLower()) { Ok 'matches.' } else { Warn 'does NOT match.' } }
}
# ---------------------------------------------------------------------------
# your own shortcuts (~\.config\myterm\shortcuts, 'name = command') and commands (~\.config\myterm\bin)
function script:LoadShortcuts {
    $f = Join-Path $env:MYTERM_STATE 'shortcuts'
    if (-not (Test-Path $f)) { return }
    foreach ($line in [IO.File]::ReadAllLines($f)) {
        if ($line -match '^\s*([A-Za-z0-9_.-]+)\s*=\s*(.+)$') {
            $n = $Matches[1]; $c = $Matches[2].Trim()
            Remove-Item "alias:$n" -Force -ErrorAction SilentlyContinue
            Set-Item "function:global:$n" ([scriptblock]::Create("$c @args"))
        }
    }
}
function global:shortcut {
    $f = Join-Path $env:MYTERM_STATE 'shortcuts'
    $mybin = Join-Path $env:MYTERM_STATE 'bin'
    if (-not (Test-Path $f)) { WriteUtf8 $f "# your shortcuts. one per line:  name = command`n# example:`n# gs = git status`n" }
    $sub = if ($args.Count) { $args[0] } else { 'list' }
    switch -regex ($sub) {
        '^(-h|--help|help)$' {
            'shortcut                     list all shortcuts (type to search)'
            'shortcut add gs git status   make gs run git status'
            'shortcut rm gs               remove one of yours'
            'shortcut edit                open your shortcuts file'
            'shortcut new mytool          make your own command (a small script) and open it'
            return
        }
        '^(list|ls)$' {
            Explain "a shortcut is a short word that runs a longer command. 'shortcut add' makes your own."
            $rows = @()
            foreach ($l in [IO.File]::ReadAllLines($f)) { if ($l -match '^\s*([^#\s=][^=\s]*)\s*=\s*(.+)$') { $rows += '{0,-12} {1,-10} {2}' -f $Matches[1], '(yours)', $Matches[2] } }
            foreach ($l in (Get-Content (Join-Path $env:MYTERM_HOME 'shells\zsh\aliases.zsh'))) { if ($l -match "^alias ([A-Za-z0-9_.-]+)='([^']*)'") { $rows += '{0,-12} {1,-10} {2}' -f $Matches[1], '(built-in)', $Matches[2] } }
            if (Test-Path $mybin) { Get-ChildItem $mybin -File | ForEach-Object { $rows += '{0,-12} {1,-10} {2}' -f $_.BaseName, '(command)', $_.FullName } }
            if ($sub -eq 'list' -and (Has fzf) -and -not [Console]::IsOutputRedirected) { $rows | fzf --prompt 'shortcuts > ' --header 'type to search. esc = close' | Out-Null } else { $rows }
            return
        }
        '^add$' {
            $n = $args[1]; $c = ($args | Select-Object -Skip 2) -join ' '
            if ($n -notmatch '^[A-Za-z0-9_.-]+$' -or -not $c) { Warn 'use it like: shortcut add gs git status'; return }
            $lines = @([IO.File]::ReadAllLines($f))
            if ($lines -match "^\s*$([regex]::Escape($n))\s*=") {
                if (-not (Ask "you already have '$n'. replace it?")) { return }
                $lines = $lines | Where-Object { $_ -notmatch "^\s*$([regex]::Escape($n))\s*=" }
            } elseif (Get-Command $n -ErrorAction SilentlyContinue) {
                if (-not (Ask "'$n' is already a command. use your shortcut instead of it?" 'n')) { return }
            }
            WriteUtf8 $f ((@($lines) + "$n = $c") -join "`n")
            LoadShortcuts; Ok "'$n' now runs: $c"; return
        }
        '^(rm|remove|del)$' {
            $n = $args[1]; $lines = @([IO.File]::ReadAllLines($f))
            if (-not ($lines -match "^\s*$([regex]::Escape("$n"))\s*=")) { Warn "you don't have a shortcut called '$n'. see: shortcut"; return }
            WriteUtf8 $f (($lines | Where-Object { $_ -notmatch "^\s*$([regex]::Escape($n))\s*=" }) -join "`n")
            Remove-Item "Function:\$n" -Force -ErrorAction SilentlyContinue; Ok "removed '$n'."; return
        }
        '^(edit|-e)$' { & $env:EDITOR $f; LoadShortcuts; return }
        '^(new|script)$' {
            $n = $args[1]; if ($n -notmatch '^[A-Za-z0-9_.-]+$') { Warn 'use it like: shortcut new mytool'; return }
            New-Item -ItemType Directory -Force -Path $mybin | Out-Null
            $p = Join-Path $mybin "$n.ps1"
            if (-not (Test-Path $p)) {
                WriteUtf8 $p "# $n - say what it does here`n# run it by typing: $n`n`n`"hello from $n. you passed: `$args`"`n"
                Explain "this is a small powershell script. change it, save, then type '$n' to run it."
            }
            Ok "your command: $p"; & $env:EDITOR $p; return
        }
        default { Warn "don't know '$sub'. see: shortcut --help" }
    }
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
function global:copyfile { if ($args[0]) { Get-Content $args[0] -Raw | Set-Clipboard } else { $input | Set-Clipboard }; Ok 'copied to clipboard.' }
function global:pastefile { if (-not $args[0]) { 'usage: pastefile <file> - save the clipboard into a file'; return }; if ((Test-Path $args[0]) -and -not (Ask "'$($args[0])' exists. overwrite?")) { return }; Get-Clipboard -Raw | Set-Content $args[0] -Encoding UTF8; Ok "saved clipboard into $($args[0])" }
function global:runcopied {
    $code = Get-Clipboard -Raw; if (-not $code) { Warn 'clipboard is empty.'; return }
    Write-Host $code -ForegroundColor DarkGray
    if (Ask 'run this as python?' 'y' -Risky) { $t = Join-Path $env:TEMP 'runcopied.py'; WriteUtf8 $t $code; python $t; Remove-Item $t }
}
function global:myip {
    $local = (Get-NetIPAddress -AddressFamily IPv4 -ErrorAction SilentlyContinue | Where-Object { $_.InterfaceAlias -notmatch 'Loopback|vEthernet|WSL' -and $_.PrefixOrigin -ne 'WellKnown' } | Select-Object -First 1).IPAddress
    try { $pub = (Invoke-RestMethod https://api.ipify.org -TimeoutSec 5) } catch { $pub = 'offline?' }
    Write-Host "  local   $local"; Write-Host "  public  $pub"
}
function global:share {
    $port = if ($args[0]) { $args[0] } else { 8080 }
    Say "open: http://localhost:$port"
    if (Test-Path package.json) { $env:PORT = $port; npm start }
    elseif (Has python) { python -m http.server $port }
    else { Warn 'install python to serve files: winget install Python.Python.3.12' }
}
function global:killapp {
    $sel = Get-Process | Sort-Object WorkingSet64 -Descending | ForEach-Object { '{0,7} {1,8:N0}MB  {2}' -f $_.Id, ($_.WorkingSet64 / 1MB), $_.ProcessName } |
        Pick --multi --header='tab = mark, enter = stop, sorted by memory' --prompt='stop > '
    foreach ($l in $sel) { $id = [int]($l.Trim() -split '\s+')[0]; Stop-Process -Id $id -ErrorAction SilentlyContinue; Ok "stopped $id" }
}
function global:upgrade {
    if (Has winget) { winget upgrade --all --include-unknown --accept-source-agreements }
    if (Has scoop) { scoop update *; }
    Ok 'done.'
}
function global:cleanup {
    Say "this clears your temp folder ($env:TEMP)."
    Explain 'temp files are leftovers programs forgot to delete. removing them is safe, anything still in use gets skipped.'
    if (-not (Ask 'go ahead?' 'y')) { return }
    Get-ChildItem $env:TEMP -Force -ErrorAction SilentlyContinue | Remove-Item -Recurse -Force -ErrorAction SilentlyContinue
    Ok 'clean (files in use were skipped).'
}
function global:gitsetup {
    $s = [ordered]@{ 'push.autoSetupRemote' = 'true'; 'pull.rebase' = 'true'; 'rebase.autoStash' = 'true'; 'merge.conflictStyle' = 'zdiff3'; 'init.defaultBranch' = 'main'; 'fetch.prune' = 'true'; 'diff.algorithm' = 'histogram'; 'core.autocrlf' = 'input' }
    $s.GetEnumerator() | ForEach-Object { "    $($_.Key) $($_.Value)" }
    if (Ask 'apply these to your global git config?' 'y' -Risky) { $s.GetEnumerator() | ForEach-Object { git config --global $_.Key $_.Value }; Ok 'git is set up.' }
}
# learn: easy guides (same files as linux: assets/learn/*.md)
function global:learn {
    $dirs = @((Join-Path $env:MYTERM_HOME 'assets\learn'), (Join-Path $env:MYTERM_STATE 'learn')) | Where-Object { Test-Path $_ }
    $files = $dirs | ForEach-Object { Get-ChildItem $_ -Filter *.md }
    $rows = $files | ForEach-Object { '{0,-11} {1}' -f $_.BaseName, ((Get-Content $_.FullName -TotalCount 1) -replace '^#\s*', '' -replace '^\S+ - ', '') }
    $t = $args[0]
    if ($t -eq 'list') { $rows | ForEach-Object { "  $_" }; return }
    if (-not $t) {
        $view = if (Has bat) { "bat --style=plain --color=always -l md `"$env:MYTERM_HOME\assets\learn\{1}.md`"" } else { "type `"$env:MYTERM_HOME\assets\learn\{1}.md`"" }
        $sel = $rows | Pick --prompt='learn > ' --header='enter = read it   esc = close' "--preview=$view" "--preview-window=$(PreviewPos)"
        if (-not $sel) { return }
        $t = ($sel -split '\s+')[0]
    }
    $f = $files | Where-Object { $_.BaseName -eq $t } | Select-Object -First 1
    if (-not $f) { $f = $files | Where-Object { $_.BaseName -like "$t*" } | Select-Object -First 1 }
    if (-not $f) { Warn "no guide called '$t'. see: learn list"; return }
    if (Has glow) { glow -p $f.FullName } elseif (Has bat) { bat --style=plain --paging=always -l md $f.FullName } else { Get-Content $f.FullName | more }
}

# run: see what you can run in this project folder, then run it
# langs: which languages a folder is written in, like the bar on github (config/languages.txt)
function script:LangStats($dir) {
    $map = @{}
    foreach ($l in [IO.File]::ReadAllLines((Join-Path $env:MYTERM_HOME 'config\languages.txt'))) { if ($l -match '^([^#|]+)\|(.+)$') { $map[$Matches[1].ToLower()] = $Matches[2] } }
    $named = @{ dockerfile = 'Dockerfile'; makefile = 'Makefile'; gnumakefile = 'Makefile'; rakefile = 'Ruby'; gemfile = 'Ruby'; 'cmakelists.txt' = 'CMake' }
    $skip = '.git', 'node_modules', 'vendor', 'third_party', '.venv', 'venv', '__pycache__', 'dist', 'build', 'target', '.next', '.nuxt', '.cache', '.gradle', '.idea', '.vscode', 'bower_components'
    $bytes = @{}; $stack = [Collections.Generic.Stack[string]]::new(); $stack.Push((Resolve-Path $dir).Path)
    while ($stack.Count) {
        $d = $stack.Pop()
        try { foreach ($sub in [IO.Directory]::EnumerateDirectories($d)) { if ([IO.Path]::GetFileName($sub) -notin $skip) { $stack.Push($sub) } } } catch {}
        try { $files = [IO.DirectoryInfo]::new($d).EnumerateFiles() } catch { continue }
        foreach ($f in $files) {
            if ($f.Length -eq 0 -or $f.Length -gt 2MB -or $f.Name -match '\.min\.(js|css)$') { continue }
            $n = $f.Name.ToLower(); $L = $null
            if ($named.ContainsKey($n)) { $L = $named[$n] }
            elseif ($f.Extension) { $L = $map[$f.Extension.TrimStart('.').ToLower()] }
            else {
                try { $first = [IO.File]::ReadLines($f.FullName) | Select-Object -First 1 } catch { $first = '' }
                if ($first -match '^#!') {
                    $L = switch -regex ($first) { 'bash|[/ ]sh( |$)|zsh|ksh|dash|fish' { 'Shell' } 'python' { 'Python' } 'node|deno|bun' { 'JavaScript' } 'ruby' { 'Ruby' } 'perl' { 'Perl' } 'pwsh|powershell' { 'PowerShell' } 'lua' { 'Lua' } }
                }
            }
            if ($L) { $bytes[$L] += $f.Length }
        }
    }
    $total = ($bytes.Values | Measure-Object -Sum).Sum
    if (-not $total) { return @() }
    $bytes.GetEnumerator() | Sort-Object Value -Descending | ForEach-Object { [pscustomobject]@{ Name = $_.Key; Pct = $_.Value / $total * 100 } }
}
function global:langs {
    if ($args[0] -in '-h', '--help') { 'langs [folder] [-a] [-l] - which languages a project is written in, like github'; return }
    $dir = ($args | Where-Object { $_ -notlike '-*' } | Select-Object -First 1); if (-not $dir) { $dir = '.' }
    $st = @(LangStats $dir)
    if (-not $st) { if ($args -notcontains '-l') { Say 'no code files here (only data, docs or nothing).' }; return }
    if ($args -contains '-l') { return (($st | Select-Object -First 4 | ForEach-Object { '{0} {1:N0}%' -f $_.Name, $_.Pct }) -join ' - ') }
    $top = if ($args -contains '-a') { 999 } else { 6 }
    $cols = 'Blue', 'Green', 'Yellow', 'Magenta', 'Cyan', 'Red', 'DarkBlue', 'DarkGreen', 'DarkYellow', 'DarkMagenta', 'DarkCyan', 'DarkRed'
    $w = [Math]::Min(60, [Math]::Max(20, (Cols) - 4)); $used = 0
    Write-Host '  ' -NoNewline
    for ($i = 0; $i -lt [Math]::Min($top, $st.Count); $i++) {
        $c = [Math]::Max(1, [int][Math]::Round($st[$i].Pct / 100 * $w)); if ($used + $c -gt $w) { $c = $w - $used }; $used += $c
        Write-Host ([string][char]0x2588 * $c) -ForegroundColor $cols[$i % 12] -NoNewline
    }
    Write-Host ([string][char]0x2591 * [Math]::Max(0, $w - $used))
    for ($i = 0; $i -lt [Math]::Min($top, $st.Count); $i++) { Write-Host '  * ' -ForegroundColor $cols[$i % 12] -NoNewline; '{0,-18} {1,5:N1}%' -f $st[$i].Name, $st[$i].Pct }
    $other = ($st | Select-Object -Skip $top | Measure-Object Pct -Sum).Sum
    if ($other) { '  * {0,-18} {1,5:N1}%' -f 'Other', $other }
}

function global:run {
    if ($args[0] -eq 'langs') { langs; return }
    $o = [System.Collections.Generic.List[object]]::new()
    function Add-Opt($n, $d, $c) { $o.Add([pscustomobject]@{ Name = $n; What = $d; Cmd = $c }) }
    if (Test-Path package.json) {
        $pm = if (Test-Path pnpm-lock.yaml) { 'pnpm' } elseif ((Test-Path bun.lockb) -or (Test-Path bun.lock)) { 'bun' } elseif (Test-Path yarn.lock) { 'yarn' } else { 'npm' }
        if (-not (Test-Path node_modules)) { Add-Opt 'install' 'download the packages this project needs (do this first)' "$pm install" }
        $sc = (Get-Content package.json -Raw | ConvertFrom-Json).scripts
        if ($sc) {
            foreach ($p in $sc.PSObject.Properties) {
                $d = switch ($p.Name) { 'dev' { 'start it for development (reloads when you save)' } 'start' { 'start the app' } 'build' { 'make the final version for hosting' } 'test' { 'run the tests' } 'lint' { 'check the code for mistakes' } default { $p.Value } }
                $c = if ($pm -eq 'npm' -and $p.Name -in 'start', 'test') { "npm $($p.Name)" } else { "$pm run $($p.Name)" }
                Add-Opt $p.Name $d $c
            }
        }
        Add-Opt 'outdated' 'see which packages have updates' "$pm outdated"
    }
    if ((Test-Path pyproject.toml) -or (Test-Path requirements.txt) -or (Get-ChildItem *.py -ErrorAction SilentlyContinue)) {
        $req = if (Test-Path requirements.txt) { '-r requirements.txt' } else { '-e .' }
        if ((Test-Path uv.lock) -and (Has uv)) { Add-Opt 'sync' 'install what this project needs (uv)' 'uv sync' }
        elseif (-not (Test-Path .venv) -and ((Test-Path requirements.txt) -or (Test-Path pyproject.toml))) { Add-Opt 'venv' 'make a private python space (.venv) and install what it needs' "python -m venv .venv; .venv\Scripts\pip install $req" }
        elseif (Test-Path .venv) { Add-Opt 'install' 'install what this project needs into .venv' ".venv\Scripts\pip install $req" }
        $py = if (Test-Path .venv\Scripts\python.exe) { '.venv\Scripts\python' } else { 'python' }
        foreach ($f in 'main.py', 'app.py', 'manage.py', 'server.py', 'run.py') {
            if (Test-Path $f) { if ($f -eq 'manage.py') { Add-Opt 'runserver' 'start the django site' "$py manage.py runserver" } else { Add-Opt ($f -replace '\.py$', '') "run $f" "$py $f" } }
        }
        if ((Test-Path tests) -or (Get-ChildItem test_*.py -ErrorAction SilentlyContinue)) { Add-Opt 'pytest' 'run the tests' "$py -m pytest" }
    }
    if ((Test-Path Makefile) -and (Has make)) { Select-String -Path Makefile -Pattern '^([A-Za-z0-9][A-Za-z0-9_.-]*):([^=]|$)' | ForEach-Object { $_.Matches[0].Groups[1].Value } | Sort-Object -Unique | ForEach-Object { Add-Opt "make-$_" "make target '$_'" "make $_" } }
    if (Test-Path Cargo.toml) { Add-Opt 'cargo-run' 'build and start it' 'cargo run'; Add-Opt 'cargo-test' 'run the tests' 'cargo test'; Add-Opt 'cargo-build' 'make the fast final version' 'cargo build --release' }
    if (Test-Path go.mod) { Add-Opt 'go-run' 'build and start it' 'go run .'; Add-Opt 'go-test' 'run the tests' 'go test ./...'; Add-Opt 'go-build' 'make the final program' 'go build .' }
    if (@('compose.yaml', 'compose.yml', 'docker-compose.yml', 'docker-compose.yaml') | Where-Object { Test-Path $_ }) {
        Add-Opt 'up' 'start all the containers in the background' 'docker compose up -d'; Add-Opt 'down' 'stop them' 'docker compose down'; Add-Opt 'logs' 'watch what they print' 'docker compose logs -f'
    }
    # everything else: config/projects.txt (php, ruby, java, .net, flutter, hugo...)
    $seen = @{}
    foreach ($l in [IO.File]::ReadAllLines((Join-Path $env:MYTERM_HOME 'config\projects.txt'))) {
        if ($l -match '^\s*(#|$)') { continue }
        $p = $l -split '\|'; if ($p.Count -lt 4 -or $seen[$p[1]]) { continue }
        $m = $p[0]; $not = $m.StartsWith('!'); $m = $m.TrimStart('!'); $txt = $null
        if ($m -match '^(.+?)~(.+)$') { $m = $Matches[1]; $txt = $Matches[2] }
        $hit = @(Get-Item $m -Force -ErrorAction SilentlyContinue | Where-Object { -not $txt -or (Select-String -LiteralPath $_.FullName -Pattern $txt -SimpleMatch -Quiet) }).Count -gt 0
        if ($hit -eq $not) { continue }
        $cmd = if ($p.Count -ge 5 -and $p[4]) { $p[4] } else { $p[3] -replace ' && ', '; ' }
        Add-Opt $p[1] $p[2] $cmd; $seen[$p[1]] = 1
    }
    Get-ChildItem *.ps1 -File -ErrorAction SilentlyContinue | ForEach-Object { Add-Opt $_.BaseName "run the script $($_.Name)" ".\$($_.Name)" }
    if ($o.Count -eq 0) { Say "i don't see a project here (no package.json, python files, Makefile...)."; Say 'go into your project folder first, or try: learn npm'; return }
    $pickName = $args[0]
    if ($pickName -in '-h', '--help') { 'run - see what you can do in this project folder, and run it.'; '  run          pick from the list'; '  run <name>   run one directly (run dev, run test)'; '  run list     print the list'; return }
    $ll = langs -l
    if ($pickName -eq 'list') { if ($ll) { Write-Host "  written in: $ll`n" -ForegroundColor DarkGray }; $o | ForEach-Object { '  {0,-14} {1}' -f $_.Name, $_.What }; return }
    if (-not $pickName) {
        $sel = $o | ForEach-Object { '{0,-14} {1}' -f $_.Name, $_.What } | Pick --prompt='run > ' --header="$(if ($ll) { "$ll   |   " })enter = run it"
        if (-not $sel) { return }
        $pickName = ($sel -split '\s+')[0]
    }
    $hit = $o | Where-Object { $_.Name -in $pickName, "make-$pickName", "cargo-$pickName", "go-$pickName" } | Select-Object -First 1
    if (-not $hit) { Warn "nothing called '$pickName' here. see: run list"; return }
    Say "running: $($hit.Cmd)"
    Explain "this is the same as typing '$($hit.Cmd)' yourself. next time you can type it directly."
    Invoke-Expression $hit.Cmd
}

# tools: reads the same list as the linux/mac version (config/tools.txt)
function ToolRows {
    Get-Content (Join-Path $env:MYTERM_HOME 'config\tools.txt') | Where-Object { $_ -match '\|' -and $_ -notmatch '^\s*#' } | ForEach-Object {
        $f = $_.Split('|')
        [pscustomobject]@{ Name = $f[0]; Group = $f[1]; What = $f[2]; Try = $f[3]; Win = $f[5].Trim(); Check = $f[6].Trim(); Login = $(if ($f.Count -gt 7) { $f[7].Trim() } else { '' }) }
    }
}
function ToolInstalled($t) {
    $c = if ($t.Check) { $t.Check } else { $t.Name }
    if ($c -eq '-') { return $false }
    foreach ($b in $c.Split(',')) { if (Has $b) { return $true } }
    return $false
}
function ToolInstall($t) {
    $w = $t.Win
    if (-not $w -or $w -eq '-') { Warn "$($t.Name) isn't available on windows."; return $false }
    Say "installing $($t.Name)..."
    switch -Regex ($w) {
        '^npm:(.+)' { if (-not (Has npm)) { Warn 'needs node + npm first. run: tools nodejs'; return $false }; npm install -g $Matches[1]; return ($LASTEXITCODE -eq 0) }
        '^pip:(.+)' {
            $py = @('python', 'py') | Where-Object { Has $_ } | Select-Object -First 1
            if (-not $py) { Warn 'needs python first. run: tools python'; return $false }
            if (Has pipx) { pipx install $Matches[1] } else { & $py -m pip install --user $Matches[1] }; return ($LASTEXITCODE -eq 0)
        }
        '^scoop:(.+)' { if (-not (Has scoop)) { Warn 'needs scoop (scoop.sh).'; return $false }; scoop install $Matches[1]; return ($LASTEXITCODE -eq 0) }
        '^fn:lazyvim' {
            # LazyVim's own steps: back up any old neovim config, then clone the starter
            if (-not (Has nvim)) { winget install --id Neovim.Neovim -e --silent --accept-source-agreements --accept-package-agreements }
            $d = Join-Path $env:LOCALAPPDATA 'nvim'; $stamp = Get-Date -Format yyyyMMdd-HHmmss
            if (Test-Path $d) {
                if (-not (Ask "move your current neovim config to nvim.backup.$stamp and install LazyVim?" 'y' -Risky)) { return $false }
                Move-Item $d "$d.backup.$stamp"
                if (Test-Path "$d-data") { Move-Item "$d-data" "$d-data.backup.$stamp" }
            }
            git clone -q --depth 1 https://github.com/LazyVim/starter $d; Remove-Item (Join-Path $d '.git') -Recurse -Force
            return $true
        }
        '^fn:supabase' {
            if (-not (Has scoop)) { Warn 'supabase on windows installs through scoop. get it at scoop.sh, then run: tools supabase'; return $false }
            scoop bucket add supabase https://github.com/supabase/scoop-bucket.git; scoop install supabase; return ($LASTEXITCODE -eq 0)
        }
        '^fn:winutil' {
            Say "winutil is chris titus's toolbox. it runs his script from christitus.com/win and needs admin."
            if (Ask 'run it now?' 'y' -Risky) { Start-Process powershell -Verb RunAs -ArgumentList '-NoProfile', '-Command', 'irm https://christitus.com/win | iex'; return $true }
            return $false
        }
        default {
            if (-not (Has winget)) { Warn 'needs winget (App Installer from the Microsoft Store).'; return $false }
            winget install --id $w -e --silent --accept-source-agreements --accept-package-agreements
            return ($LASTEXITCODE -eq 0 -or $LASTEXITCODE -eq -1978335189)   # that code = already installed
        }
    }
}
function ToolInfo($name) {
    $t = ToolRows | Where-Object Name -EQ $name | Select-Object -First 1
    if (-not $t) { Warn "no tool called '$name'."; return }
    Write-Host "$($t.Name)  ($($t.Group))" -ForegroundColor White
    "  $($t.What)"; ''
    "  try it:     $($t.Try)"
    if ($t.Login) { "  sign in:    $($t.Login)" }
    "  install:    $(if ($t.Win -and $t.Win -ne '-') { $t.Win } else { 'not available on windows' })"
    "  status:     $(if (ToolInstalled $t) { 'installed' } else { 'not installed' })"
}
function global:tools {
    $all = ToolRows | Where-Object { $_.Win -and $_.Win -ne '-' }
    $what = $args[1]
    switch ($args[0]) {
        { $_ -in '-h', '--help', 'help' } {
            'tools - 100+ handy tools you can install whenever you want.'
            '  tools              open the list (type to search, tab = mark, enter = install)'
            '  tools <name> ...   install these right away'
            '  tools list [group] print them        tools info <name>  details'
            return
        }
        'login' {
            $rows = ToolRows | Where-Object { $_.Login -and (ToolInstalled $_) } | ForEach-Object { '{0,-13} {1}' -f $_.Name, $_.Login }
            if (-not $rows) { Say 'none of the tools you have need a sign in. (gh, supabase, vercel... show up here once installed)'; return }
            $sel = $rows | Pick --prompt='sign in > ' --header='enter = sign in to it'
            if ($sel) { $c = $sel.Substring(14).Trim(); Say "running: $c"; Invoke-Expression $c }
            return
        }
        'list' { $all | Where-Object { -not $what -or $_.Group -eq $what } | ForEach-Object { '{0} {1,-13} {2,-9} {3}' -f $(if (ToolInstalled $_) { '*' } else { ' ' }), $_.Name, $_.Group, $_.What }; return }
        'info' { ToolInfo $what; return }
        '--preview' { ToolInfo $what; return }
    }
    $names = @($args)
    if (-not $names) {
        if ((Level) -eq 'beginner') {
            # beginners: pick a group first, it's less scary than 120 lines
            $info = @{ git = 'save and share code'; editor = 'write and edit code'; lang = 'programming languages: python, node, go, rust...'; files = 'find, move, sync and clean up files'
                text = 'search and read text'; data = 'json, csv and databases'; web = 'web servers, putting sites online, testing apis'; cloud = 'docker, servers, supabase, firebase, aws...'
                net = 'network checks'; system = 'see and control your computer'; media = 'video, audio and images'; security = 'security checks (for your own stuff)'
                ai = 'AI coding helpers: claude, gemini, codex, copilot...'; fun = 'just for fun'; desktop = 'window managers and desktop extras'; android = 'phone stuff' }
            $groups = @('everything     show all tools in one list') + ($all | Group-Object Group | ForEach-Object { '{0,-9} {1,-3} {2}' -f $_.Name, $_.Count, $info[$_.Name] })
            $g = $groups | Pick --prompt='what kind of tool? > ' --header='pick a group. you can also just type to search'
            if (-not $g) { return }
            $g = ($g -split '\s+')[0]
            if ($g -ne 'everything') { $all = $all | Where-Object Group -EQ $g }
        }
        $self = "pwsh -NoLogo -NoProfile -Command `"`$env:MYTERM_LIBONLY='1'; . '$env:MYTERM_HOME\shells\pwsh\profile.ps1'; tools --preview {2}`""
        if (-not (Has pwsh)) { $self = $self -replace '^pwsh', 'powershell' }
        $sel = $all | ForEach-Object { '{0} {1,-13} {2,-9} {3}' -f $(if (ToolInstalled $_) { '*' } else { ' ' }), $_.Name, $_.Group, $_.What } |
            Pick --multi --prompt='install > ' --header='tab = mark   enter = install   * = already installed' "--preview=$self" "--preview-window=$(PreviewPos)"
        $names = @($sel | ForEach-Object { $_.Substring(2).Trim().Split(' ')[0] })
    }
    if (-not $names) { Say 'nothing picked.'; return }
    Explain "tools uses winget (windows' own app installer) to download programs. after it's done, type the 'try it' command to start."
    $done = @(); $failed = @()
    foreach ($n in $names) {
        $t = ToolRows | Where-Object Name -EQ $n | Select-Object -First 1
        if (-not $t) { Warn "no tool called '$n'. see: tools list"; $failed += $n; continue }
        $okInst = ToolInstall $t
        # new programs land in new folders. re-read PATH and the program list so they work right away
        $env:PATH = (@([Environment]::GetEnvironmentVariable('PATH', 'Machine'), [Environment]::GetEnvironmentVariable('PATH', 'User'), $env:PATH) -join ';'); ResetHas
        if ($okInst) { $done += $t } else { $failed += $n }
    }
    if ($done) {
        ''; Ok "installed. here's how to start:"
        $done | ForEach-Object { '  {0,-13} {1}' -f $_.Name, $_.Try }
        Say 'new commands not found? open a new terminal tab.'
        foreach ($t in $done | Where-Object Login) {
            Explain "$($t.Name) works with an online account. signing in connects this computer to it. you can do it later with: tools login"
            if (Ask "sign in to $($t.Name) now? (runs: $($t.Login))") { Invoke-Expression $t.Login }
        }
    }
    if ($failed) { Warn "these didn't install: $($failed -join ' ')" }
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
function global:serve { share @args }
function global:ff { fastfetch @args }
function global:path { $env:PATH -split ';' }
function global:now { Get-Date -Format 'yyyy-MM-dd HH:mm:ss' }
function global:weather { (Invoke-WebRequest 'https://wttr.in?format=3' -UseBasicParsing).Content }
function global:cheat($cmd) { (Invoke-WebRequest "https://cheat.sh/$cmd" -UseBasicParsing -UserAgent 'curl').Content }
function global:pwshrc { & $env:EDITOR $PROFILE }
function global:reload! { . $PROFILE }
function global:ft { search @args }
# these pick eza/bat/nvim when you run them, not at startup, so a new tab opens faster
function global:ls { if (Has eza) { eza --icons=auto --group-directories-first @args } else { Get-ChildItem @args } }
function global:la { if (Has eza) { eza --icons=auto -la --group-directories-first --git @args } else { Get-ChildItem -Force @args } }
function global:l { la @args }
function global:lt { if (Has eza) { eza --icons=auto --tree --level=2 @args } else { Get-ChildItem -Recurse -Depth 1 @args } }
function global:cat { if (Has bat) { bat -pp @args } else { Get-Content @args } }
function global:v { if (Has nvim) { nvim @args } else { notepad @args } }
function global:vi { v @args }
function global:vim { v @args }

# ===========================================================================
# myterm: menu, help, update, doctor, uninstall
# ===========================================================================
function global:myterm {
    $menu = [ordered]@{
        'start    learn - easy guides (npm, git, docker, hosting...)' = { learn }
        'start    run - what can I run in this folder?' = { run }
        'start    langs - which languages is this project in?' = { langs }
        'start    shortcuts - see them all, add your own' = { shortcut }
        'start    my level: beginner / pro / advanced' = { myterm level }
        'style    colors - pick a color theme' = { theme }
        'style    font - install a nerd font' = { font }
        'style    prompt - arrow, frame, pill shape' = { style }
        'style    ascii art on the dashboard' = { art }
        'style    your name on the dashboard' = { $n = Read-Host 'your name'; if ($n) { myname $n } }
        'style    dashboard on startup: off' = { welcome off }
        'style    dashboard on startup: on' = { welcome on }
        'style    reset colors and prompt' = { theme reset; style reset }
        'install  tools - pick from 100+ (git, node, docker, caddy...)' = { tools }
        'install  update windows apps (winget)' = { upgrade }
        'install  update myterm itself' = { myterm update }
        'install  check what is installed' = { myterm doctor }
        'files    browse files with preview' = { files }
        'files    search text inside files' = { $t = Read-Host 'text to find'; if ($t) { search $t } }
        'files    backup - save folders with a tag' = { backup }
        'files    backups - restore one' = { backup restore }
        'files    delete many files/folders (recycle bin)' = { delete }
        'files    find big files' = { bigfiles }
        'files    biggest things in this folder' = { disk }
        'files    quick notes - show' = { note }
        'files    quick notes - add' = { $t = Read-Host 'note'; if ($t) { note $t } }
        'network  my ip addresses' = { myip }
        'network  share this folder' = { share }
        'system   stop running programs' = { killapp }
        'system   clean temp files' = { cleanup }
        'system   git good defaults' = { gitsetup }
        'help     all commands' = { myterm help }
        'help     keyboard shortcuts' = { myterm keys }
        'help     uninstall myterm' = { myterm uninstall }
    }
    switch ($args[0]) {
        { $_ -in $null, 'menu' } {
            $keys = @($menu.Keys)
            if (Test-Path (Join-Path $env:MYTERM_STATE 'update-available')) { $menu['install  >> update available - get it now'] = { myterm update }; $keys = @('install  >> update available - get it now') + $keys }
            $k = $keys | Pick --prompt='myterm > ' --header='type to search   enter = open   esc = close'
            if ($k) { & $menu[$k] }
        }
        { $_ -in 'help', '-h', '--help' } {
            Write-Host "`n  myterm on windows - the menu: type 'myterm' or press alt+m`n"
            $menu.Keys | ForEach-Object { "  $_" }
            "`n  shortcuts: q c h .. ... mkcd touch which  ls la lt cat  g ga gc gp gl gs gd  v py"
            "  full guide: $env:MYTERM_HOME\docs\COMMANDS.md`n"
        }
        'icons' {
            $f = Join-Path $env:MYTERM_STATE 'icons'
            switch ($args[1]) {
                'on' { WriteUtf8 $f 'on'; Ok 'icons and art: on. open a new tab.' }
                'off' { WriteUtf8 $f 'off'; Ok 'plain mode: on. open a new tab.' }
                'auto' { Remove-Item $f -ErrorAction SilentlyContinue; Ok 'myterm decides by itself again.' }
                default { [void](IconCheck); Say 'open a new tab to see it.' }
            }
            return
        }
        'level' {
            $lv = $args[1]
            if (-not $lv) {
                "  you are: $(Level)`n"
                $lv = ("beginner   explains things and asks before doing them", "pro        short messages, answers easy questions for you", "advanced   quiet. details only when you ask (--help, learn)" | Pick --prompt='level > ')
                if (-not $lv) { return }
                $lv = ($lv -split '\s+')[0]
            }
            if ($lv -notin 'beginner', 'pro', 'advanced') { Warn 'pick one: beginner, pro or advanced'; return }
            WriteUtf8 (Join-Path $env:MYTERM_STATE 'level') $lv
            Ok "level set to $lv."
            if ($lv -eq 'beginner') { Say "you'll see little '|' notes explaining things. 'learn' has easy guides." }
            if ($lv -eq 'advanced') { Say "it'll stay quiet now. risky things (deleting, running scripts) still ask." }
        }
        'keys' {
            "`n  alt+m       open the myterm menu`n  ctrl+r      search history`n  ctrl+t      pick a file (needs PSFzf, optional)`n  right arrow accept the grey suggestion`n  tab         complete, with a menu`n  ctrl+l      clear screen`n  in menus: type = search, tab = mark, enter = choose, esc = cancel`n"
        }
        'update' {
            git -C $env:MYTERM_HOME fetch -q 2>$null
            $new = git -C $env:MYTERM_HOME log --format='  - %s' 'HEAD..@{u}' 2>$null
            if (-not $new) { Remove-Item (Join-Path $env:MYTERM_STATE 'update-available') -ErrorAction SilentlyContinue; Ok 'you already have the latest version.'; return }
            Say "what's new:"; $new
            Say 'updating...'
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
# old names from the first version still work
Set-Alias -Scope Global -Name amv -Value settings -Option AllScope -Force
Set-Alias -Scope Global -Name beam -Value webterm -Option AllScope -Force
Set-Alias -Scope Global -Name copyclip -Value copyfile -Option AllScope -Force
Set-Alias -Scope Global -Name dash -Value welcome -Option AllScope -Force
Set-Alias -Scope Global -Name duf -Value disk -Option AllScope -Force
Set-Alias -Scope Global -Name findbig -Value bigfiles -Option AllScope -Force
Set-Alias -Scope Global -Name fkill -Value killapp -Option AllScope -Force
Set-Alias -Scope Global -Name freplace -Value replace -Option AllScope -Force
Set-Alias -Scope Global -Name ftext -Value search -Option AllScope -Force
Set-Alias -Scope Global -Name gfix -Value gitsetup -Option AllScope -Force
Set-Alias -Scope Global -Name kawai -Value art -Option AllScope -Force
Set-Alias -Scope Global -Name ninja -Value tools -Option AllScope -Force
Set-Alias -Scope Global -Name peek -Value files -Option AllScope -Force
Set-Alias -Scope Global -Name rep -Value pastefile -Option AllScope -Force
Set-Alias -Scope Global -Name reveal -Value myip -Option AllScope -Force
Set-Alias -Scope Global -Name runclip -Value runcopied -Option AllScope -Force
Set-Alias -Scope Global -Name scrub -Value cleanup -Option AllScope -Force
Set-Alias -Scope Global -Name setbg -Value wallpaper -Option AllScope -Force
Set-Alias -Scope Global -Name setlook -Value font -Option AllScope -Force
Set-Alias -Scope Global -Name setname -Value myname -Option AllScope -Force
Set-Alias -Scope Global -Name setprompt -Value style -Option AllScope -Force
Set-Alias -Scope Global -Name setrepo -Value mirror -Option AllScope -Force
Set-Alias -Scope Global -Name setstyle -Value theme -Option AllScope -Force
Set-Alias -Scope Global -Name snatch -Value getapk -Option AllScope -Force
Set-Alias -Scope Global -Name tssh -Value sshserver -Option AllScope -Force
Set-Alias -Scope Global -Name up -Value upgrade -Option AllScope -Force
Set-Alias -Scope Global -Name warp -Value phone -Option AllScope -Force

LoadShortcuts

if ($env:MYTERM_LIBONLY) { return }

[Console]::OutputEncoding = [Text.Encoding]::UTF8
# opened from the start menu or by clicking pwsh.exe, powershell starts inside its own program
# folder (C:\Program Files\WindowsApps\..., read only). start in your home folder instead.
$here = (Get-Location).Path
if ($here -like "$env:ProgramFiles*" -or $here -like "${env:ProgramFiles(x86)}*" -or $here -like "$env:SystemRoot*" -or $here -eq $PSHOME) { Set-Location $HOME }
$env:PATH = "$(Join-Path $env:MYTERM_STATE 'bin');$HOME\.local\bin;$env:PATH"
if (-not $env:EDITOR) { $env:EDITOR = if (Has nvim) { 'nvim' } elseif (Has code) { 'code --wait' } else { 'notepad' } }

# colors chosen with theme
$osc = Join-Path $env:MYTERM_STATE 'colors.osc'
if (Test-Path $osc) { [Console]::Write((ReadUtf8 $osc)) }

# suggestions as you type + nicer completion
# powershell already loads PSReadLine in a normal window. only load it if it's not there
# (checking with -ListAvailable scans every module folder, which is slow)
if (-not (Get-Module PSReadLine)) { Import-Module PSReadLine -ErrorAction SilentlyContinue }
if (Get-Module PSReadLine) {
    Set-PSReadLineOption -EditMode Windows -BellStyle None -HistoryNoDuplicates
    try { Set-PSReadLineOption -PredictionSource History -Colors @{ InlinePrediction = "$ESC[90m"; Command = "$ESC[34m"; Parameter = "$ESC[37m"; String = "$ESC[32m" } } catch {}
    Set-PSReadLineKeyHandler -Key Tab -Function MenuComplete
    Set-PSReadLineKeyHandler -Key UpArrow -Function HistorySearchBackward
    Set-PSReadLineKeyHandler -Key DownArrow -Function HistorySearchForward
    Set-PSReadLineKeyHandler -Chord 'Alt+m' -ScriptBlock { [Microsoft.PowerShell.PSConsoleReadLine]::RevertLine(); [Microsoft.PowerShell.PSConsoleReadLine]::Insert('myterm'); [Microsoft.PowerShell.PSConsoleReadLine]::AcceptLine() }
}

$zInit = CachedInit zoxide 'init', 'powershell', '--cmd', 'cd'
if ($zInit) { . $zInit }

if (-not (Test-Path (Join-Path $env:MYTERM_STATE 'icons')) -and (Fancy) -and -not [Console]::IsInputRedirected) { [void](IconCheck) }
$userToml = Join-Path $env:MYTERM_STATE 'starship.user.toml'
$env:STARSHIP_CONFIG = if (Test-Path $userToml) { $userToml } elseif (-not (Fancy)) { Join-Path $env:MYTERM_HOME 'config\starship-plain.toml' } else { $PromptOut }
if (-not (Test-Path $PromptOut)) { PromptBuild }
$sInit = CachedInit starship 'init', 'powershell', '--print-full-init'
if ($sInit) { . $sInit }

welcome --startup
