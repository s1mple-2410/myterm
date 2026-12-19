# python - run scripts and install packages the right way

`python` runs your code. `pip` installs packages for it.
That's the difference.

```sh
tools python       # install it with myterm
python --version   # on some linux/mac it's python3
pip --version      # or pip3
```

On Windows, if `python` opens the Microsoft Store, install python
with `winget install Python.Python.3.13` and open a new terminal.

## virtual environments (do this for every project)

A venv is a private box of packages just for one project.
Without it, projects fight over package versions. Trust me.

```sh
cd my-project
python -m venv .venv
```

Turn it on:

```sh
# termux, linux, mac (bash/zsh)
source .venv/bin/activate
# fish
source .venv/bin/activate.fish
```

```powershell
# windows powershell
.venv\Scripts\Activate.ps1
```

If PowerShell says scripts are disabled, run this once:

```powershell
Set-ExecutionPolicy -Scope CurrentUser RemoteSigned
```

You'll see `(.venv)` in your prompt. Turn it off with `deactivate`.
Add `.venv/` to `.gitignore`.

## install packages

```sh
pip install requests
pip install -r requirements.txt
pip uninstall requests
pip list
```

On newer Linux/mac, pip outside a venv says
"externally-managed-environment". That's the hint to use a venv.

## requirements.txt

A list of what your project needs, so others can install it.

```sh
pip freeze > requirements.txt     # save what's installed
pip install -r requirements.txt   # install it on another device
```

## uv, the fast way

uv does venv + pip in one tool and it's really fast.

```sh
# termux
pkg install uv
# linux, mac
curl -LsSf https://astral.sh/uv/install.sh | sh
```

```powershell
# windows
winget install astral-sh.uv
```

```sh
uv venv                      # make .venv
uv pip install requests      # like pip, but fast
uv init my-app               # new project with pyproject.toml
uv add requests              # add a package to the project
uv run main.py               # run inside the project's venv
```

With `uv run` you don't even need to activate anything.
