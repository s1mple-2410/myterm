# shells/fish/config.fish - myterm for fish
#
# ~/.config/fish/conf.d/myterm.fish loads this file. don't edit it here,
# `myterm update` overwrites it. your own stuff goes in
# ~/.config/fish/config.fish like normal, that loads after us.
#
# fish already has autosuggestions and syntax colors built in, so no plugins needed.

status is-interactive; or exit

set -gx MYTERM_HOME (set -q MYTERM_HOME; and echo $MYTERM_HOME; or echo $HOME/.myterm)
set -q XDG_CONFIG_HOME; and set -gx MYTERM_STATE $XDG_CONFIG_HOME/myterm; or set -gx MYTERM_STATE $HOME/.config/myterm
set -gx MYTERM_SHELL "fish $FISH_VERSION"

fish_add_path -g $MYTERM_HOME/bin $HOME/.local/bin $HOME/bin $HOME/.cargo/bin $HOME/go/bin

if not set -q EDITOR
    for e in nvim micro nano vi
        if command -q $e
            set -gx EDITOR $e
            break
        end
    end
end
set -gx VISUAL $EDITOR

# no "welcome to fish" message, we have our own
set -g fish_greeting

# colors from `theme` (desktop terminals; termux handles its own)
if test -r $MYTERM_STATE/colors.osc; and not set -q TMUX
    cat $MYTERM_STATE/colors.osc
end

# welcome dashboard
set -q MYTERM_NO_DASH; or $MYTERM_HOME/bin/welcome --startup

# grey suggestions + theme-following colors
set -g fish_color_autosuggestion brblack
set -g fish_color_command blue
set -g fish_color_param normal
set -g fish_color_error red
set -g fish_color_quote green

# esc twice: put "sudo " in front of what you typed
bind \e\e 'fish_commandline_prepend sudo'

# alt+m opens the myterm menu
bind \em 'myterm menu </dev/tty; commandline -f repaint'

# tools like zoxide and starship print their setup code every time you ask. that's a new program
# on every tab (slow on phones). we keep the code in a file, and make it again only when the tool updates.
function _myterm_cached --argument-names name
    set -l f $MYTERM_STATE/cache/$name.fish
    set -l bin (command -s $argv[2])
    if not test -s $f; or command test "$bin" -nt $f
        mkdir -p (dirname $f)
        $argv[2..-1] >$f 2>/dev/null; and test -s $f; or begin; rm -f $f; return 1; end
    end
    source $f
end

# smart tools, only if installed
if command -q zoxide
    _myterm_cached zoxide-cd zoxide init fish --cmd cd; or _myterm_cached zoxide zoxide init fish
end
command -q atuin; and _myterm_cached atuin atuin init fish --disable-up-arrow
if command -q fzf
    if _myterm_cached fzf fzf --fish
        :
    else if test -r /usr/share/doc/fzf/examples/key-bindings.fish
        # older fzf (debian 12, raspberry pi os)
        source /usr/share/doc/fzf/examples/key-bindings.fish; and fzf_key_bindings
    end
    set -gx FZF_DEFAULT_OPTS "--layout=reverse --border=rounded --info=inline --color=fg:7,hl:4,fg+:15,bg+:8,hl+:4,prompt:4,pointer:4,marker:2,border:8"
end

source $MYTERM_HOME/shells/fish/aliases.fish

# your own shortcuts and commands (shortcut add / shortcut new)
fish_add_path -gP $MYTERM_STATE/bin
function _myterm_shortcuts
    test -r $MYTERM_STATE/shortcuts; or return 0
    for line in (string match -rv '^\s*(#|$)' < $MYTERM_STATE/shortcuts)
        set -l kv (string split -m1 '=' -- $line)
        set -l n (string trim -- $kv[1]); set -l c (string trim -- $kv[2])
        test -n "$n" -a -n "$c"; and alias $n $c
    end
end
_myterm_shortcuts
function shortcut
    command shortcut $argv; set -l r $status
    _myterm_shortcuts
    contains -- "$argv[1]" rm remove del; and functions -e $argv[2] 2>/dev/null
    return $r
end

# first start: check once that the icons show up (like powerlevel10k's wizard)
if not test -f $MYTERM_STATE/icons; and isatty stdin; and test "$TERM" != linux
    $MYTERM_HOME/bin/myterm icons check
end

# prompt
if test -f $MYTERM_STATE/starship.user.toml
    set -gx STARSHIP_CONFIG $MYTERM_STATE/starship.user.toml
else
    set -gx STARSHIP_CONFIG $MYTERM_STATE/starship.toml
    # the linux text console (no desktop) can't draw icons
    set -l ic (cat $MYTERM_STATE/icons 2>/dev/null)
    if test "$ic" = off; or begin; test "$TERM" = linux; and test "$ic" != on; end
        set -gx STARSHIP_CONFIG $MYTERM_HOME/config/starship-plain.toml
    end
end
command -q starship; and begin; _myterm_cached starship starship init fish --print-full-init; or starship init fish | source; end
