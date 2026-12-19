# basics - move around and handle files in the terminal

The terminal is just a place where you type what you want.
It always sits "inside" one folder. Most commands work on that folder.

## where am i

```sh
pwd            # print the folder you are in
ls             # list what is here
ls -la         # list everything, hidden files too, with details
```

On PowerShell `pwd` and `ls` work too. `ls -Force` shows hidden files.

## moving around

```sh
cd projects    # go into a folder
cd ..          # go one folder up
cd ~           # go home
cd -           # go back to where you were before (not PowerShell)
```

Tip: names with spaces need quotes, like `cd "my stuff"`.

## making and copying things

```sh
mkdir notes              # new folder
mkdir -p a/b/c           # make the whole path in one go
cp file.txt backup.txt   # copy a file
cp -r src src-old        # copy a folder (needs -r)
mv old.txt new.txt       # rename
mv new.txt notes/        # move into a folder
```

PowerShell: `mkdir a/b/c` already makes the whole path.
For folders use `cp -r src src-old` there too, it works.

## deleting

```sh
rm file.txt        # delete a file
rm -r old-folder   # delete a folder and everything in it
```

Careful here. There is no trash bin. Once it's gone, it's gone.
I always run `ls` first to check what I'm about to delete.
On PowerShell use `rm -r -Force old-folder` for folders.

## the keys that make it fast

- `Tab` finishes names for you. Type `cd pro` and hit Tab.
  Hit it twice to see all choices.
- `Up arrow` brings back the last command. Keep pressing for older.
- `Ctrl+C` stops whatever is running. Use it when something hangs.
- `Ctrl+R` searches your old commands. Type a part, press Enter.
- `clear` (or `Ctrl+L`) cleans the screen.

## when you get stuck

```sh
man ls          # full manual (q to quit)
ls --help       # short help
tldr ls         # simple examples, if tldr is installed
```

More keys are in `learn shortcuts`. Files and editing are in
`learn files`.
