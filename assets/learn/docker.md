# docker - run apps in containers without installing them

An **image** is a packed app with everything it needs inside.
A **container** is that image running. Think of the image as the
recipe and the container as the dish.

The nice part: you don't install nginx, postgres or redis on your
system. You just run them in a box, and delete the box later.

Docker needs Linux, Windows (Docker Desktop) or mac.
It does not run on Termux. `tools docker` sets it up where it can.

## first test

```sh
docker run hello-world
```

If you see a "Hello from Docker!" message, it works.

## run a real web server

```sh
docker run -d -p 8080:80 --name web nginx
```

- `-d` runs it in the background
- `-p 8080:80` your port 8080 goes to port 80 inside the box
- `--name web` so you can call it by name

Open http://localhost:8080 and you'll see the nginx page.

## the everyday commands

```sh
docker ps              # running containers
docker ps -a           # all, stopped ones too
docker logs web        # what it printed
docker logs -f web     # keep following the logs
docker exec -it web sh # open a shell inside it
docker stop web        # stop it
docker start web       # start it again
docker rm web          # delete the container
docker images          # images you downloaded
```

## make your own image

A `Dockerfile` for a small node app:

```dockerfile
FROM node:22-alpine
WORKDIR /app
COPY package*.json ./
RUN npm install
COPY . .
EXPOSE 3000
CMD ["node", "index.js"]
```

Add `node_modules` to a `.dockerignore` file, then:

```sh
docker build -t my-app .
docker run -d -p 3000:3000 my-app
```

## compose: more than one container

`compose.yaml` keeps all the settings in one file:

```yaml
services:
  app:
    build: .
    ports:
      - "3000:3000"
  db:
    image: postgres:17
    environment:
      POSTGRES_PASSWORD: devonly
```

```sh
docker compose up -d     # start everything
docker compose logs -f   # watch logs
docker compose down      # stop and remove it all
```

## the easy mode

`lazydocker` shows all containers, logs and stats in one screen.
Install it with `tools lazydocker`.
