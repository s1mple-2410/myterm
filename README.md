# myterm

<p align="center">
  <img src="docs/images/preview.jpg" alt="myterm preview" width="600">
</p>

I got tired of setting up my terminal from zero every time I reset Termux,
got a new laptop, or jumped on a Windows machine. Fonts, colors, prompt,
plugins, all my little scripts... every single time.

So I made one setup that works **everywhere I use a terminal**:
my Android phone, my tablet, my Raspberry Pi, my Linux box, my Mac, and Windows
(PowerShell *and* the old CMD). Same look, same commands, one install line.

If you're new to terminals: you don't need to remember anything.
Type `myterm` and pick from a menu, and type `learn` when something confuses you.
If you're a pro: every menu item is a normal command with flags, nothing is hidden.

---

## What you get

- **A clean prompt** that looks the same in zsh, fish, PowerShell and CMD ([Starship](https://starship.rs))
- **A menu for everything** - type `myterm` or press `alt+m`
- **Commands with plain names** - `theme`, `font`, `files`, `search`, `share`, `myip`, `cleanup`...
- **120+ optional tools** you install only when you want them (`tools`): git, node, python, docker,
  caddy, cloudflared, supabase, mongodb, firebase, AI coding tools, Raspberry Pi extras and lots more
- **Easy guides** (`learn`) for the stuff nobody explains: npm, git, docker, ssh, putting a site online...
- **Your own shortcuts in one line**: `shortcut add gs git status`. `shortcut` lists every shortcut, with search
- **`langs`** shows which languages a folder is written in (Shell 60% · PowerShell 35%...), like github
- **`run`** shows what you can do in any project folder (npm scripts, python, make...) and runs it
- **Your level**: beginner, pro or advanced. Beginners get little explanations, pros and advanced users get speed
- **360+ color themes** with a preview before you pick (`theme`)
- **A welcome dashboard** with your device info and ASCII art. It fits itself to your screen,
  so it looks right on a phone held upright and on a big monitor
- **Smart `cd`** that remembers folders (`cd proj` jumps to `~/code/my-project`)
- **Suggestions as you type** (grey text, press → to accept) and colored commands
- **Fuzzy menus** everywhere: type a few letters, arrow keys, enter
- **Android extras**: open settings screens, pull APKs, move files between Termux and your phone
- **Fast on phones**: zsh plugins load after the prompt shows, and tool setup is saved once instead of redone on every tab
- **Update alerts**: checks once a day in the background. the dashboard and menu tell you when a new version is out
- **Backups made easy**: `backup`, pick folders, add a tag like `before-redesign`. node_modules and caches are skipped so backups stay small
- **Safe install**: your old files get backed up, and uninstall puts them back

---

## Works on

| device | terminal app | shells |
| :-- | :-- | :-- |
| Android phone / tablet | Termux | zsh, fish |
| Raspberry Pi (Pi OS 64 and 32-bit, Ubuntu, DietPi) | any, or over ssh | zsh, fish |
| Linux (Ubuntu, Debian, Fedora, Arch, openSUSE, Alpine) | any | zsh, fish |
| macOS | Terminal, iTerm2, any | zsh, fish |
| Windows | Windows Terminal (best), or the classic console | PowerShell 7, Windows PowerShell 5.1, CMD |
| Windows + WSL | Windows Terminal | zsh, fish (use the Linux install inside WSL) |

---

## Install

### Android (Termux) · Raspberry Pi · Linux · macOS · WSL

```bash
curl -fsSL https://raw.githubusercontent.com/Reinhart-py/myterm/main/install.sh | bash
```

It asks you 4 things: how much to install, which shell, your name, and your level.
Just press enter for the defaults if you're not sure.

> **Android:** get Termux and the **Termux:API** app from F-Droid or GitHub (not the Play Store,
> that version is old). Some commands use Termux:API for the clipboard, notifications and so on.

> **Raspberry Pi:** works on every model, 64-bit and 32-bit. On a Pi with less than 1GB of memory
> (Zero, 3A+) the installer picks the light preset by default so everything stays fast.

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
- when your system's copy of a tool is missing or too old (Debian 12, Raspberry Pi OS, older Ubuntu),
  it gets the current one from the tool's official release into `~/.local/bin`, for your exact chip
- fixes Debian's odd names (`batcat` → `bat`, `fdfind` → `fd`)
- downloads a **Nerd Font**, so icons show up as icons and not little boxes
- Windows: lets PowerShell run your profile (it asks first), updates PSReadLine so you get suggestions,
  sets up **Clink** so CMD gets the same prompt and aliases, and adds the font and colors to Windows Terminal
- Termux: sets up the extra keyboard row, colors and font
- backs up every file it replaces, and writes a log so you can see what happened
- if one tool fails to install, it keeps going and tells you at the end

### Installer options (for pros)

```bash
bash install.sh --yes --preset full --shell both --name Alex --level pro
bash install.sh --dry-run          # show what it would do, change nothing
```

| option | what it does |
| :-- | :-- |
| `--preset minimal` | just the prompt, smart cd and menus. small and fast |
| `--preset recommended` | the default. adds nicer `ls`/`cat`, file search, fonts |
| `--preset full` | adds atuin (history), tmux, btop, lazygit, gh, web terminal |
| `--shell zsh\|fish\|both` | which shell to set up |
| `--level beginner\|pro\|advanced` | how much it explains and asks |
| `--yes` | no questions, use the defaults |
| `--dry-run` | show everything it would do, change nothing |
| `--no-chsh` | don't change your default shell |

On Windows it's the same idea: `-Preset full -Level pro -Yes -DryRun -NoCmd -Name Alex`.

---

## Your first 5 minutes

1. Open a new terminal. You'll see the dashboard.
2. Type `myterm` (or press `alt+m`). That's the menu. Everything is in there.
3. Try `theme` and scroll through the themes. Enter picks one.
4. Try `tools` and look around. Nothing installs until you pick it.
5. Go into a project folder and type `run`. Stuck on something? `learn`.

Don't like the dashboard on every new tab? `welcome off`.

---

## Your level

| level | what it's like |
| :-- | :-- |
| **beginner** | explains what's going on with little `\|` notes, and asks before doing things |
| **pro** | short messages. answers the easy "yes" questions for you |
| **advanced** | like pro, but quiet. no tips. you read `--help` or `learn` when you want details |

Change it any time with `myterm level` (or from the menu). Risky things - deleting, overwriting,
running a script from the internet, signing in to an account - **always** ask, whatever your level.

---

## Commands

Every command has `--help`. Here are the main ones. The full list with examples is in
**[docs/COMMANDS.md](docs/COMMANDS.md)**.

**Start here**

| command | what it does |
| :-- | :-- |
| `myterm` | the menu. also `myterm help`, `myterm level`, `myterm update`, `myterm doctor`, `myterm keys` |
| `learn` | easy guides: terminal basics, git, github, npm, python, docker, ssh, hosting, PATH... |
| `run` | what can I run in this folder? knows npm/pnpm/bun, python, make, just, rust, go, docker, php/laravel, ruby/rails, java (gradle/maven), .net, flutter, deno, elixir, swift, zig, c/c++, hugo, plain html, terraform, jupyter, shell scripts. new types go in [config/projects.txt](config/projects.txt) |
| `langs` | which languages a project is written in, with % and a colored bar, like on github |
| `tools` | 120+ tools to install when you want them. `tools lazygit` installs one directly |
| `shortcut` | see every shortcut (type to search), and add, change or remove your own |

**Look & feel**

| command | what it does |
| :-- | :-- |
| `theme` | color themes (360+) with a preview |
| `font` | install a Nerd Font and set it in your terminal app. `font size 14` changes the size |
| `style` | change the prompt look (or `seticon`, `setframe`, `setpill` directly) |
| `art` | pick the dashboard ASCII art. `art -a name` adds your own |
| `welcome` | show the dashboard. `welcome off` / `welcome on` |
| `myname` | change the name on the dashboard |

**Files**

| command | what it does |
| :-- | :-- |
| `files` | browse files with a preview |
| `search <text>` | search text inside files, with a preview, and open the match |
| `bigfiles` | find files over 100MB (or `bigfiles 1G`) |
| `disk` | the biggest things inside a folder |
| `extract <file>` | unpack zip, tar.gz, 7z, rar... |
| `backup` | save folders (a website, a project) as small files with a tag. `backup list`, `backup restore` |
| `delete` | pick many files/folders and remove them. they go to the trash, `delete undo` brings them back |
| `replace <old> <new>` | find & replace text in many files (shows them and asks first) |
| `note` | quick notes. `note buy milk`, then `note` to read them |
| `copyfile` / `pastefile` | file → clipboard / clipboard → file |

**Network & system**

| command | what it does |
| :-- | :-- |
| `share` | share this folder on your wifi (or run the project in it) |
| `webterm` | open this terminal in a browser on another device |
| `myip` | your local and public IP |
| `sshserver` | let other devices log in to this one with ssh |
| `upgrade` | update all system packages |
| `cleanup` | clear caches |
| `killapp` | pick running programs and stop them |
| `gitsetup` | sensible git settings (shows them and asks first) |

**Android only:** `settings` (open settings screens), `getapk` (copy an app's APK),
`phone in` / `phone out` (move files between Termux and phone storage), `mirror` (fastest package mirror), `wallpaper`.

---

## Tools you can add

`tools` opens a list of 120+ tools. Beginners pick a group first; pro and advanced get one big
searchable list. `*` means you already have it. Only tools that can install on *your* device are shown.

| group | some of what's inside |
| :-- | :-- |
| ai | Claude Code, Gemini CLI, Codex, Copilot CLI, OpenCode, Aider, llm, Ollama |
| web | Caddy, cloudflared, miniserve, Tailscale, pm2, Vercel, Netlify, Wrangler, Stripe CLI, HTTPie |
| cloud | Docker, lazydocker, kubectl, k9s, Supabase, Firebase, MongoDB Atlas, Neon, Railway, Fly.io, DigitalOcean, AWS |
| data | jq, yq, VisiData, SQLite, mongosh, Harlequin, pgcli |
| lang | Python, Node.js, pnpm, Bun, Deno, uv, Go, Rust, mise |
| git | gh, lazygit, delta, gitleaks |
| files | yazi, broot, eza, fd, dust, croc, rclone, Syncthing |
| system | btop, fastfetch, tmux, zellij, topgrade, hyperfine |
| pi | Pi-Apps, Raspberry Pi Connect, Pi-hole, gpiozero, camera apps *(only on a Pi)* |
| desktop | GlazeWM, komorebi, YASB, AeroSpace, linutil/winutil, and links to full Hyprland setups |

```bash
tools                 # browse and pick
tools supabase gh     # install these right away
tools info caddy      # what it is, how to try it, how it installs
tools login           # sign in to the ones that have accounts (gh, supabase, vercel...)
```

Tools with an online account offer to sign you in right after they install. It's always your choice.
The whole list is one text file, [config/tools.txt](config/tools.txt), so adding a tool is one line.

---

## Shortcuts

Type `shortcut` to see all of them, with search. Making your own takes one line, and it works in zsh,
fish, PowerShell and CMD:

```bash
shortcut add gs git status                      # now 'gs' runs 'git status'
shortcut add serve "python -m http.server 8000"
shortcut rm gs                                  # remove it
shortcut edit                                   # change them all in one file
shortcut new backupphotos                       # make a whole new command (a small script) and open it
```

Yours live in `~/.config/myterm/shortcuts` (one per line, `name = command`) and your own commands in
`~/.config/myterm/bin/`. Updates never touch them. These come built in:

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

## Keys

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

Everything else you choose (name, level, theme, art, prompt style, notes) lives in `~/.config/myterm/`.
Some other things you can do:

- **Your own theme:** copy any file from `themes/` into `~/.config/myterm/themes/`, change the colors, then `theme <name>`
- **Your own art:** `art -a mycat`, paste, then press ctrl+d
- **Your own shortcuts and commands:** `shortcut add` / `shortcut new` (see [Shortcuts](#shortcuts))
- **Your own guide:** drop a `.md` file in `~/.config/myterm/learn/` and it shows up in `learn`
- **Full prompt control:** put your own Starship config at `~/.config/myterm/starship.user.toml`
- **Turn things off:** `welcome off`, `export MYTERM_NO_AUTOLS=1` (stops the auto file list after `cd`), `NO_COLOR=1`,
  `touch ~/.config/myterm/no-update-check`

## Update and uninstall

```bash
myterm update      # see what's new and get it (the dashboard and menu tell you when there is an update)
myterm doctor      # see what's installed and what's missing
myterm uninstall   # remove everything, put your old files back (or just type: off)
```

---

## How the repo is laid out

```
install.sh / install.ps1       the installers (unix / windows)
uninstall.sh / uninstall.ps1   put everything back
bin/                           every command (bash). one file each, with --help at the top
core/lib.sh                    shared helpers: colors, screen size, menus, installing, your level
core/prompt.sh                 builds the prompt from your choices
shells/zsh/                    zsh config + aliases
shells/fish/                   fish config + aliases
shells/pwsh/                   powershell: every command, the menu and the dashboard
shells/cmd/                    cmd: clink script, aliases, small shims that call powershell
config/tools.txt               every tool `tools` can install (both bash and powershell read it)
config/                        starship template, fastfetch, nano, termux keys
themes/                        360+ color themes (simple key=value files)
assets/ascii/                  dashboard art
assets/learn/                  the `learn` guides (plain markdown)
vendor/termux-nf               termux font switcher (credit below)
docs/                          command guide, images
```

How it fits together: your `.zshrc` (or fish/PowerShell profile) is just one line that loads
the file in `shells/`. Commands live in `bin/`, which gets added to your PATH. Colors only use
the 16 basic terminal colors, so `theme` recolors *everything*: prompt, menus, dashboard.

---

## Help, something's off

| problem | fix |
| :-- | :-- |
| icons show as boxes or `?` | run `font`. it installs a Nerd Font and sets it in your terminal app. over ssh, set the font on the computer you type on |
| the prompt shows `?` instead of icons | type `myterm icons` and answer **n**. you get a plain prompt that works with any font. on first start myterm asks this once by itself |
| art and icons are `?` on Windows | you're in the old blue console window. open **Windows Terminal** instead (free in the Microsoft Store, built into Windows 11). myterm shows a plain prompt there so it still looks clean. `myterm icons on` / `off` forces it |
| icons are `?` in VS Code / Cursor | run `font` once. it sets the Nerd Font in the editor's terminal too |
| colors didn't change (desktop) | some terminals ignore color codes inside tmux. try outside tmux, or set the theme in the terminal app |
| Windows: "running scripts is disabled" | run `Set-ExecutionPolicy RemoteSigned -Scope CurrentUser`, then open a new tab |
| clipboard commands fail on Android | install the Termux:API **app** and `pkg install termux-api` |
| "command not found" right after `tools` installs something | open a new tab. `learn path` explains why |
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
  [powershell-profile](https://github.com/ChrisTitusTech/powershell-profile), and `tools` can launch his
  [linutil](https://github.com/ChrisTitusTech/linutil) / [winutil](https://github.com/ChrisTitusTech/winutil) toolboxes
- **In `tools`, as optional installs:** [LazyVim](https://github.com/LazyVim/LazyVim), [GlazeWM](https://github.com/glzr-io/glazewm),
  [komorebi](https://github.com/LGUG2Z/komorebi), [YASB](https://github.com/amnweb/yasb), [AeroSpace](https://github.com/nikitabobko/AeroSpace).
  Full desktop setups (Omarchy, HyDE, ML4W, end-4, JaKooLit, Caelestia, Noctalia, gh0stzk) are listed with links,
  because they replace your whole desktop and you should read their own guide first
- **Everything else in `tools`** belongs to its own authors and is installed from their official
  packages, releases or install scripts. myterm only points to them. The Raspberry Pi extras come from
  [Pi-Apps](https://github.com/Botspot/pi-apps), [Pi-hole](https://github.com/pi-hole/pi-hole) and the
  [Raspberry Pi Foundation](https://www.raspberrypi.com)

Respect to the open-source community.
