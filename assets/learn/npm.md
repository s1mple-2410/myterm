# npm - install and run javascript packages

Node runs javascript outside the browser. npm comes with node.
It downloads packages (other people's code) for your project.

```sh
tools nodejs       # install node + npm with myterm
node -v            # check it works
npm -v
```

## start a project

```sh
mkdir my-app && cd my-app
npm init -y        # makes package.json with default answers
```

`package.json` is the project's ID card. It lists the name,
the packages you use and your scripts.

## install packages

```sh
npm install express        # a package your app needs to run
npm install -D nodemon     # only needed while developing
npm install                # install everything in package.json
npm uninstall express      # remove one
```

`-D` puts it under "devDependencies". Things like test tools,
build tools and nodemon go there.

## node_modules and package-lock.json

- `node_modules/` is where the packages land. It gets huge.
  Never commit it. Put `node_modules/` in `.gitignore`.
  Anyone can rebuild it with `npm install`.
- `package-lock.json` remembers the exact versions you got.
  Do commit this one. It keeps everyone on the same versions.

## scripts

In package.json:

```json
"scripts": {
  "dev": "nodemon index.js",
  "start": "node index.js"
}
```

```sh
npm run dev        # runs the "dev" script
npm start          # start and test work without "run"
```

Or just type `run` in myterm. It lists the scripts and you pick one.

## npx

Runs a package without installing it for good.

```sh
npx create-vite@latest my-site
npx serve .        # quick web server for this folder
```

## faster options

```sh
npm install -g pnpm     # pnpm: fast, saves disk space
pnpm install
pnpm add express
```

`bun` is a faster all-in-one runtime and package manager:
`bun install`, `bun add express`, `bun run dev`.

## common errors

**command not found / not recognized** after `npm install -g x`:
the global folder is not in your PATH. Open a new terminal first.
Still broken? See `learn path`. `npm prefix -g` shows the folder.

**EACCES: permission denied** on Linux/mac with `-g`:
don't use sudo. Move the global folder to your home:

```sh
mkdir -p ~/.npm-global
npm config set prefix ~/.npm-global
# then add ~/.npm-global/bin to PATH (learn path)
```

**Weird errors after switching branches or node versions:**

```sh
rm -rf node_modules
npm install
```
