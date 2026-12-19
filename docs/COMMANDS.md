# Every command

This file is made from each command's `--help` text, so it always matches the code.
Rebuild it with `bash docs/build-commands.sh`.

**Tip:** you don't have to remember any of this. Type `myterm` (or press `alt+m`) for a menu.
On Windows the same commands exist in PowerShell and CMD (minus the Android-only ones).

## Start here

### `langs`

```
langs - which languages a project is written in, like the bar on github

usage:
  langs            this folder
  langs ~/mysite   another folder
  langs -a         show every language, not just the top 6
  langs -l         one short line (what run shows on top)

counts the size of the code files, like github does. node_modules, .git, vendor,
build folders, minified files, docs and data (json, yaml, md) are skipped.
new language? add one line to config/languages.txt
```

### `learn`

```
learn - short, easy guides for the stuff nobody explains: npm, git, docker, ssh, hosting...

usage:
  learn            pick a guide from the list (preview on the side)
  learn <topic>    open one right away (example: learn npm)
  learn list       print the topics

the guides are plain text files in assets/learn/. you can add your own
in ~/.config/myterm/learn/ (same format: line 1 is "# topic - what it is").
```

### `myterm`

```
myterm - the main command. start here if you forget anything.

usage:
  myterm             open the menu (or press alt+m anywhere)
  myterm help        list every command, grouped, with one line each
  myterm update      pull the latest version and rebuild your prompt
  myterm doctor      check what's installed and what's missing
  myterm version     show which version you're on
  myterm keys        list the keyboard shortcuts
  myterm level       beginner, pro or advanced (how much it explains and asks)
  myterm uninstall   remove everything and put your old files back

every command also has its own help:  <command> --help
```

### `run`

```
run - see what you can do in this project folder, and run it. no need to remember npm/make/cargo commands.

usage:
  run            list everything you can run here, pick one
  run <name>     run that one directly (example: run dev, run test)
  run list       just print the list

  run langs      which languages this project is written in (like github)

it understands: package.json (npm, pnpm, yarn, bun), python, Makefile, justfile,
rust, go, docker compose, php/laravel, ruby/rails/jekyll, java (gradle, maven,
spring), .net, flutter/dart, deno, elixir/phoenix, swift, zig, c/c++ (cmake, meson),
hugo, plain html sites, terraform, jupyter and shell scripts.
new project type? add a few lines to config/projects.txt
it always shows the real command before running it, so you learn as you go.
```

### `shortcut`

```
shortcut - see every shortcut, and make your own

usage:
  shortcut                       list all shortcuts (type to search)
  shortcut add gs git status     make 'gs' run 'git status'
  shortcut add serve "python -m http.server 8000"
  shortcut rm gs                 remove one of yours
  shortcut edit                  open your shortcuts file
  shortcut new mytool            make your own command (a small script) and open it

yours live in ~/.config/myterm/shortcuts (one per line: name = command)
and ~/.config/myterm/bin (your own commands). they work in zsh, fish,
powershell and cmd, and updates never touch them.
```

### `tools`

```
tools - 100+ handy tools you can install whenever you want. nothing is forced on you.

usage:
  tools              open the list. type to search, tab = mark, enter = install
  tools <name> ...   install these right away (example: tools lazygit btop)
  tools list         print everything (add a group: tools list web)
  tools info <name>  what it is, how to try it, how it gets installed
  tools login        sign in to the tools you installed (github, supabase, vercel...)

groups: git editor lang files text data web cloud net system media security ai pi fun desktop android
beginners see the groups first, then the tools inside. pro/advanced get one big searchable list.
the list lives in config/tools.txt, so adding a tool is one line.
only tools that can actually install on your device are shown.
```

## Look & feel

### `art`

```
art - pick the ascii art shown on the dashboard

usage:
  art             open the picker (arrows to browse, enter to use)
  art -a <name>   add your own art: paste it, then press ctrl+d
  art -rm         delete one of your own arts

built-in art lives in the repo, yours goes in ~/.config/myterm/ascii/
tip: art narrower than ~30 characters looks best on phones.
```

### `font`

```
font - change the terminal font (nerd fonts, so icons show up)

usage:
  font          pick a font from a list
  font Meslo    install that one straight away

  font size 13  change just the size

termux: the font is applied right away.
desktop: the font is installed for you, then set in the terminal apps it
         knows: kitty, ghostty, foot, alacritty, gnome terminal, ptyxis,
         xfce terminal, lxterminal (raspberry pi), macos terminal.
         the old config is saved next to it as *.myterm-bak first.
         other apps: it tells you the exact font name to pick.
```

### `myname`

```
myname - change the name shown on the dashboard

usage:
  myname Alex
```

### `setframe`

```
setframe - change the lines that wrap around the 2-line prompt

usage:
  setframe       pick a style: rounded, square, heavy, dots, none, custom
  setframe -d    back to the default (rounded)

  ╭─ ~/code  main
  ╰─❯
```

### `seticon`

