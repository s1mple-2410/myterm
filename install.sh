#!/usr/bin/env bash
# install.sh - set up myterm on android (termux), linux, macos, wsl or msys2.
#
# easy way (it asks you a few questions):
#   curl -fsSL https://raw.githubusercontent.com/Reinhart-py/myterm/main/install.sh | bash
#
# pro way (no questions):
#   bash install.sh --yes --preset full --shell both --name Alex
#
# options:
#   --preset minimal|recommended|full   how much to install (default: recommended)
#   --shell zsh|fish|both               which shell to set up (default: zsh)
#   --name NAME                         name for the dashboard
#   --yes, -y                           accept the defaults, don't ask anything
#   --dry-run                           show what would happen, change nothing
#   --local                             use this folder instead of downloading (for devs)
#   --no-chsh                           don't change your default shell
#   -h, --help                          show this
#
# what it touches: ~/.zshrc and/or fish's conf.d, plus ~/.termux on android.
# every file it replaces is backed up first, and `myterm uninstall` puts it back.

set -u
REPO_URL="${MYTERM_REPO:-https://github.com/Reinhart-py/myterm.git}"
MYTERM_HOME="${MYTERM_HOME:-$HOME/.myterm}"
MYTERM_STATE="${XDG_CONFIG_HOME:-$HOME/.config}/myterm"
STAMP=$(date +%Y%m%d-%H%M%S)
BACKUP="$MYTERM_STATE/backup/$STAMP"
LOG="$MYTERM_STATE/logs/install-$STAMP.log"

preset="" shell_choice="" name="" yes="" dry="" local_src="" chsh_ok=1
while [ $# -gt 0 ]; do
  case "$1" in
    --preset) preset="$2"; shift ;;
    --shell)  shell_choice="$2"; shift ;;
    --name)   name="$2"; shift ;;
    -y|--yes) yes=1 ;;
    --dry-run) dry=1 ;;
    --local)  local_src="$(cd "$(dirname "$0")" && pwd)" ;;
    --no-chsh) chsh_ok="" ;;
    -h|--help) sed -n '2,23p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    *) echo "unknown option: $1 (try --help)"; exit 1 ;;
  esac
  shift
done
[ -n "$yes" ] && export MYTERM_YES=1

# --- tiny helpers (the full ones live in core/lib.sh, which we don't have yet) ---
if [ -t 1 ]; then B=$'\e[1m' D=$'\e[90m' A=$'\e[34m' G=$'\e[32m' Y=$'\e[33m' R=$'\e[31m' N=$'\e[0m'
else B='' D='' A='' G='' Y='' R='' N=''; fi
step() { printf '\n%s==>%s %s%s%s\n' "$A" "$N" "$B" "$*" "$N"; }
say()  { printf '  %s\n' "$*"; }
good() { printf '  %sok%s %s\n' "$G" "$N" "$*"; }
bad()  { printf '  %s!!%s %s\n' "$Y" "$N" "$*"; }
has()  { command -v "$1" >/dev/null 2>&1; }
run()  { if [ -n "$dry" ]; then printf '  %s[dry-run]%s %s\n' "$D" "$N" "$*"; else "$@"; fi; }
is_termux() { [ -n "${TERMUX_VERSION:-}" ] || [ -d /data/data/com.termux/files/usr ]; }

# read from the keyboard even when this script is piped in through curl
ask_choice() { # ask_choice "question" default -> echoes the answer
  local a=""
  if [ -n "$yes" ] || [ ! -r /dev/tty ]; then echo "$2"; return; fi
  printf '  %s?%s %s %s[%s]%s ' "$A" "$N" "$1" "$D" "$2" "$N" >/dev/tty
  read -r a </dev/tty || a=""
  echo "${a:-$2}"
}

OK_LIST="" FAIL_LIST=""
note_ok()   { OK_LIST="$OK_LIST $1"; }
note_fail() { FAIL_LIST="$FAIL_LIST $1"; }

# ---------------------------------------------------------------------------
clear 2>/dev/null
printf '\n  %smyterm installer%s\n  %sone setup for termux, linux, macos and windows terminals%s\n' "$B" "$N" "$D" "$N"

