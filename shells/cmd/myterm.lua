-- shells/cmd/myterm.lua - myterm for CMD, loaded by Clink (https://chrisant996.github.io/clink/)
--
-- clink gives cmd.exe the things it's missing: history search, suggestions,
-- tab completion with a menu. on top of that we add:
--   * the same starship prompt as everywhere else
--   * the same short aliases (doskey macros, see aliases.doskey)
--   * `myterm`, `setstyle`, `dash` and the other commands, which run through powershell
--
-- installed with:  clink installscripts %USERPROFILE%\.myterm\shells\cmd

local home = os.getenv("MYTERM_HOME") or (os.getenv("USERPROFILE") .. "\\.myterm")
local state = os.getenv("USERPROFILE") .. "\\.config\\myterm"
os.setenv("MYTERM_HOME", home)
os.setenv("MYTERM_STATE", state)

-- our command shims (myterm.cmd, setstyle.cmd, ...) live here. only for this window,
-- we don't touch your permanent PATH.
os.setenv("PATH", home .. "\\shells\\cmd\\bin;" .. (os.getenv("PATH") or ""))

-- short aliases
os.execute('doskey /macrofile="' .. home .. '\\shells\\cmd\\aliases.doskey"')

-- prompt
local user_toml = state .. "\\starship.user.toml"
if os.isfile(user_toml) then os.setenv("STARSHIP_CONFIG", user_toml)
else os.setenv("STARSHIP_CONFIG", state .. "\\starship.toml") end

local f = io.popen("starship init cmd 2>nul")
if f then
  local code = f:read("*a"); f:close()
  if code and #code > 0 then load(code)() end
end

-- clink niceties: grey suggestions from history, fzf-style tab menu
settings.set("autosuggest.enable", true)
settings.set("autosuggest.strategy", "match_prev_cmd history completion")
