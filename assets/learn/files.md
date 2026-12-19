# files - look inside, find and edit files

## look inside a file

```sh
cat notes.txt        # dump the whole file on screen
bat notes.txt        # same but with colors and line numbers
less big.log         # scroll through a long file
```

In `less`: arrows or space to scroll, `/word` to search, `q` to quit.
On Debian/Ubuntu `bat` is called `batcat`.
PowerShell: `cat` works. `Get-Content big.log -Tail 20` shows the end.

```sh
head -n 20 app.log   # first 20 lines
tail -n 20 app.log   # last 20 lines
tail -f app.log      # keep watching new lines (Ctrl+C to stop)
```

## edit a file

```sh
nano notes.txt       # easy, keys are shown at the bottom
micro notes.txt      # even easier, Ctrl+S save, Ctrl+Q quit
```

In nano: `Ctrl+O` then Enter saves, `Ctrl+X` quits.
If you ever land in vim by mistake: press `Esc`, type `:q!`, Enter.

## find files by name

```sh
find . -name "*.js"          # classic, works everywhere on unix
fd js                        # faster and simpler
fd -e md                     # all .md files
```

On Debian/Ubuntu `fd` is called `fdfind`.
PowerShell: `Get-ChildItem -Recurse -Filter *.js`

## find text inside files

```sh
grep -rn "TODO" .            # search all files, show line numbers
rg TODO                      # ripgrep, much faster, skips .git
rg -i "error" logs/          # ignore upper/lower case
```

`rg` also skips stuff in `.gitignore`, so no `node_modules` spam.
PowerShell: `Select-String -Path *.txt -Pattern "TODO"`

## permissions (linux, mac, termux)

Scripts need the "run" permission before you can start them.

```sh
chmod +x deploy.sh   # make it runnable
./deploy.sh          # now run it
ls -l deploy.sh      # the x in -rwxr-xr-x means runnable
```

If you see "Permission denied" when running your own script,
it's almost always this. Windows doesn't use chmod.

Missing a tool? `tools bat`, `tools fd`, `tools ripgrep`.