# --- 1. where are we? ----------------------------------------------------------
if is_termux; then PM=pkg; DEVICE="android (termux)"
elif has brew; then PM=brew; DEVICE="macos/linux (homebrew)"
elif has apt-get; then PM=apt; DEVICE="debian/ubuntu"
elif has dnf; then PM=dnf; DEVICE="fedora"
elif has pacman; then PM=pacman; DEVICE="arch"
elif has zypper; then PM=zypper; DEVICE="opensuse"
elif has apk; then PM=apk; DEVICE="alpine"
else PM=none; DEVICE="unknown"
fi
grep -qi microsoft /proc/version 2>/dev/null && DEVICE="$DEVICE on wsl"
case "$(uname -s)" in MINGW*|MSYS*) DEVICE="windows (msys2)"; has pacman && PM=pacman ;; esac
say "device: ${B}$DEVICE${N}   packages: ${B}$PM${N}"
SUDO=""; [ "$(id -u)" != 0 ] && ! is_termux && has sudo && SUDO=sudo

# --- 2. questions ------------------------------------------------------------
if [ -z "$preset" ]; then
  step "how much do you want?"
  say "1) minimal      prompt, smart cd, fuzzy menus. small and fast."
  say "2) recommended  + nicer ls/cat, file search, fonts, dashboard info  ${D}(best for most people)${N}"
  say "3) full         + history sync (atuin), tmux, btop, lazygit, gh, web terminal"
  case "$(ask_choice "pick 1, 2 or 3" 2)" in 1|minimal) preset=minimal ;; 3|full) preset=full ;; *) preset=recommended ;; esac
fi
if [ -z "$shell_choice" ]; then
  step "which shell?"
  say "1) zsh   classic, most guides online use it  ${D}(default)${N}"
  say "2) fish  friendliest, works great out of the box"
  say "3) both"
  case "$(ask_choice "pick 1, 2 or 3" 1)" in 2|fish) shell_choice=fish ;; 3|both) shell_choice=both ;; *) shell_choice=zsh ;; esac
fi
if [ -z "$name" ]; then
  old_name=$(cat "$HOME/.termux_user" 2>/dev/null)    # from the old version
  name=$(ask_choice "your name for the dashboard" "${old_name:-${USER:-friend}}")
fi
say "preset: ${B}$preset${N}   shell: ${B}$shell_choice${N}   name: ${B}$name${N}"
[ -n "$dry" ] && say "${Y}dry run: nothing will be changed.${N}"

# start logging everything from here on
if [ -z "$dry" ]; then
  mkdir -p "$MYTERM_STATE/logs" "$BACKUP"
  exec > >(tee -a "$LOG") 2>&1
fi

# --- 3. packages ---------------------------------------------------------------
want_pkgs="git curl starship fzf zoxide"
case "$shell_choice" in zsh) want_pkgs="$want_pkgs zsh" ;; fish) want_pkgs="$want_pkgs fish" ;; both) want_pkgs="$want_pkgs zsh fish" ;; esac
[ "$preset" != minimal ] && want_pkgs="$want_pkgs eza bat ripgrep fd fastfetch unzip jq neovim python openssl"
[ "$preset" = full ] && want_pkgs="$want_pkgs atuin tmux btop lazygit gh ttyd"
is_termux && want_pkgs="$want_pkgs termux-api ncurses-utils iproute2"
[ "$preset" = full ] && is_termux && want_pkgs="$want_pkgs openssh"

pkg_of() { # different names on some distros
  case "$PM:$1" in
    apt:fd|dnf:fd) echo fd-find ;; apt:python|dnf:python) echo python3 ;;
    *) echo "$1" ;;
  esac
}
bin_of() { case "$1" in ripgrep) echo rg ;; neovim) echo nvim ;; python) echo python3 ;; ncurses-utils) echo tput ;; iproute2) echo ip ;; termux-api) echo termux-clipboard-get ;; openssh) echo sshd ;; *) echo "$1" ;; esac; }

install_one() {
  local p; p=$(pkg_of "$1")
  case "$PM" in
    pkg)    run pkg install -y "$p" ;;
    brew)   run brew install "$p" ;;
    apt)    run $SUDO apt-get install -y "$p" ;;
    dnf)    run $SUDO dnf install -y "$p" ;;
    pacman) run $SUDO pacman -S --needed --noconfirm "$p" ;;
    zypper) run $SUDO zypper --non-interactive install "$p" ;;
    apk)    run $SUDO apk add "$p" ;;
    *)      return 1 ;;
  esac
}

step "updating package lists"
case "$PM" in
  pkg) run pkg update -y ;; apt) run $SUDO apt-get update ;; pacman) run $SUDO pacman -Sy --noconfirm ;;
  dnf|zypper|apk|brew) : ;; none) bad "no package manager found. i'll set up configs, install tools yourself." ;;
esac >/dev/null 2>&1 && good "done"

