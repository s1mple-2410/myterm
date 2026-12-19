# shells/pwsh/swatch.ps1 - draws a theme preview for `setstyle` on windows.
# fzf runs this for the highlighted theme. usage: swatch.ps1 <theme-name>
param([string]$Name)
$e = [char]27
$f = $null
foreach ($d in (Join-Path $HOME '.config\myterm\themes'), (Join-Path $PSScriptRoot '..\..\themes')) {
    $p = Join-Path $d "$Name.properties"; if (Test-Path $p) { $f = $p; break }
}
if (-not $f) { "no theme '$Name'"; exit }
$t = @{}; foreach ($l in Get-Content $f) { if ($l -match '^(\w+)=#([0-9A-Fa-f]{6})') { $t[$Matches[1]] = $Matches[2] } }
function rgb($h) { '{0};{1};{2}' -f [Convert]::ToInt32($h.Substring(0, 2), 16), [Convert]::ToInt32($h.Substring(2, 2), 16), [Convert]::ToInt32($h.Substring(4, 2), 16) }
(Get-Content $f -First 1) -replace '^#\s*', ''
''
"$e[48;2;$(rgb $t.background)m$e[38;2;$(rgb $t.foreground)m  ~/projects > git status               $e[0m"
"$e[48;2;$(rgb $t.background)m$e[38;2;$(rgb $t.color8)m  on branch main, all clean            $e[0m"
''
-join (0..7 | ForEach-Object { "$e[48;2;$(rgb $t["color$_"])m    $e[0m" })
-join (8..15 | ForEach-Object { "$e[48;2;$(rgb $t["color$_"])m    $e[0m" })
