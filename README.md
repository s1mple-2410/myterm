# myterm

<p align="center">
  <img src="docs/images/preview.jpg" alt="myterm preview" width="600">
</p>

I got tired of setting up my terminal from zero every time I reset Termux,
got a new laptop, or jumped on a Windows machine. Fonts, colors, prompt,
plugins, all my little scripts... every single time.

So I made one setup that works **everywhere I use a terminal**:
my Android phone, my tablet, my Linux box, my Mac, and Windows
(PowerShell *and* the old CMD). Same look, same commands, one install line.

If you're new to terminals: you don't need to remember anything.
Type `myterm` and pick from a menu.
If you're a pro: every menu item is a normal command with flags, nothing is hidden.

---

## What you get

- **A clean prompt** that looks the same in zsh, fish, PowerShell and CMD ([Starship](https://starship.rs))
- **A menu for everything** - type `myterm` or press `alt+m`
- **360+ color themes** with a preview before you pick (`setstyle`)
- **A welcome dashboard** with your device info and ASCII art. It fits itself to your screen,
  so it looks right on a phone held upright and on a big monitor
- **Smart `cd`** that remembers folders (`cd proj` jumps to `~/code/my-project`)
- **Suggestions as you type** (grey text, press → to accept) and colored commands
- **Fuzzy menus** everywhere: type a few letters, arrow keys, enter
- **40+ handy commands**: file search with preview, extract any archive, quick notes, share a folder on wifi, ip info...
- **Android extras**: open settings screens, pull APKs, move files between Termux and your phone
- **A tool installer** (`ninja`) to grab git, python, ffmpeg, lazygit and friends in one go. It also covers
  LazyVim (neovim as a full IDE) and desktop extras: tiling window managers and a status bar on Windows/macOS,
  and links to the best Linux desktop setups
- **Safe install**: your old files get backed up, and uninstall puts them back

---

## Works on

| device | terminal app | shells |
| :-- | :-- | :-- |
| Android phone / tablet | Termux | zsh, fish |
| Linux (Ubuntu, Debian, Fedora, Arch, openSUSE, Alpine) | any | zsh, fish |
| macOS | Terminal, iTerm2, any | zsh, fish |
| Windows | Windows Terminal (best), or the classic console | PowerShell 7, Windows PowerShell 5.1, CMD |
| Windows + WSL | Windows Terminal | zsh, fish (use the Linux install inside WSL) |

---

## Install

### Android (Termux) · Linux · macOS · WSL

```bash
curl -fsSL https://raw.githubusercontent.com/Reinhart-py/myterm/main/install.sh | bash
```

It asks you 3 things: how much to install, which shell, and your name. Just press enter
for the defaults if you're not sure.

> **Android:** get Termux and the **Termux:API** app from F-Droid or GitHub (not the Play Store,
> that version is old). Some commands use Termux:API for the clipboard, notifications and so on.

### Windows

Open **PowerShell** (Windows Terminal is best) and paste:

```powershell
irm https://raw.githubusercontent.com/Reinhart-py/myterm/main/install.ps1 | iex
```

This sets up PowerShell 7, Windows PowerShell **and** CMD in one go. It also adds the colors
and font to Windows Terminal without touching your own settings.

### What the installer does for you (the boring stuff)

You don't have to do any of this by hand:

- installs the tools with your device's package manager (pkg, apt, dnf, pacman, zypper, apk, brew, winget, scoop)
- if a tool isn't packaged on your system (like `starship` on older Ubuntu), it uses the official installer instead
- fixes Debian's odd names (`batcat` → `bat`, `fdfind` → `fd`)
- downloads a **Nerd Font**, so icons show up as icons and not little boxes
- Windows: lets PowerShell run your profile (it asks first), updates PSReadLine so you get suggestions,
  sets up **Clink** so CMD gets the same prompt and aliases, and adds the font and colors to Windows Terminal
- Termux: sets up the extra keyboard row, colors and font
- backs up every file it replaces, and writes a log so you can see what happened
- if one tool fails to install, it keeps going and tells you at the end

### Installer options (for pros)

```bash
bash install.sh --yes --preset full --shell both --name Alex
bash install.sh --dry-run          # show what it would do, change nothing
```

| option | what it does |
| :-- | :-- |
| `--preset minimal` | just the prompt, smart cd and menus. small and fast |
| `--preset recommended` | the default. adds nicer `ls`/`cat`, file search, fonts |
| `--preset full` | adds atuin (history), tmux, btop, lazygit, gh, web terminal |
| `--shell zsh\|fish\|both` | which shell to set up |
| `--yes` | no questions, use the defaults |
| `--dry-run` | show everything it would do, change nothing |
| `--no-chsh` | don't change your default shell |

On Windows it's the same idea: `-Preset full -Yes -DryRun -NoCmd -Name Alex`.

---

## Your first 5 minutes

1. Open a new terminal. You'll see the dashboard.
2. Type `myterm` (or press `alt+m`). That's the menu. Everything is in there.
3. Try `setstyle` and scroll through the themes. Enter picks one.
4. Try `kawai` to change the ASCII art, and `setname` to change the name.
5. `cd` into a few folders. Later, type `cd` plus part of a name and it jumps there.

Don't like the dashboard on every new tab? `dash off`.

---

## Commands

Every command has `--help`. Here are the main ones. The full list with examples is in
**[docs/COMMANDS.md](docs/COMMANDS.md)**.

| command | what it does |
| :-- | :-- |
| `myterm` | the menu. also `myterm help`, `myterm update`, `myterm doctor`, `myterm keys` |
| `setstyle` | color themes (360+) with a preview |
| `setlook` | change the font |
| `setprompt` | change the prompt look (or `seticon`, `setframe`, `setpill` directly) |
| `kawai` | pick the dashboard ASCII art. `kawai -a name` adds your own |
| `dash` | show the dashboard. `dash off` / `dash on` |
| `peek` | browse files with a preview |
| `ftext <text>` | search text inside files, with a preview, and open the match |
| `findbig` | find files over 100MB (or `findbig 1G`) |
| `extract <file>` | unpack zip, tar.gz, 7z, rar... |
| `backup <file>` | quick copy with the date in the name |
| `note` | quick notes. `note buy milk`, then `note` to read them |
| `copyclip <file>` | copy a file's text into the clipboard |
| `host` | share this folder on your wifi (or run the project in it) |
| `beam` | open this terminal in a browser on another device |
| `reveal` | your local and public IP |
| `ninja` | pick tools from a list and install them |
| `up` | update all system packages |
| `scrub` | clear caches |
| `amv` | open Android settings screens *(Android)* |
| `snatch` | copy an installed app's APK *(Android)* |
| `warp in` / `warp out` | move files between Termux and phone storage *(Android)* |

### Shortcuts

| type | to |
| :-- | :-- |
| `mkcd foo` | make a folder and go in |
| `..` `...` `....` | go up 1, 2, 3 folders |
| `ls` `la` `lt` | list, long list, tree (with icons) |
| `g` `ga` `gc` `gp` `gl` `gs` `gd` | git, add all, commit -m, push, pull, status, diff |
| `gundo` | undo the last commit but keep your changes |
| `x` / `bk` | extract / backup |
| `cheat tar` | quick examples for any command |
| `please` | run your last command again with sudo |
| `t` | tmux: join the "main" session or start it |
| `q` / `c` | exit / clear |
| `off` | uninstall |

### Keys

| keys | does |
| :-- | :-- |
| `alt+m` | open the myterm menu |
| `ctrl+r` | search everything you typed before |
| `ctrl+t` | pick a file, paste its path *(zsh/fish)* |
| `alt+c` | pick a folder, go there *(zsh/fish)* |
| `→` | accept the grey suggestion |
| `tab` | complete, with a menu |
| `esc esc` | put `sudo` in front of the line *(zsh/fish)* |
| `ctrl+←/→` | jump one word |

In every menu: **type** to search, **↑↓** to move, **tab** to mark several, **enter** to pick, **esc** to cancel.

---

## Make it yours

Your own stuff goes in a separate file, so updates never overwrite it:

| shell | your file |
| :-- | :-- |
| zsh | `~/.zshrc.local` |
| fish | `~/.config/fish/config.fish` |
| PowerShell | your `$PROFILE`, below the myterm block |

Everything else you choose (name, theme, art, prompt style, notes) lives in `~/.config/myterm/`.
Some other things you can do:

- **Your own theme:** copy any file from `themes/` into `~/.config/myterm/themes/`, change the colors, then `setstyle <name>`
- **Your own art:** `kawai -a mycat`, paste, then press ctrl+d
- **Full prompt control:** put your own Starship config at `~/.config/myterm/starship.user.toml`
- **Turn things off:** `dash off`, `export MYTERM_NO_AUTOLS=1` (stops the auto file list after `cd`), `NO_COLOR=1`

## Update and uninstall

```bash
myterm update      # get the latest version
myterm doctor      # see what's installed and what's missing
myterm uninstall   # remove everything, put your old files back (or just type: off)
```

---

## How the repo is laid out

```
install.sh / install.ps1       the installers (unix / windows)
uninstall.sh / uninstall.ps1   put everything back
bin/                           every command (bash). one file each, with --help at the top
core/lib.sh                    shared helpers: colors, screen size, menus, installing, clipboard
core/prompt.sh                 builds the prompt from your choices
shells/zsh/                    zsh config + aliases
shells/fish/                   fish config + aliases
shells/pwsh/                   powershell: every command, the menu and the dashboard
shells/cmd/                    cmd: clink script, aliases, small shims that call powershell
config/                        starship template, fastfetch, nano, termux keys
themes/                        360+ color themes (simple key=value files)
assets/ascii/                  dashboard art
vendor/termux-nf               termux font switcher (credit below)
docs/                          command guide, images
```

How it fits together: your `.zshrc` (or fish/PowerShell profile) is just one line that loads
the file in `shells/`. Commands live in `bin/`, which gets added to your PATH. Colors only use
the 16 basic terminal colors, so `setstyle` recolors *everything*: prompt, menus, dashboard.

---

## Help, something's off

| problem | fix |
| :-- | :-- |
| icons show as boxes or `?` | your terminal isn't using a Nerd Font. run `setlook`, then pick the font in your terminal's settings |
| colors didn't change (desktop) | some terminals ignore color codes inside tmux. try outside tmux, or set the theme in the terminal app |
| Windows: "running scripts is disabled" | run `Set-ExecutionPolicy RemoteSigned -Scope CurrentUser`, then open a new tab |
| clipboard commands fail on Android | install the Termux:API **app** and `pkg install termux-api` |
| a tool is missing | `myterm doctor` shows what's missing and how to install it |
| something weird after an update | `myterm update` again, then open a new tab. still weird? check the log in `~/.config/myterm/logs/` |

## Coming from the old version?

The installer notices the old setup and moves its files into the backup for you. What changed:

- Powerlevel10k → **Starship**. p10k only works in zsh; Starship works in every shell here
- `motd.sh` → `dash` (resizes to your screen now)
- `setstyle` now works on desktop and Windows too, not just Termux
- `ninja` uses a search-as-you-type list instead of a fixed-size box, so it fits on phones
- `beam` makes a random password each time and is view-only unless you add `--write`
- fixed: `ftext` (was replaced by a weaker version), `freplace` (broken in zsh), the startup warning,
  the dashboard breaking on narrow screens, the hardcoded name, and the Linux install

---

## Credits

This project is **GPL-3.0** (see [LICENSE](LICENSE)). In short: use it, change it, share it, just keep it open
source and keep the credits. Some parts come from other people, so credit where it's due:

- **Font switcher** (`vendor/termux-nf`) is a modified version of a tool from
  [termux-desktop](https://github.com/sabamdarif/termux-desktop) by **sabamdarif** (GPL-3.0)
- **Color themes** in `themes/` came from sabamdarif's termux-color, which is based on [Gogh](https://github.com/Gogh-Co/Gogh)
- **Prompt:** [Starship](https://starship.rs) · **plugins:** [zinit](https://github.com/zdharma-continuum/zinit),
  [zsh-autosuggestions](https://github.com/zsh-users/zsh-autosuggestions),
  [fast-syntax-highlighting](https://github.com/zdharma-continuum/fast-syntax-highlighting) ·
  **tools:** [fzf](https://github.com/junegunn/fzf), [zoxide](https://github.com/ajeetdsouza/zoxide),
  [eza](https://github.com/eza-community/eza), [bat](https://github.com/sharkdp/bat), [Clink](https://github.com/chrisant996/clink)
- **Ideas** (no code copied) from desktop setups I like: the one-menu-for-everything idea from
  [Omarchy](https://github.com/basecamp/omarchy), the guided multi-distro installer from
  [JaKooLit](https://github.com/JaKooLit/Hyprland-Dots) and [ML4W](https://github.com/mylinuxforwork/dotfiles),
  and the install flags and logs from [HyDE](https://github.com/HyDE-Project/HyDE)
- **Also from Chris Titus:** the weekly update hint came from his
  [powershell-profile](https://github.com/ChrisTitusTech/powershell-profile), and `ninja` can launch his
  [linutil](https://github.com/ChrisTitusTech/linutil) / [winutil](https://github.com/ChrisTitusTech/winutil) toolboxes
- **In `ninja`, as optional installs:** [LazyVim](https://github.com/LazyVim/LazyVim), [GlazeWM](https://github.com/glzr-io/glazewm),
  [komorebi](https://github.com/LGUG2Z/komorebi), [YASB](https://github.com/amnweb/yasb), [AeroSpace](https://github.com/nikitabobko/AeroSpace).
  Full desktop setups (Omarchy, HyDE, ML4W, end-4, JaKooLit, Caelestia, Noctalia, gh0stzk) are listed with links,
  because they replace your whole desktop and you should read their own guide first

Respect to the open-source community.
