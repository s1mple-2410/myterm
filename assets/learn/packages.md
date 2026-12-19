# packages - install, update and remove programs

A package manager is like an app store for the terminal.
You ask for a program by name, it downloads and installs it.
It also knows how to update and remove it later.

Every system has its own one:

- Termux on Android: `pkg`
- Debian, Ubuntu, Mint: `apt`
- macOS (and Linux too): `brew`
- Windows: `winget` (it's already there on Windows 10/11)

## the commands side by side

| job        | termux            | apt (linux)              |
|------------|-------------------|--------------------------|
| refresh    | `pkg update`      | `sudo apt update`        |
| install    | `pkg install git` | `sudo apt install git`   |
| update all | `pkg upgrade`     | `sudo apt upgrade`       |
| remove     | `pkg uninstall git` | `sudo apt remove git`  |
| search     | `pkg search git`  | `apt search git`         |

| job        | brew (mac)          | winget (windows)          |
|------------|---------------------|---------------------------|
| refresh    | `brew update`       | (automatic)               |
| install    | `brew install git`  | `winget install Git.Git`  |
| update all | `brew upgrade`      | `winget upgrade --all`    |
| remove     | `brew uninstall git`| `winget uninstall Git.Git`|
| search     | `brew search git`   | `winget search git`       |

## some things i learned the hard way

Termux: never use `sudo`. You don't need it, and it won't work.
Also don't use `apt` with sudo on Termux, just `pkg`.

apt: run `sudo apt update` first, or it may say "unable to locate
package" even though the package exists.

winget: names are often like `Publisher.App`. Search first:

```powershell
winget search ripgrep
winget install BurntSushi.ripgrep.MSVC
```

After installing on Windows, close and open the terminal again.
Otherwise the new command often says "not recognized".
See `learn path` for why.

## language package managers

These install libraries for your code, not system programs:

- `npm`, `pnpm`, `bun` for javascript (see `learn npm`)
- `pip`, `uv` for python (see `learn python`)

Don't mix them up. `pkg install express` won't work,
`npm install express` will.

## the easy way

myterm has a picker that knows the right command for each system:

```sh
tools            # browse what you can install
tools lazygit    # install one directly
```
