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

# smart tools, only if installed
if command -q zoxide
    zoxide init fish --cmd cd 2>/dev/null | source; or zoxide init fish | source
end
command -q atuin; and atuin init fish --disable-up-arrow | source
if command -q fzf
    if fzf --fish >/dev/null 2>&1
        fzf --fish | source
    else if test -r /usr/share/doc/fzf/examples/key-bindings.fish
        # older fzf (debian 12, raspberry pi os)
        source /usr/share/doc/fzf/examples/key-bindings.fish; and fzf_key_bindings
    end
    set -gx FZF_DEFAULT_OPTS "--layout=reverse --border=rounded --info=inline --color=fg:7,hl:4,fg+:15,bg+:8,hl+:4,prompt:4,pointer:4,marker:2,border:8"
end

source $MYTERM_HOME/shells/fish/aliases.fish

# prompt
if test -f $MYTERM_STATE/starship.user.toml
    set -gx STARSHIP_CONFIG $MYTERM_STATE/starship.user.toml
else
    set -gx STARSHIP_CONFIG $MYTERM_STATE/starship.toml
end
command -q starship; and starship init fish | source
