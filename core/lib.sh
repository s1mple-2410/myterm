# core/lib.sh - shared helpers for every myterm command.
#
# every script in bin/ does `. "$MYTERM_HOME/core/lib.sh"` first.
# keep this file small and boring. no fancy stuff, works on bash 3.2+
# (that's the old bash macOS ships with), termux, linux, wsl and msys2.

# where the repo lives. bin scripts set this before sourcing us,
# but we fall back to our own location just in case.
if [ -z "${MYTERM_HOME:-}" ]; then
  MYTERM_HOME="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
fi
export MYTERM_HOME

# where we keep your personal stuff (name, chosen art, colors, prompt style).
# this never lives inside the repo, so `myterm update` can't wipe it.
MYTERM_STATE="${XDG_CONFIG_HOME:-$HOME/.config}/myterm"
mkdir -p "$MYTERM_STATE" 2>/dev/null

# ---------------------------------------------------------------------------
# colors
# we only use the 16 basic terminal colors on purpose. that way when you
# run `setstyle`, every command and the prompt follow your new theme.
# set NO_COLOR=1 if you want plain text.
# ---------------------------------------------------------------------------
if [ -t 1 ] && [ -z "${NO_COLOR:-}" ]; then
  c_0=$'\e[0m'   c_b=$'\e[1m'    c_dim=$'\e[90m'  c_txt=$'\e[37m'
  c_acc=$'\e[34m' c_ok=$'\e[32m' c_warn=$'\e[33m' c_err=$'\e[31m'
else
  c_0='' c_b='' c_dim='' c_txt='' c_acc='' c_ok='' c_warn='' c_err=''
fi

say()  { printf '%s\n' "${c_acc}::${c_0} $*"; }
ok()   { printf '%s\n' "${c_ok}ok${c_0} $*"; }
warn() { printf '%s\n' "${c_warn}!!${c_0} $*" >&2; }
die()  { printf '%s\n' "${c_err}xx${c_0} $*" >&2; exit 1; }

# ask "question" [default y|n]  -> returns 0 for yes
ask() {
  local q="$1" def="${2:-n}" reply hint="[y/N]"
  [ "$def" = y ] && hint="[Y/n]"
  [ -n "${MYTERM_YES:-}" ] && return 0
  printf '%s ' "${c_acc}??${c_0} $q $hint"
  read -r reply </dev/tty || reply=""
  [ -z "$reply" ] && reply="$def"
  case "$reply" in y|Y|yes|YES) return 0 ;; *) return 1 ;; esac
}

# ---------------------------------------------------------------------------
# where are we running?
# ---------------------------------------------------------------------------
has()        { command -v "$1" >/dev/null 2>&1; }
is_termux()  { [ -n "${TERMUX_VERSION:-}" ] || [ -d /data/data/com.termux/files/usr ]; }
is_android() { is_termux || [ -f /system/build.prop ]; }
is_mac()     { [ "$(uname -s)" = Darwin ]; }
is_wsl()     { grep -qi microsoft /proc/version 2>/dev/null; }
is_msys()    { case "$(uname -s)" in MINGW*|MSYS*|CYGWIN*) return 0 ;; esac; return 1; }

# stop early with a friendly message when a command only makes sense on a phone
android_only() {
  is_android || die "'$1' only works on Android (inside Termux). nothing to do on this device."
}

# ---------------------------------------------------------------------------
# screen size. everything that draws boxes or menus asks this first,
# so it fits a phone held upright, a tablet, or a big desktop window.
# ---------------------------------------------------------------------------
cols() {
  local c
  c=$(tput cols 2>/dev/null) || c=""
  [ -z "$c" ] || [ "$c" -lt 10 ] 2>/dev/null && c="${COLUMNS:-80}"
  printf '%s' "$c"
}
rows() {
  local r
  r=$(tput lines 2>/dev/null) || r=""
  [ -z "$r" ] || [ "$r" -lt 5 ] 2>/dev/null && r="${LINES:-24}"
  printf '%s' "$r"
}

# preview pane goes on the right on wide screens, below on narrow ones
preview_pos() {
  if [ "$(cols)" -ge 100 ]; then echo "right:55%:wrap"; else echo "down:50%:wrap"; fi
}

# one fzf look for every menu, so they all feel the same
pick() {
  has fzf || die "this needs fzf. install it with: $(install_hint fzf)"
  fzf --height=80% --layout=reverse --border=rounded --info=inline \
      --color=fg:7,bg:-1,hl:4,fg+:15,bg+:8,hl+:4,prompt:4,pointer:4,marker:2,border:8,header:8,info:8 \
      "$@"
}

# a full-width line, sized to the screen
rule() { local w; w=$(cols); [ "$w" -gt 80 ] && w=80; printf '%s%*s%s\n' "$c_dim" "$w" '' "$c_0" | tr ' ' '─'; }

# display width of the longest line in a file (handles emoji/wide chars when GNU wc is around)
text_width() {
  local w
  # wc -L knows about wide chars, but gives 0 when the locale isn't utf-8
  w=$(wc -L <"$1" 2>/dev/null | tr -d ' ')
  [ -n "$w" ] && [ "$w" -gt 0 ] 2>/dev/null && { echo "$w"; return; }
  # fallback: count utf-8 characters by skipping continuation bytes
  LC_ALL=C awk '{ sub(/\r$/, ""); gsub(/[\200-\277]/, ""); if (length($0) > m) m = length($0) } END { print m+0 }' "$1"
}