```
seticon - change the prompt arrow (the thing right before where you type)

usage:
  seticon          pick from your saved icons
  seticon λ        use λ (and save it to your list for later)
  seticon -d       back to the default ❯
  seticon -rm      remove an icon from your saved list
```

### `setpill`

```
setpill - change the shape of the ends of the colored folder block

usage:
  setpill       pick: rounded, sharp, slanted, flames, pixels, square
  setpill -d    back to rounded

needs a nerd font to look right (font installs one).
```

### `style`

```
style - one menu for all the prompt looks (icon, frame, pill shape)

usage:
  style        open the menu
  style reset  put everything back to default
```

### `theme`

```
theme - pick a color theme. 360+ themes, with a color preview.

usage:
  theme            open the picker (type to search, enter to apply)
  theme dracula    apply a theme by name
  theme reset      go back to the default myterm colors
  theme list       print all theme names

how it works:
  termux   -> writes ~/.termux/colors.properties and reloads termux
  anything else -> tells your terminal the new colors right away, and
                   re-applies them every time a new shell starts.

add your own: drop a file like the ones in themes/ into
~/.config/myterm/themes/  (background=, foreground=, cursor=, color0..15=)
```

### `wallpaper`

```
wallpaper - put a wallpaper behind termux (android only)

usage:
  wallpaper                pick an image from Downloads, Pictures or Camera
  wallpaper photo.jpg      use this file
  wallpaper --default      remove the wallpaper

note: needs a termux version that supports background images.
```

### `welcome`

```
welcome - the welcome dashboard (ascii art + system info + a random tip)

usage:
  welcome          show it now
  welcome off      stop showing it when a new terminal opens
  welcome on       show it again on every new terminal

it fits itself to your screen: art next to info on wide screens,
art above info on phones, and just the info when even that's too tight.
change the art with `art`, change the name with `myname`.
```

## Files

### `backup`

```
backup - save folders (a website, a project...) as small compressed files, with a tag

usage:
  backup                      pick folders/files here (tab marks several), add a tag, save
  backup mysite -t before-redesign     save 'mysite' with a tag
  backup list                 see your backups (name, tag, date, size)
  backup restore              pick a backup and unpack it (never overwrites, makes a new folder)
  backup rm                   pick backups to delete
  backup where ~/drive/bk     change where backups are kept (now: ~/backups)
  backup -c notes.txt         quick copy next to the file (notes.txt.backup.<date>)

stuff you can rebuild (node_modules, .venv, caches) is skipped so backups stay small.
add --all to keep it.
```

### `bigfiles`

```
bigfiles - find big files that eat your storage

usage:
  bigfiles            files over 100MB, below this folder
  bigfiles 500M       files over 500MB
  bigfiles 1G ~       files over 1GB in your home folder
```

### `checksum`

```
checksum - md5, sha1 and sha256 of a file (to check downloads)

usage:
  checksum file.iso
  checksum file.iso <expected-hash>   tells you if it matches
```

### `decrypt`

```
decrypt - unlock a file made by 'encrypt'

usage:
  decrypt secrets.txt.enc     -> secrets.txt
```

### `disk`

```
disk - show the 20 biggest things inside a folder

usage:
  disk          this folder
  disk ~/Downloads
```

### `encrypt`

```
encrypt - lock a file with a password (aes-256). makes file.enc

usage:
  encrypt secrets.txt

the original stays. delete it yourself once you've checked decrypt works.
```

### `extract`

```
extract - unpack any archive. no need to remember tar flags.

usage:
  extract file.zip            unpack here
  extract file.tar.gz out/    unpack into out/

works with: zip, tar, tar.gz/tgz, tar.bz2, tar.xz, tar.zst, gz, bz2, xz, 7z, rar
```

### `files`

```
files - look inside files without opening them (with syntax colors)

usage:
  files          browse files here (3 folders deep), preview on the side
  files src      browse inside src/

enter shows the whole file, esc quits.
```

### `note`

```
note - super quick notes, saved with the time

usage:
  note buy milk      add a note
  note               show all notes
  note -e            open the notes file in your editor
  note -c            clear all notes (asks first)
```

### `replace`

```
replace - find and replace text in many files. shows the files and asks first.

usage:
  replace old new           every file below this folder
  replace old new '*.js'    only .js files

plain text, not regex. a .bak copy of each changed file is kept.
```

### `search`

```
search - search for text inside files, with a preview of each match

usage:
  search todo           find "todo" in every file below this folder
  search "api key" src  only look in src/

case doesn't matter. enter opens the file in your editor at that line.
```

## Clipboard

### `copyfile`

```
copyfile - copy a file's text into your clipboard

usage:
  copyfile notes.txt
  echo hi | copyfile      (works with pipes too)
```

### `pastefile`

```
pastefile - save what's in your clipboard into a file

usage:
  pastefile script.py       clipboard -> script.py (asks before overwriting)
```

### `runcopied`

```
runcopied - run python code that's in your clipboard

usage:
  runcopied        shows the code first and asks before running it
```

## Network

### `myip`

```
myip - show your ip addresses

usage:
  myip     local ip (your wifi/lan) and public ip (what websites see)
```

### `share`