step "installing tools ($preset)"
for t in $want_pkgs; do
  b=$(bin_of "$t")
  if has "$b" || { [ "$t" = bat ] && has batcat; } || { [ "$t" = fd ] && has fdfind; }; then
    printf '  %s=%s %s\n' "$D" "$N" "$t"; note_ok "$t"; continue
  fi
  if install_one "$t" >/dev/null 2>&1; then printf '  %s+%s %s\n' "$G" "$N" "$t"; note_ok "$t"
  else printf '  %sx%s %s %s(not in your repos, see below)%s\n' "$Y" "$N" "$t" "$D" "$N"; note_fail "$t"
  fi
done

# starship isn't packaged everywhere (older debian/ubuntu). use its official installer.
if ! has starship && [ -z "$dry" ]; then
  say "starship isn't in your package manager, using the official installer (starship.rs)..."
  mkdir -p "$HOME/.local/bin"
  if curl -fsSL https://starship.rs/install.sh | sh -s -- -y -b "$HOME/.local/bin" >/dev/null 2>&1; then
    good "starship"; FAIL_LIST=$(echo "$FAIL_LIST" | sed 's/ starship//')
  fi
fi
# debian names some tools differently. little links so `bat` and `fd` just work.
mkdir -p "$HOME/.local/bin"
has batcat && ! has bat && run ln -sf "$(command -v batcat)" "$HOME/.local/bin/bat"
has fdfind && ! has fd && run ln -sf "$(command -v fdfind)" "$HOME/.local/bin/fd"

# --- 4. get myterm ---------------------------------------------------------------
step "getting myterm"
if [ -n "$local_src" ]; then
  [ "$local_src" != "$MYTERM_HOME" ] && run ln -sfn "$local_src" "$MYTERM_HOME"
  good "using your local copy: $local_src"
elif [ -d "$MYTERM_HOME/.git" ]; then
  run git -C "$MYTERM_HOME" pull --ff-only -q && good "updated $MYTERM_HOME"
else
  [ -e "$MYTERM_HOME" ] && run mv "$MYTERM_HOME" "$BACKUP/myterm-old"
  run git clone --depth 1 -q "$REPO_URL" "$MYTERM_HOME" && good "downloaded to $MYTERM_HOME" \
    || { bad "couldn't download myterm. check your internet and try again."; exit 1; }
fi

# where to read our files from (your folder with --local, otherwise the download)
SRC="${local_src:-$MYTERM_HOME}"

# --- 5. back up, then put configs in place ---------------------------------------
step "backing up your current files"
# put_file <source or -> <destination>. backs up whatever is there first and
# writes a line to the manifest so uninstall knows how to put it back.
put_file() {
  local src="$1" dst="$2" rel
  rel="${dst#$HOME/}"
  if [ -e "$dst" ] || [ -L "$dst" ]; then
    run mkdir -p "$BACKUP/$(dirname "$rel")"
    run cp -a "$dst" "$BACKUP/$rel" && [ -z "$dry" ] && echo "restore|$rel" >>"$BACKUP/manifest"
  else
    [ -z "$dry" ] && echo "new|$rel" >>"$BACKUP/manifest"
  fi
  run mkdir -p "$(dirname "$dst")"
  if [ "$src" = - ]; then
    if [ -n "$dry" ]; then cat >/dev/null; printf '  %s[dry-run]%s write %s\n' "$D" "$N" "$dst"; else cat >"$dst"; fi
  else
    run cp "$src" "$dst"
  fi
}

# leftovers from the old version of this repo
if [ -f "$HOME/motd.sh" ] || [ -f "$HOME/.p10k.zsh" ] || [ -f "$HOME/ninja.sh" ]; then
  say "found the old version, moving its files into the backup"
  for f in motd.sh ninja.sh .p10k.zsh .termux_user; do
    [ -f "$HOME/$f" ] && run mv "$HOME/$f" "$BACKUP/$f" && [ -z "$dry" ] && echo "restore|$f" >>"$BACKUP/manifest"
  done
  if is_termux; then
    for b in termux-nf seticon setframe setpill kawai beam warp peek scrub host amv ftext snatch tssh setrepo gfix uninstall-myzsh termux-color; do
      [ -f "$PREFIX/bin/$b" ] && run rm -f "$PREFIX/bin/$b"
    done
  fi
fi

if [ "$shell_choice" != fish ]; then
  put_file - "$HOME/.zshrc" <<'EOF'
# ~/.zshrc - loads myterm. your own stuff goes in ~/.zshrc.local
source "${MYTERM_HOME:-$HOME/.myterm}/shells/zsh/zshrc"
EOF
  good "zsh config"
