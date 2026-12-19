#!/usr/bin/env bash
# uninstall.sh - remove myterm and put your old files back.
#
# usage:  myterm uninstall   (or: off, or: bash ~/.myterm/uninstall.sh)
#         add --yes to skip the questions
#
# it uses the backup the installer made (in ~/.config/myterm/backup/).
# files you had before go back, files myterm added get removed.

MYTERM_HOME="${MYTERM_HOME:-$HOME/.myterm}"
[ "${1:-}" = --yes ] && export MYTERM_YES=1
. "$MYTERM_HOME/core/lib.sh" 2>/dev/null || {
  # repo already gone? fall back to the basics
  MYTERM_STATE="${XDG_CONFIG_HOME:-$HOME/.config}/myterm"
  say() { echo ":: $*"; }; ok() { echo "ok $*"; }; warn() { echo "!! $*"; }
  ask() { [ -n "${MYTERM_YES:-}" ] && return 0; printf '?? %s [y/N] ' "$1"; read -r r </dev/tty; case "$r" in y|Y) return 0 ;; esac; return 1; }
  is_termux() { [ -d /data/data/com.termux/files/usr ]; }
}

say "this removes myterm and restores the files you had before installing it."
ask "continue?" || exit 0

# the oldest backup holds your real original files (later ones may hold myterm's own)
backup=$(ls -d "$MYTERM_STATE"/backup/*/ 2>/dev/null | head -1)
if [ -n "$backup" ] && [ -f "$backup/manifest" ]; then
  say "restoring from $backup"
  # first-seen entry per file wins, so a file is restored to its very first state
  awk -F'|' '!seen[$2]++' "$backup/manifest" | while IFS='|' read -r kind rel; do
    case "$kind" in
      restore) mkdir -p "$(dirname "$HOME/$rel")"; cp -a "$backup/$rel" "$HOME/$rel" && ok "restored ~/$rel" ;;
      new)     rm -f "$HOME/$rel" && ok "removed ~/$rel" ;;
    esac
  done
  # move used backups aside so a later reinstall + uninstall starts fresh
  mkdir -p "$MYTERM_STATE/backup-used" && mv "$MYTERM_STATE"/backup/* "$MYTERM_STATE/backup-used/" 2>/dev/null
else
  warn "no backup found, just removing myterm's files."
  grep -q 'myterm' "$HOME/.zshrc" 2>/dev/null && rm -f "$HOME/.zshrc" && ok "removed ~/.zshrc"
  rm -f "${XDG_CONFIG_HOME:-$HOME/.config}/fish/conf.d/myterm.fish"
fi

# colors on termux go back to the original
if is_termux; then
  [ -f "$MYTERM_STATE/colors.properties.orig" ] && cp "$MYTERM_STATE/colors.properties.orig" "$HOME/.termux/colors.properties"
  termux-reload-settings 2>/dev/null
fi

# default shell back to bash, if you want
case "$(basename "${SHELL:-}")" in
  zsh|fish)
    if ask "switch your default shell back to bash?"; then
      if is_termux; then chsh -s bash; else chsh -s "$(command -v bash)"; fi && ok "default shell is bash again."
    fi ;;
esac

if ask "also delete your myterm settings (name, notes, art, themes) in $MYTERM_STATE?"; then
  rm -rf "$MYTERM_STATE" && ok "settings deleted."
else
  say "kept your settings in $MYTERM_STATE (backups and notes are in there)."
fi

rm -rf "${XDG_DATA_HOME:-$HOME/.local/share}/zinit"
if [ -L "$MYTERM_HOME" ]; then rm -f "$MYTERM_HOME"; else rm -rf "$MYTERM_HOME"; fi
ok "myterm is gone. open a new terminal to see your old setup. thanks for trying it!"
