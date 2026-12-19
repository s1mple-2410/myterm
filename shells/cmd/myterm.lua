-- shells/cmd/myterm.lua - myterm for CMD, loaded by Clink (https://chrisant996.github.io/clink/)
--
-- clink gives cmd.exe the things it's missing: history search, suggestions,
-- tab completion with a menu. on top of that we add:
--   * the same starship prompt as everywhere else
--   * the same short aliases (doskey macros, see aliases.doskey)
--   * `myterm`, `theme`, `welcome` and the other commands, which run through powershell
--
-- installed with:  clink installscripts %USERPROFILE%\.myterm\shells\cmd

local home = os.getenv("MYTERM_HOME") or (os.getenv("USERPROFILE") .. "\\.myterm")
local state = os.getenv("USERPROFILE") .. "\\.config\\myterm"
os.setenv("MYTERM_HOME", home)
os.setenv("MYTERM_STATE", state)

-- our command shims (myterm.cmd, theme.cmd, ...) live here. only for this window,
-- we don't touch your permanent PATH.
os.setenv("PATH", home .. "\\shells\\cmd\\bin;" .. (os.getenv("PATH") or ""))

-- short aliases
os.execute('doskey /macrofile="' .. home .. '\\shells\\cmd\\aliases.doskey"')

-- your own shortcuts (shortcut add) and commands (shortcut new)
os.setenv("PATH", state .. "\\bin;" .. (os.getenv("PATH") or ""))
local sf = io.open(state .. "\\shortcuts", "r")
if sf then
  local macros = {}
  for line in sf:lines() do
    local n, c = line:match("^%s*([%w_%.%-]+)%s*=%s*(.-)%s*$")
    if n and c ~= "" then macros[#macros + 1] = n .. "=" .. c .. " $*" end
  end
  sf:close()
  if #macros > 0 then
    local mf = state .. "\\shortcuts.doskey"
    local out = io.open(mf, "w")
    if out then out:write(table.concat(macros, "\n") .. "\n"); out:close(); os.execute('doskey /macrofile="' .. mf .. '"') end
  end
end

-- prompt
local user_toml = state .. "\\starship.user.toml"
-- the old console window can't draw icons (they'd show as '?'), so it gets the plain prompt
local icons_file = io.open(state .. "\\icons", "r")
local icons = icons_file and icons_file:read("*l") or nil
if icons_file then icons_file:close() end
local fancy = icons == "on" or (icons ~= "off" and (os.getenv("WT_SESSION") or os.getenv("TERM_PROGRAM") or os.getenv("WEZTERM_EXECUTABLE")))
if os.isfile(user_toml) then os.setenv("STARSHIP_CONFIG", user_toml)
elseif not fancy then os.setenv("STARSHIP_CONFIG", home .. "\\config\\starship-plain.toml")
else os.setenv("STARSHIP_CONFIG", state .. "\\starship.toml") end

local f = io.popen("starship init cmd 2>nul")
if f then
  local code = f:read("*a"); f:close()
  if code and #code > 0 then load(code)() end
end

-- clink niceties: grey suggestions from history, fzf-style tab menu
settings.set("autosuggest.enable", true)
settings.set("autosuggest.strategy", "match_prev_cmd history completion")