# ---------------------------------------------------------------------------
# packages. we figure out the right installer for this device.
# ---------------------------------------------------------------------------
pkg_manager() {
  if is_termux; then echo pkg
  elif has brew; then echo brew
  elif has apt-get; then echo apt
  elif has dnf; then echo dnf
  elif has pacman; then echo pacman
  elif has zypper; then echo zypper
  elif has apk; then echo apk
  else echo none
  fi
}

# a few tools have different package names on debian/fedora
pkg_name() {
  local pm; pm=$(pkg_manager)
  case "$pm:$1" in
    apt:fd|dnf:fd)   echo fd-find ;;
    apt:python|dnf:python) echo python3 ;;
    apt:python-pip)  echo python3-pip ;;
    *) echo "$1" ;;
  esac
}

install_hint() {
  local n; n=$(pkg_name "$1")
  case "$(pkg_manager)" in
    pkg)    echo "pkg install $n" ;;
    brew)   echo "brew install $n" ;;
    apt)    echo "sudo apt install $n" ;;
    dnf)    echo "sudo dnf install $n" ;;
    pacman) echo "sudo pacman -S $n" ;;
    zypper) echo "sudo zypper install $n" ;;
    apk)    echo "sudo apk add $n" ;;
    *)      echo "your package manager ($n)" ;;
  esac
}

# pkg_install name...  -> installs each one, keeps going if one fails.
# returns 1 if anything failed, and prints what.
pkg_install() {
  local pm failed="" n sudo=""
  pm=$(pkg_manager)
  [ "$(id -u 2>/dev/null)" != 0 ] && has sudo && sudo=sudo
  for n in "$@"; do
    n=$(pkg_name "$n")
    case "$pm" in
      pkg)    pkg install -y "$n" ;;
      brew)   brew install "$n" ;;
      apt)    $sudo apt-get install -y "$n" ;;
      dnf)    $sudo dnf install -y "$n" ;;
      pacman) $sudo pacman -S --needed --noconfirm "$n" ;;
      zypper) $sudo zypper --non-interactive install "$n" ;;
      apk)    $sudo apk add "$n" ;;
      *)      false ;;
    esac >/dev/null 2>&1 || failed="$failed $n"
  done
  [ -z "$failed" ] && return 0
  warn "couldn't install:$failed"
  return 1
}

# install a python tool. pipx first (works on new debian/ubuntu), then pip.
pip_install() {
  if has pipx; then pipx install "$1"
  elif is_termux; then pip install "$1"
  else python3 -m pip install --user "$1"
  fi
}

# make sure a tool exists, offer to install it if not
want() {
  has "$1" && return 0
  ask "'$1' isn't installed. install it now?" y && pkg_install "${2:-$1}" && has "$1" && return 0
  die "can't continue without '$1'. install it with: $(install_hint "${2:-$1}")"
}

# ---------------------------------------------------------------------------
# little cross-device helpers
# ---------------------------------------------------------------------------

# copy stdin to the clipboard, on whatever device this is
clip_set() {
  if   is_termux && has termux-clipboard-set; then termux-clipboard-set
  elif has pbcopy;   then pbcopy
  elif has wl-copy;  then wl-copy
  elif has xclip;    then xclip -selection clipboard
  elif has xsel;     then xsel --clipboard --input
  elif has clip.exe; then clip.exe
  elif [ -e /dev/clipboard ]; then cat >/dev/clipboard
  else die "no clipboard tool found. on android install termux-api, on linux install wl-clipboard or xclip."
  fi
}

# print the clipboard
clip_get() {
  if   is_termux && has termux-clipboard-get; then termux-clipboard-get
  elif has pbpaste;  then pbpaste
  elif has wl-paste; then wl-paste --no-newline
  elif has xclip;    then xclip -selection clipboard -o
  elif has xsel;     then xsel --clipboard --output
  elif has powershell.exe; then powershell.exe -NoProfile -Command Get-Clipboard | tr -d '\r'
  elif [ -e /dev/clipboard ]; then cat /dev/clipboard
  else die "no clipboard tool found. on android install termux-api, on linux install wl-clipboard or xclip."
  fi
}

# your ip on the local wifi/lan
local_ip() {
  local ip=""
  if is_mac; then
    ip=$(ipconfig getifaddr en0 2>/dev/null || ipconfig getifaddr en1 2>/dev/null)
  fi
  [ -z "$ip" ] && has ip && ip=$(ip -4 route get 1.1.1.1 2>/dev/null | awk '{for(i=1;i<=NF;i++) if($i=="src"){print $(i+1); exit}}')
  [ -z "$ip" ] && has ifconfig && ip=$(ifconfig 2>/dev/null | awk '/inet / && $2 != "127.0.0.1" {sub("addr:","",$2); print $2; exit}')
  [ -z "$ip" ] && has hostname && ip=$(hostname -I 2>/dev/null | awk '{print $1}')
  printf '%s' "${ip:-unknown}"
}

# show `--help` text for a script: prints the comment block at the top of the file
# (lines starting with "#?"), so the help always matches the code.
usage() {
  sed -n 's/^#? \{0,1\}//p' "$0"
  exit "${1:-0}"
}
case "${1:-}" in -h|--help) [ "${MYTERM_NO_HELP:-}" ] || usage 0 ;; esac
