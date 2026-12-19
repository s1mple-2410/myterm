# github - put your code online and work with others

Git lives on your device. GitHub is a website that keeps a copy
of your repo online. Push sends your commits up, pull brings
others' commits down.

## log in once with gh

`gh` is GitHub's own command. It handles login for you,
so no typing passwords or tokens into git.

```sh
gh auth login      # pick GitHub.com, HTTPS, login with browser
gh auth status     # check you're logged in
```

Install it with `tools gh` if it's missing.

## get a repo onto your device

```sh
git clone https://github.com/user/project.git
cd project
```

Or with gh: `gh repo clone user/project`

## send your work up

```sh
git add .
git commit -m "fix menu on small screens"
git push
```

First push of a new branch needs one extra bit:

```sh
git push -u origin my-branch
```

## get the latest changes

```sh
git pull
```

Do this before you start working. Saves you from conflicts later.

## make a new repo from a local folder

```sh
cd my-project
git init
git add .
git commit -m "first commit"
gh repo create my-project --public --source=. --push
```

Use `--private` instead if you don't want it public.

## forks and pull requests, in plain words

- A **fork** is your own copy of someone else's repo.
  You can change it however you like.
- A **pull request** (PR) is you asking them:
  "hey, please take my changes into your repo".

```sh
gh repo fork owner/project --clone
cd project
git switch -c fix-typo
# make your changes
git commit -am "fix typo in readme"
git push -u origin fix-typo
gh pr create      # asks for a title and text, then opens the PR
```

Check on it with `gh pr status` or `gh pr view --web`.

## when push says "rejected"

Someone pushed before you. Pull first, then push again:

```sh
git pull --rebase
git push
```
