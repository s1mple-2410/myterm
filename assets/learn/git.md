# git - save versions of your code and undo mistakes

Git takes snapshots of your project. Each snapshot is a "commit".
If you break something, you can go back. That's the whole idea.

## first time setup (once per device)

```sh
git config --global user.name "Your Name"
git config --global user.email "you@example.com"
git config --global init.defaultBranch main
```

## start a project

```sh
cd my-project
git init           # turn this folder into a git repo
git status         # what changed? run this all the time
```

## save a snapshot

```sh
git add index.html     # pick a file for the next commit
git add .              # or pick everything that changed
git commit -m "add login page"
```

Write the message like you'd tell a friend what you did.
Short is fine.

## look back

```sh
git log --oneline      # list of commits, one per line
git diff               # what changed but isn't added yet
git diff --staged      # what's added and will go in the commit
```

## branches

A branch is a side road. Try stuff there without breaking main.

```sh
git switch -c new-menu   # make a branch and go to it
git switch main          # go back to main
git merge new-menu       # bring the side road into main
git branch               # list branches
git branch -d new-menu   # delete it when done
```

## undo mistakes

```sh
git restore app.js           # throw away changes in a file
git restore --staged app.js  # un-add, but keep the changes
git commit --amend           # fix the last commit message
git reset --soft HEAD~1      # undo last commit, keep changes
git revert abc123            # new commit that undoes abc123
```

`git restore` on a file really drops your edits. Be sure first.
If you already pushed, use `revert`, not `reset`. Revert is safe
for others who pulled your code.

## ignore stuff

Make a file called `.gitignore`:

```
node_modules/
.venv/
.env
*.log
```

Never commit passwords or `.env` files.

## the easy mode

`lazygit` gives you a full menu for all of this. Space to stage,
`c` to commit, `P` to push. Install it with `tools lazygit`.

Putting your code online is in `learn github`.
