# Every command

This file is made from each command's `--help` text, so it always matches the code.
Rebuild it with `bash docs/build-commands.sh`.

**Tip:** you don't have to remember any of this. Type `myterm` (or press `alt+m`) for a menu.
On Windows the same commands exist in PowerShell and CMD (minus the Android-only ones).

## Look & feel

### `dash`

```
dash - the welcome dashboard (ascii art + system info + a random tip)

usage:
  dash          show it now
  dash off      stop showing it when a new terminal opens
  dash on       show it again on every new terminal

it fits itself to your screen: art next to info on wide screens,
art above info on phones, and just the info when even that's too tight.
change the art with `kawai`, change the name with `setname`.
```

### `kawai`

```
kawai - pick the ascii art shown on the dashboard

usage:
  kawai             open the picker (arrows to browse, enter to use)
  kawai -a <name>   add your own art: paste it, then press ctrl+d
  kawai -rm         delete one of your own arts

built-in art lives in the repo, yours goes in ~/.config/myterm/ascii/
tip: art narrower than ~30 characters looks best on phones.
```

### `setbg`

```
setbg - put a wallpaper behind termux (android only)

usage:
  setbg                pick an image from Downloads, Pictures or Camera
  setbg photo.jpg      use this file
  setbg --default      remove the wallpaper

note: needs a termux version that supports background images.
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

### `setlook`

```
setlook - change the terminal font (nerd fonts, so icons show up)

usage:
  setlook          pick a font from a list
  setlook Meslo    install that one straight away

termux: the font is applied right away.
desktop: the font gets installed for your user, then pick it in your
         terminal's settings (look for "<name> Nerd Font").
```

### `setname`

```
setname - change the name shown on the dashboard

usage:
  setname Alex
```

### `setpill`

```
setpill - change the shape of the ends of the colored folder block

usage:
  setpill       pick: rounded, sharp, slanted, flames, pixels, square
  setpill -d    back to rounded

needs a nerd font to look right (setlook installs one).
```

### `setprompt`

```
setprompt - one menu for all the prompt looks (icon, frame, pill shape)

usage:
  setprompt        open the menu
  setprompt reset  put everything back to default
```

### `setstyle`

```
setstyle - pick a color theme. 360+ themes, with a color preview.

usage:
  setstyle            open the picker (type to search, enter to apply)
  setstyle dracula    apply a theme by name
  setstyle reset      go back to the default myterm colors
  setstyle list       print all theme names

how it works:
  termux   -> writes ~/.termux/colors.properties and reloads termux
  anything else -> tells your terminal the new colors right away, and
                   re-applies them every time a new shell starts.

add your own: drop a file like the ones in themes/ into
~/.config/myterm/themes/  (background=, foreground=, cursor=, color0..15=)
```

## Files

### `backup`

```
backup - make a quick copy with the date and time in the name

usage:
  backup notes.txt     -> notes.txt.backup.20261219-142530
  backup myfolder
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

### `duf`

```
duf - show the 20 biggest things inside a folder

usage:
  duf          this folder
  duf ~/Downloads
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

### `findbig`

```
findbig - find big files that eat your storage

usage:
  findbig            files over 100MB, below this folder
  findbig 500M       files over 500MB
  findbig 1G ~       files over 1GB in your home folder
```

### `freplace`

```
freplace - find and replace text in many files. shows the files and asks first.

usage:
  freplace old new           every file below this folder
  freplace old new '*.js'    only .js files

plain text, not regex. a .bak copy of each changed file is kept.
```

### `ftext`

```
ftext - search for text inside files, with a preview of each match

usage:
  ftext todo           find "todo" in every file below this folder
  ftext "api key" src  only look in src/

case doesn't matter. enter opens the file in your editor at that line.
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

### `peek`

```
peek - look inside files without opening them (with syntax colors)

usage:
  peek          browse files here (3 folders deep), preview on the side
  peek src      browse inside src/

enter shows the whole file, esc quits.
```

## Clipboard

### `copyclip`

```
copyclip - copy a file's text into your clipboard

usage:
  copyclip notes.txt
  echo hi | copyclip      (works with pipes too)
```

### `rep`

```
rep - save what's in your clipboard into a file

usage:
  rep script.py       clipboard -> script.py (asks before overwriting)
```

### `runclip`

```
runclip - run python code that's in your clipboard

usage:
  runclip        shows the code first and asks before running it
```

## Network

### `beam`

```
beam - use this terminal from a browser on another device (same wifi)

usage:
  beam          view-only: the other device can watch, not type
  beam --write  let the other device type too
  beam 9000     pick the port (default 7681)

a random password is made every time and shown on screen.
only use it on wifi you trust. ctrl+c stops it.
```

### `host`

```
host - run the project in this folder, or just share the files

usage:
  host          port 8080
  host 3000     another port

it guesses: package.json -> npm start, main.py/app.py -> python,
anything else -> a simple file server. open the link on any device on your wifi.
```

### `reveal`

```
reveal - show your ip addresses

usage:
  reveal     local ip (your wifi/lan) and public ip (what websites see)
```

### `tssh`

```
tssh - start or stop an ssh server so you can log in from another device

usage:
  tssh start    start it and show how to connect
  tssh stop     stop it
  tssh status   is it running?

termux: port 8022, asks you to set a password the first time.
linux/mac: uses the system ssh service (needs sudo).
```

## System

### `fkill`

```
fkill - pick running programs from a list and stop them

usage:
  fkill       tab marks several, enter stops them

it asks nicely first (TERM); if a program ignores that, it forces it (KILL).
```

### `gfix`

```
gfix - turn on sensible git settings (shows them and asks first)

usage:
  gfix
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
  myterm uninstall   remove everything and put your old files back

every command also has its own help:  <command> --help
```

### `ninja`

```
ninja - pick tools from a list and install them all at once

usage:
  ninja            open the list (tab = mark, enter = install)
  ninja list       just print the list

after installing, it shows a one-line "how to use" for each tool.
works with pkg (termux), apt, dnf, pacman, zypper, apk and brew.
```

### `scrub`

```
scrub - free up space: clears caches and package leftovers

usage:
  scrub      shows what it will clear and asks first

safe: it doesn't touch your files, settings, or installed plugins.
```

### `up`

```
up - update all your system packages in one go

usage:
  up        updates everything (asks for your password on linux)
```

## Android only

### `amv`

```
amv - open android settings screens from the terminal (android only)

usage:
  amv          pick a screen from the list (type to search)
  amv wifi     jump straight there (any word from the list works)
  amv add      save your own shortcut (any android settings action)
  amv rm       delete one of your shortcuts
```

### `setrepo`

```
setrepo - pick the fastest termux package mirror (android only)

usage:
  setrepo          test mirrors near you and pick one
  setrepo classic  open termux's own mirror picker

slow 'pkg install'? this usually fixes it.
```

### `snatch`

```
snatch - copy an installed app's apk into this folder (android only)

usage:
  snatch        pick an app from the list

apps that are split into several apks (common for big apps) get all
their parts copied into a folder.
```

### `warp`

```
warp - move files between termux and your phone storage (android only)

usage:
  warp in     pick files from phone storage, copy them here
  warp out    pick files here, copy them to your phone's Download folder

tab marks several files. type to search.
```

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
  serve            share this folder (same as host)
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