fi
if [ "$shell_choice" != zsh ]; then
  put_file - "${XDG_CONFIG_HOME:-$HOME/.config}/fish/conf.d/myterm.fish" <<'EOF'
# loads myterm. your own stuff goes in ~/.config/fish/config.fish as usual
set -q MYTERM_HOME; or set -gx MYTERM_HOME $HOME/.myterm
source $MYTERM_HOME/shells/fish/config.fish
EOF
  good "fish config"
fi

if [ "$preset" != minimal ]; then
  put_file "$SRC/config/fastfetch.jsonc" "${XDG_CONFIG_HOME:-$HOME/.config}/fastfetch/config.jsonc"
  { cat "$SRC/config/nanorc"
    for d in "${PREFIX:-}/share/nano" /usr/share/nano /opt/homebrew/share/nano /usr/local/share/nano; do
      [ -d "$d" ] && { echo "include \"$d/*.nanorc\""; break; }
    done; } | put_file - "$HOME/.nanorc"
  good "fastfetch + nano"
fi

if is_termux; then
  put_file "$SRC/config/termux/termux.properties" "$HOME/.termux/termux.properties"
  put_file "$SRC/themes/myterm.properties" "$HOME/.termux/colors.properties"
  [ -f "$HOME/.termux/font.ttf" ] && run mkdir -p "$BACKUP/.termux" && run cp "$HOME/.termux/font.ttf" "$BACKUP/.termux/font.ttf" && [ -z "$dry" ] && echo "restore|.termux/font.ttf" >>"$BACKUP/manifest"
  run touch "$HOME/.hushlogin"
  good "termux keys, colors"
  if [ "$preset" != minimal ] && [ -z "$dry" ]; then
    say "installing the Meslo nerd font (icons in the prompt)..."
    bash "$SRC/vendor/termux-nf" Meslo >/dev/null 2>&1 && good "font" || bad "font download failed, run 'setlook' later"
  fi
  run termux-reload-settings 2>/dev/null
fi

# --- 6. your settings ------------------------------------------------------------
step "saving your settings"
if [ -z "$dry" ]; then
  mkdir -p "$MYTERM_STATE"
  printf '%s\n' "$name" >"$MYTERM_STATE/name"
  MYTERM_HOME="$MYTERM_HOME" MYTERM_STATE="$MYTERM_STATE" bash -c '. "$MYTERM_HOME/core/lib.sh"; . "$MYTERM_HOME/core/prompt.sh"; prompt_build'
  echo "myterm" >"$MYTERM_STATE/theme"
  chmod +x "$MYTERM_HOME"/bin/* 2>/dev/null
fi
good "name, prompt, theme"

# --- 7. default shell --------------------------------------------------------------
target_shell=zsh; [ "$shell_choice" = fish ] && target_shell=fish
if [ -n "$chsh_ok" ] && has "$target_shell" && [ "$(basename "${SHELL:-}")" != "$target_shell" ]; then
  step "default shell"
  if is_termux; then run chsh -s "$target_shell" && good "$target_shell is now your default shell"
  else
    sp=$(command -v "$target_shell")
    if ! grep -qx "$sp" /etc/shells 2>/dev/null; then
      bad "$sp isn't in /etc/shells. add it with:  echo $sp | sudo tee -a /etc/shells"
    elif [ -n "$yes" ] || [ "$(ask_choice "make $target_shell your default shell? (y/n)" y)" = y ]; then
      run chsh -s "$sp" && good "$target_shell is now your default shell" || bad "chsh failed. run: chsh -s $sp"
    fi
  fi
fi

# --- 8. summary --------------------------------------------------------------------
step "all done"
[ -n "$OK_LIST" ] && say "${G}ready:${N}$OK_LIST"
if [ -n "$FAIL_LIST" ]; then
  say "${Y}couldn't install:${N}$FAIL_LIST"
  say "${D}everything still works without them. you can try later with 'ninja' or your package manager.${N}"
fi
[ -z "$dry" ] && say "backup of your old files: $BACKUP"
[ -z "$dry" ] && say "install log: $LOG"
printf '\n  %snext:%s open a new terminal (or run: exec %s)\n' "$B" "$N" "$target_shell"
printf '  then type %smyterm%s for the menu, or press %salt+m%s.\n\n' "$B" "$N" "$B" "$N"
is_termux && [ ! -d "$HOME/storage" ] && [ -z "$dry" ] && say "tip: run 'termux-setup-storage' to let termux see your phone's files."
exit 0
