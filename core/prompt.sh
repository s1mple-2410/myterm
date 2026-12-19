# core/prompt.sh - read/write your prompt style and rebuild the starship config.
# used by: seticon, setframe, setpill, setprompt, myterm update, install.sh
#
# your choices live in ~/.config/myterm/prompt.conf like this:
#   ICON=❯
#   FRAME_TOP=╭─
#   FRAME_BOT=╰─
#   PILL_L=\ue0b6
#   PILL_R=\ue0b4
# (\uXXXX is fine, starship's config understands it)

PROMPT_CONF="$MYTERM_STATE/prompt.conf"
PROMPT_OUT="$MYTERM_STATE/starship.toml"
PROMPT_TEMPLATE="$MYTERM_HOME/config/starship.toml.in"

prompt_defaults() {
  cat <<'EOF'
ICON=❯
FRAME_TOP=╭─
FRAME_BOT=╰─
PILL_L=\ue0b6
PILL_R=\ue0b4
EOF
}

# prompt_get KEY  -> prints the saved value (or the default)
prompt_get() {
  local v
  v=$(grep -m1 "^$1=" "$PROMPT_CONF" 2>/dev/null) || v=$(prompt_defaults | grep -m1 "^$1=")
  printf '%s' "${v#*=}"
}

# prompt_set KEY VALUE  -> saves it. quotes get dropped, they'd break the toml.
prompt_set() {
  local key="$1" val tmp
  val=$(printf '%s' "$2" | tr -d '"\n')
  [ -f "$PROMPT_CONF" ] || prompt_defaults >"$PROMPT_CONF"
  tmp="$PROMPT_CONF.tmp"
  grep -v "^$key=" "$PROMPT_CONF" >"$tmp" 2>/dev/null
  printf '%s=%s\n' "$key" "$val" >>"$tmp"
  mv "$tmp" "$PROMPT_CONF"
}

# symbols you type yourself go through this first. starship treats $ [ ] ( ) \
# as special, and the config file needs \\ for a backslash, so we double-escape.
prompt_escape() { printf '%s' "$1" | sed -e 's/\\/\\\\\\\\/g' -e 's/[][()$]/\\\\&/g'; }

# fill the template and write ~/.config/myterm/starship.toml
prompt_build() {
  [ -f "$PROMPT_CONF" ] || prompt_defaults >"$PROMPT_CONF"
  # plain text replace (no regex), so any symbol you pick is safe
  awk -v conf="$PROMPT_CONF" '
    BEGIN {
      while ((getline line < conf) > 0) {
        i = index(line, "="); if (i == 0) continue
        val[substr(line, 1, i - 1)] = substr(line, i + 1)
      }
    }
    {
      out = $0
      for (k in val) {
        tag = "{{" k "}}"
        while ((p = index(out, tag)) > 0)
          out = substr(out, 1, p - 1) val[k] substr(out, p + length(tag))
      }
      print out
    }' "$PROMPT_TEMPLATE" >"$PROMPT_OUT.tmp" && mv "$PROMPT_OUT.tmp" "$PROMPT_OUT"
}

prompt_done() {
  prompt_build
  ok "prompt updated. open a new tab or press enter to see it."
}
