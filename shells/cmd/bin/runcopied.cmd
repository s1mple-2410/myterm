@echo off
rem shim: runs the powershell version of 'runcopied' so it works in cmd too.
where pwsh >nul 2>nul && (set "_ps=pwsh") || (set "_ps=powershell")
%_ps% -NoLogo -NoProfile -ExecutionPolicy Bypass -Command "$env:MYTERM_LIBONLY='1'; . $env:MYTERM_HOME\shells\pwsh\profile.ps1; runcopied" %*
