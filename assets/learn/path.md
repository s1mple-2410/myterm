# path - why "command not found" happens and how to fix it

## what is PATH

When you type `node`, the shell doesn't search your whole disk.
It only looks in a short list of folders. That list is PATH.
If the program isn't in one of them: "command not found".

PATH is an **environment variable**. Those are just named values
every program can read, like `HOME`, `EDITOR` or `API_URL`.

## see it

```sh
echo $PATH             # bash, zsh, fish
echo $PATH | tr ':' '\n'   # one folder per line
which node             # where does a command come from
```

```powershell
$env:Path -split ';'   # powershell, one per line
Get-Command node       # where does it come from
```

## set a variable just for now

```sh
export EDITOR=nano          # bash, zsh
set -gx EDITOR nano         # fish
```

```powershell
$env:EDITOR = "nano"        # powershell
```

This is gone when you close the terminal.

## add a folder to PATH for good

Say your tools are in `~/.local/bin`.

bash: add this line to `~/.bashrc`
zsh: add it to `~/.zshrc`

```sh
export PATH="$HOME/.local/bin:$PATH"
```

fish (saves it by itself, run once):

```sh
fish_add_path ~/.local/bin
```

PowerShell (for your user, run once):

```powershell
$p = [Environment]::GetEnvironmentVariable("Path", "User")
$new = "$p;$HOME\tools"
[Environment]::SetEnvironmentVariable("Path", $new, "User")
```

Then open a new terminal.

## why it breaks right after installing

1. **The terminal was open before the install.** It still has the
   old PATH. Close it and open a new one. This fixes most cases.
2. **The installer put it in a folder that isn't in PATH.**
   Find where it went, then add that folder like above.
   Common ones: `~/.local/bin`, `~/.cargo/bin`, `~/go/bin`,
   `npm prefix -g` (add `/bin` on linux/mac).
3. **The shell remembers old spots.** Run `hash -r` in bash,
   `rehash` in zsh.

To check quickly if it's a PATH issue, run it with the full path,
like `~/.local/bin/mytool`. If that works, PATH is the problem.