```
share - run the project in this folder, or just share the files

usage:
  share          port 8080
  share 3000     another port

it guesses: package.json -> npm start, main.py/app.py -> python,
anything else -> a simple file server. open the link on any device on your wifi.
```

### `sshserver`

```
sshserver - start or stop an ssh server so you can log in from another device

usage:
  sshserver start    start it and show how to connect
  sshserver stop     stop it
  sshserver status   is it running?

termux: port 8022, asks you to set a password the first time.
linux/mac: uses the system ssh service (needs sudo).
```

### `webterm`

```
webterm - use this terminal from a browser on another device (same wifi)

usage:
  webterm          view-only: the other device can watch, not type
  webterm --write  let the other device type too
  webterm 9000     pick the port (default 7681)

a random password is made every time and shown on screen.
only use it on wifi you trust. ctrl+c stops it.
```

## System

### `cleanup`

```
cleanup - free up space: clears caches and package leftovers

usage:
  cleanup    shows what it will clear and asks first

safe: it doesn't touch your files, settings, or installed plugins.
```

### `delete`

```
delete - remove many files and folders at once, safely (they go to the trash first)

usage:
  delete                 pick files/folders here (tab marks several, sizes shown)
  delete old-site *.log  move these to the trash
  delete undo            pick things from the trash and put them back
  delete trash           see what's in the trash and how big it is
  delete empty           empty the trash for good
  delete --now x         skip the trash, delete for good (asks first)
```

### `gitsetup`

```
gitsetup - turn on sensible git settings (shows them and asks first)

usage:
  gitsetup
```

### `killapp`

```
killapp - pick running programs from a list and stop them

usage:
  killapp       tab marks several, enter stops them

it asks nicely first (TERM); if a program ignores that, it forces it (KILL).
```

### `upgrade`

```
upgrade - update all your system packages in one go

usage:
  up        updates everything (asks for your password on linux)
```

## Android only

### `getapk`

```
getapk - copy an installed app's apk into this folder (android only)

usage:
  getapk        pick an app from the list

apps that are split into several apks (common for big apps) get all
their parts copied into a folder.
```

### `mirror`

```
mirror - pick the fastest termux package mirror (android only)

usage:
  mirror          test mirrors near you and pick one
  mirror classic  open termux's own mirror picker

slow 'pkg install'? this usually fixes it.
```

### `phone`

```
phone - move files between termux and your phone storage (android only)

usage:
  phone in     pick files from phone storage, copy them here
  phone out    pick files here, copy them to your phone's Download folder

tab marks several files. type to search.
```

### `settings`

```
settings - open android settings screens from the terminal (android only)

usage:
  settings          pick a screen from the list (type to search)
  settings wifi     jump straight there (any word from the list works)
  settings add      save your own shortcut (any android settings action)
  settings rm       delete one of your shortcuts
```

## Old names still work

Typed an old name from muscle memory? It still runs the new command.

| old | now |
| :-- | :-- |
| `amv` | `settings` |
| `beam` | `webterm` |
| `copyclip` | `copyfile` |
| `dash` | `welcome` |
| `duf` | `disk` |
| `findbig` | `bigfiles` |
| `fkill` | `killapp` |
| `freplace` | `replace` |
| `ftext` | `search` |
| `gfix` | `gitsetup` |
| `host` | `share` |
| `kawai` | `art` |
| `ninja` | `tools` |
| `peek` | `files` |
| `rep` | `pastefile` |
| `reveal` | `myip` |
| `runclip` | `runcopied` |
| `scrub` | `cleanup` |
| `setbg` | `wallpaper` |
| `setlook` | `font` |
| `setname` | `myname` |
| `setprompt` | `style` |
| `setrepo` | `mirror` |
| `setstyle` | `theme` |
| `snatch` | `getapk` |
| `tssh` | `sshserver` |
| `up` | `upgrade` |
| `warp` | `phone` |

## Shortcuts (aliases)

Defined in `shells/zsh/aliases.zsh`, `shells/fish/aliases.fish`, `shells/pwsh/profile.ps1` and `shells/cmd/aliases.doskey`.

```
  shortcuts
  mkcd <dir>       make a folder and go into it
  cpg / mvg        copy/move, then go to the destination folder
  cd <name>        smart cd (zoxide). remembers where you have been
  .. / ... / ....  go up 1, 2, 3 folders
  ls / la / lt     list files (eza with icons), long list, tree
  cat              bat with colors
  q / c            exit / clear
  g ga gc gp gl    git, add all, commit -m, push, pull
  v                open neovim (or your $EDITOR)
  gco gb glog      git checkout, branches, pretty log
  gundo            undo the last commit (keeps your changes)
  lg               lazygit
  x / bk           extract / backup
  serve            share this folder (same as share)
  t                tmux: join the "main" session or start it
  cheat <cmd>      quick examples for any command
  please           run your last command again with sudo
  weather / now    weather here / date and time
  path             show your PATH, one folder per line
  reload!          restart the shell to load changes
  esc esc          put sudo in front of the current line
  alt+m            open the myterm menu
  off              uninstall myterm


```
