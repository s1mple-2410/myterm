# hosting - put your project online, from easy to serious

From the easiest to the most work. Start at the top.

## 1. share on your wifi

Show a folder to phones and laptops on the same wifi:

```sh
share            # in myterm, shares the current folder
```

It prints an address like `http://192.168.1.30:8080`.
Only people on your wifi can open it. Great for quick tests.

## 2. a public link in one command (cloudflared)

Your app runs on your device, cloudflared gives it a public https
link. No account needed for this quick mode.

```sh
tools cloudflared
npm run dev                  # your app on port 3000
cloudflared tunnel --url http://localhost:3000
```

It prints a `https://something.trycloudflare.com` link.
The link changes each time and dies when you press Ctrl+C.
Fine for showing a friend, not for a real site.

## 3. static sites: free and always on

Plain html/css/js, or a built React/Vite/Astro site.
These host it for free with https:

- **Vercel**: `npx vercel` in your project folder
- **Netlify**: `npx netlify-cli deploy`
- **Cloudflare Pages**: `npx wrangler pages deploy dist`

Easiest of all: push to GitHub, then connect the repo on their
website. Every `git push` updates the site by itself.

## 4. your own server (VPS)

A small rented Linux machine. You get full control.
Log in with `ssh` (see `learn ssh`), install node, copy your app.

**Caddy** puts your app on a real domain with https, no setup
of certificates. Point your domain's DNS to the server, then
write a `Caddyfile`:

```
mysite.com {
    reverse_proxy localhost:3000
}
```

```sh
sudo systemctl reload caddy
```

## keep a node app running (pm2)

If you close ssh, a normal `node index.js` dies. pm2 keeps it up
and restarts it when it crashes.

```sh
npm install -g pm2
pm2 start index.js --name my-app
pm2 list              # what's running
pm2 logs my-app       # see output
pm2 restart my-app
pm2 save              # remember the list
pm2 startup           # start on boot (it prints a command to run)
```

## which one should i pick

- Showing someone in the same room: `share`
- Showing someone far away, right now: cloudflared
- A portfolio, landing page or docs: Vercel/Netlify/Pages
- An API, bot or database: a VPS with Caddy + pm2
