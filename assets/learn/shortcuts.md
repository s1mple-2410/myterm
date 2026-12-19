# shortcuts - the keys that save you the most time

Learn three or four of these and you'll never go back.
On Termux, use the extra keys row above the keyboard for
Ctrl, Alt, Esc and Tab.

## the must-haves

| key       | what it does                                  |
|-----------|-----------------------------------------------|
| `Tab`     | finish a command or file name                 |
| `Ctrl+C`  | stop the running command                      |
| `Ctrl+D`  | exit the shell (or ssh, or python)            |
| `Ctrl+L`  | clear the screen                              |
| `Ctrl+R`  | search your old commands as you type          |
| `Up`      | previous command                              |

## moving on the line

| key       | what it does                                  |
|-----------|-----------------------------------------------|
| `Ctrl+A`  | jump to the start of the line                 |
| `Ctrl+E`  | jump to the end                               |
| `Ctrl+W`  | delete the word before the cursor             |
| `Ctrl+U`  | delete everything before the cursor           |
| `Alt+.`   | paste the last word of the previous command   |

`Alt+.` is my favorite. Example:

```sh
mkdir my-new-project
cd <Alt+.>        # becomes: cd my-new-project
```

These work in bash, zsh and fish. In PowerShell use `Home` and
`End` to jump, and `Ctrl+Backspace` to delete a word.

## repeat stuff

```sh
!!          # the whole last command
sudo !!     # forgot sudo? run the last one again with it
```

`!!` works in bash and zsh, not in fish or PowerShell.

## myterm extras

| key        | what it does                                 |
|------------|----------------------------------------------|
| `Alt+M`    | open the myterm menu                         |
| `Esc Esc`  | add `sudo` to the front of the line          |
| `Ctrl+T`   | pick a file with a fuzzy search              |
| `Alt+C`    | jump to a folder with a fuzzy search         |
| `Right`    | accept the grey suggestion                   |

The grey text after your cursor is a guess from your history.
Press the right arrow and it's yours.

In the `Ctrl+T` and `Alt+C` pickers, just start typing parts
of the name. Up/down to move, Enter to pick, Esc to cancel.

Typing `myterm` also opens the menu, and `learn` shows all guides.
